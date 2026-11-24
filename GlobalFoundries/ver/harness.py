#!/usr/bin/env python3
"""GF180 verification harness for the DAVIS tile: builds ngspice decks from lib/cells.spice, runs them, parses results.

Corners: typical ss ff sf fs (sm141064 sections). Mismatch Monte Carlo: sw_stat_mismatch=1 + rndseed.
Every run is one ngspice -b process in its own directory under build/.
"""
import os, re, subprocess, math, json, hashlib, time
from pathlib import Path
import numpy as np

ROOT = Path(__file__).resolve().parent
PDK = Path(os.environ.get("PDK_ROOT", "/foss/pdks")) / "gf180mcuD" / "libs.tech" / "ngspice"
BUILD = ROOT / "build"
NGSPICE = os.environ.get("NGSPICE", "ngspice")
CORNERS = ["typical", "ss", "ff", "sf", "fs"]


def header(corner="typical", temp=27, mismatch=False, global_var=False, title="davis", klu=False):
    L = [f"* {title}", f".include {PDK}/design.ngspice",
         f".lib {PDK}/sm141064.ngspice {corner}",
         f".lib {PDK}/sm141064.ngspice diode_typical",
         f".lib {PDK}/sm141064.ngspice moscap_typical",
         f".include {ROOT}/lib/{os.environ.get('CELLS', 'cells_xschem.spice')}",
         f".temp {temp}", ".option klu" if klu else "* sparse", ".option method=gear", ".option gmin=1e-15", ".option reltol=1e-4 abstol=1e-14 vntol=1e-7"]
    if mismatch:
        L.append(".param sw_stat_mismatch=1")
    if global_var:
        L.append(".param sw_stat_global=1")
    return "\n".join(L) + "\n"


class Result(dict):
    def __init__(self, d, out, rundir, ok):
        super().__init__(d)
        self.out, self.rundir, self.ok = out, rundir, ok


def run(name, deck, seed=None, timeout=1800, keep=True):
    rundir = BUILD / name
    rundir.mkdir(parents=True, exist_ok=True)
    for f in rundir.glob("*.txt"):
        f.unlink()
    (rundir / "deck.spice").write_text(deck)
    init = "set ngbehavior=hs\nset num_threads=1\n"
    if seed is not None:
        init = f"set rndseed={seed}\n" + init
    (rundir / ".spiceinit").write_text(init)
    t0 = time.time()
    try:
        p = subprocess.run([NGSPICE, "-b", "-o", "log.txt", "deck.spice"], cwd=rundir, capture_output=True,
                           text=True, timeout=timeout, env=dict(os.environ, HOME=str(rundir)))
        out = (rundir / "log.txt").read_text() if (rundir / "log.txt").exists() else ""
        out += p.stdout + p.stderr
        ok = p.returncode == 0
    except subprocess.TimeoutExpired:
        out, ok = "TIMEOUT", False
    d = {}
    for m in re.finditer(r"^(\w+)\s*=\s*([-+0-9.eE]+)", out, re.M):
        try:
            d[m.group(1).lower()] = float(m.group(2))
        except ValueError:
            pass
    d["_t"] = time.time() - t0
    return Result(d, out, rundir, ok)


def wrdata(rundir, fname):
    """read a `wrdata` file (columns: x y x y ...) -> (x, [y...])"""
    a = np.loadtxt(rundir / fname)
    if a.ndim == 1:
        a = a[None, :]
    x = a[:, 0]
    ys = [a[:, i] for i in range(1, a.shape[1], 2)]
    return x, ys


def count_pulses(t, v, thr=1.65, tmin=0.0, tmax=None, dead=2e-6):
    """rising edges of a digital node (ON/OFF) between tmin and tmax, debounced: edges closer than `dead` to the
    previous accepted edge are the same event (comparator chatter while the output crosses mid-rail)."""
    v = np.asarray(v); t = np.asarray(t)
    hi = v > thr
    idx = np.where(hi[1:] & ~hi[:-1])[0] + 1
    ts = t[idx]
    if tmax is None:
        tmax = t[-1]
    out, last = [], -1.0
    for x in ts:
        if tmin <= x <= tmax and x - last > dead:
            out.append(float(x))
            last = x
    return out


# ---------------------------------------------------------------- pixel instantiation
# All tile pixels expose: ON OFF VLOG VSF VDIFF; PD is the photodiode node (current source pulls photocurrent OUT of PD).
PIXELS = {
    "A": dict(cell="davis_pixel", pins="VDD PD VPR VDB VON VOFF IB_SF RST RST_B TX_B SEL VSS ON OFF VLOG VSF VDIFF COL", aps=True),
    "B": dict(cell="dvs_pixel", pins="VDD PD VPR VDB VON VOFF IB_SF RST VSS ON OFF VLOG VSF VDIFF", aps=False),
    "A2": dict(cell="davis_pixel_v2", pins="VDD PD VPR VDB VON VOFF IB_SF RST RST_B TX_B SEL VSS ON OFF VLOG VSF VDIFF COL", aps=True),
    "C": dict(cell="hs_pixel", pins="VDD PD VPR VDB VON VOFF IB_SF RST AZ EVEN RST_B TX_B SEL VSS ON OFF VLOG VSF VDIFF COL", aps=True, az=True, xnode="xp.X"),
    "B2": dict(cell="dvs_pixel", pins="VDD PD VPR VDB VON VOFF IB_SF RST VSS ON OFF VLOG VSF VDIFF", aps=False),
}

BIAS = dict(VPR=2.7, VDB=2.35, VON=2.5, VOFF=2.25, IB_SF=100e-9)


def pixel_inst(variant, bias=None, extra=None, biasgen=True):
    """returns (instance line, source lines). VDB and IB_SF come from the real biasgen (IBIAS 1 uA into the pin; the
    other 27 pixels' SF diodes are a dummy m=27 load) unless biasgen=False (ideal sources). APS control pins are driven
    by sources RST_B/TX_B/SEL."""
    b = dict(BIAS); b.update(bias or {})
    p = PIXELS[variant]
    inst = f"xp VDDP {p['pins'][4:]} {p['cell']}"          # the pixel has its own supply Vpix so its current is measurable
    src = [f"V1 VDD 0 3.3", "Vpix VDDP 0 3.3", f"Vpr VPR 0 {b['VPR']}", f"Von VON 0 {b['VON']}", f"Voff VOFF 0 {b['VOFF']}", "Rvss VSS 0 1u",
           ".nodeset v(VDIFF)=0.67 v(VLOG)=1.0 v(PD)=0.42"]
    if biasgen and "VDB" not in (bias or {}) and "IB_SF" not in (bias or {}):
        src += ["xbg VDD IBIAS VSS VDB IB_SF IB_BUF biasgen", "Iin 0 IBIAS 1u",
                "XMdum IB_SF IB_SF VSS VSS nfet_03v3 L=1u W=2u nf=1 m=27",
                "XMbufl IB_BUF IB_BUF VSS VSS nfet_03v3 L=1u W=2u nf=1"]
    else:
        src += [f"Vdb VDB 0 {b['VDB']}", f"Isf VDD IB_SF {b['IB_SF']}"]
    if p["aps"]:
        src += ["Vrstb RST_B 0 0", "Vtxb TX_B 0 0", "Vsel SEL 0 0"]
    if extra:
        src += extra
    return inst, "\n".join(src) + "\n"
