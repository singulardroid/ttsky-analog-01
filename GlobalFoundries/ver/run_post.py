#!/usr/bin/env python3
"""Layout against schematic in simulation:   python3 run_post.py A [B]   -> results/post_<kind>.json

Runs the same tests on two versions of a pixel, at the same bias, typical corner, 27 C:
  schematic  the schematic pixel + its (tied-off) emulator sink            (subckt <name>_sch)
  layout     the pixel as drawn: Magic extraction with all capacitances    (subckt <name>_lay)
both from lib/layout_<kind>.spice, written by ../mag/extract_pixel.py. Then finds the threshold pins (VON, VOFF)
that bring the drawn pixel back to the target contrast threshold of 0.2.
"""
import json
import os
import sys
import time
from concurrent.futures import ProcessPoolExecutor

import harness as H

BASE = {"A": "A2", "B": "B2"}          # the schematic variants of harness.PIXELS these pixels are
JOBS = int(os.environ.get("JOBS", "2"))


def prepare(kinds):
    """one cell library with the schematic cells and the extracted pixels; registers the variants"""
    H.BUILD.mkdir(exist_ok=True)
    txt = (H.ROOT / "lib" / "cells_xschem.spice").read_text()
    for k in kinds:
        txt += "\n" + (H.ROOT / "lib" / f"layout_{k}.spice").read_text()
        par = json.loads((H.ROOT.parent / "mag" / f"parasitics_{k}.json").read_text())
        b = H.PIXELS[BASE[k]]
        H.PIXELS[f"{k}S"] = dict(b, cell=b["cell"] + "_sch")
        H.PIXELS[f"{k}L"] = dict(b, cell=b["cell"] + "_lay", xnode="xp." + par["xnode"].lower())
    (H.BUILD / "cells_post.spice").write_text(txt)
    os.environ["CELLS"] = "../build/cells_post.spice"


def job(fn, variant, name, kw):
    import pixel_tests as P
    try:
        r = getattr(P, fn)(variant, name, **kw)
    except Exception as e:
        r = dict(_ok=False, reason=repr(e))
    return name, {k: v for k, v in r.items() if not (k.endswith("_w") or k in ("t", "f", "glog", "gdiff", "gsf", "onoise", "inoise", "on_times", "off_times"))}


def main(kinds):
    import run_pixel as RP
    import pixel_tests as P
    prepare(kinds)
    for k in kinds:
        t0 = time.time()
        bias = RP.NOM[BASE[k]]
        res = dict(kind=k, bias=dict(H.BIAS, **bias))
        tasks = []
        for tag in ("S", "L"):
            v = k + tag
            tasks += [("t_dc", v, f"post_{v}_dc", dict(bias=bias)),
                      ("t_step", v, f"post_{v}_step_1n", dict(iph=1e-9, bias=bias)),
                      ("t_step", v, f"post_{v}_step_100p", dict(iph=100e-12, bias=bias)),
                      ("t_ac", v, f"post_{v}_ac_1n", dict(iph=1e-9, bias=bias)),
                      ("t_noise", v, f"post_{v}_noise_1n", dict(iph=1e-9, bias=bias)),
                      ("t_ramp", v, f"post_{v}_ramp", dict(t_ramp=20e-3, bias=bias))]
            if H.PIXELS[v]["aps"]:
                tasks.append(("t_aps", v, f"post_{v}_aps", dict(texp=150e-6, bias=bias)))
        with ProcessPoolExecutor(JOBS) as ex:
            futs = [ex.submit(job, fn, v, n, kw) for fn, v, n, kw in tasks]
            for f in futs:
                n, r = f.result()
                res[n] = r
        print(f"pixel {k}: both versions simulated in {time.time() - t0:.0f} s", flush=True)
        (H.ROOT / "results" / f"post_{k}.json").write_text(json.dumps(res, indent=1, default=float))
        # threshold pins that restore the target on the drawn pixel
        sw = RP.SWEEP["default"]
        tr = P.find_trim(k + "L", f"post_{k}L_trim", target=sw["target"], corner="typical", temp=27, jobs=JOBS, bias=bias,
                         von=sw["tvon"], voff=sw["tvoff"])
        res["trim_layout"] = dict(von=tr["von"], voff=tr["voff"])
        if tr["von"] == tr["von"] and tr["voff"] == tr["voff"]:
            b2 = dict(bias, VON=round(tr["von"], 3), VOFF=round(tr["voff"], 3))
            for fn, n, kw in (("t_ramp", f"post_{k}L_trramp", dict(t_ramp=20e-3, bias=b2)), ("t_step", f"post_{k}L_trstep", dict(iph=1e-9, bias=b2))):
                res[n] = job(fn, k + "L", n, kw)[1]
        print(f"pixel {k}: trim of the drawn pixel VON {tr['von']:.3f} VOFF {tr['voff']:.3f}, {time.time() - t0:.0f} s", flush=True)
        (H.ROOT / "results" / f"post_{k}.json").write_text(json.dumps(res, indent=1, default=float))


if __name__ == "__main__":
    main(sys.argv[1:] or ["A", "B"])
