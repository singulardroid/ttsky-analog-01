#!/usr/bin/env python3
"""Full battery for one tile pixel: python3 run_pixel.py A  -> results/A.json + results/A_*.png"""
import sys, json, math, time
from concurrent.futures import ProcessPoolExecutor
import numpy as np
import harness as H
import pixel_tests as P

OUT = H.ROOT / "results"
OUT.mkdir(exist_ok=True)
NOM = dict(A=dict(VON=2.43, VOFF=2.25), B=dict(VON=2.43, VOFF=2.25), A2=dict(VON=2.465, VOFF=2.31), B2=dict(VON=2.465, VOFF=2.31),
           C=dict(VON=0.32, VOFF=0.50))
SWEEP = dict(default=dict(von=[2.44, 2.45, 2.455, 2.46, 2.465, 2.47, 2.48, 2.50], voff=[2.2, 2.25, 2.28, 2.31, 2.34, 2.37, 2.4], target=0.2,
                          tvon=(2.2, 2.25, 2.3, 2.35, 2.4, 2.45, 2.5, 2.55, 2.6, 2.65, 2.7), tvoff=(1.9, 1.95, 2.0, 2.05, 2.1, 2.15, 2.2, 2.25, 2.3, 2.35, 2.4, 2.45, 2.5)),
             C=dict(von=[0.15, 0.2, 0.3, 0.4, 0.5, 0.6, 0.8], voff=[0.15, 0.2, 0.3, 0.4, 0.5, 0.6, 0.8], target=0.045,
                    tvon=(0.1, 0.15, 0.2, 0.25, 0.3, 0.4, 0.5, 0.6, 0.8, 1.0), tvoff=(0.1, 0.15, 0.2, 0.25, 0.3, 0.4, 0.5, 0.6, 0.8, 1.0)))


def slim(d):
    return {k: v for k, v in d.items() if not (k.endswith("_w") or k in ("t", "f", "glog", "gdiff", "gsf", "onoise", "inoise", "on_times", "off_times"))}


def job(fn, variant, name, kw):
    try:
        r = getattr(P, fn)(variant, name, **kw)
    except Exception as e:
        r = dict(_ok=False, reason=repr(e))
    return name, r


def main(variant, mc_runs=50, jobs=2):
    bias = NOM.get(variant, {})
    res = {"variant": variant, "bias": dict(H.BIAS, **bias)}
    t0 = time.time()
    tasks = []
    tasks.append(("t_dc", f"{variant}_dc", dict(bias=bias)))
    for i in (10e-12, 100e-12, 1e-9, 10e-9):
        tasks.append(("t_step", f"{variant}_step_{i:.0e}", dict(iph=i, bias=bias)))
        tasks.append(("t_ac", f"{variant}_ac_{i:.0e}", dict(iph=i, bias=bias)))
    for i in (100e-12, 1e-9):
        tasks.append(("t_noise", f"{variant}_noise_{i:.0e}", dict(iph=i, bias=bias)))
    tasks.append(("t_ramp", f"{variant}_ramp", dict(t_ramp=20e-3, bias=bias)))
    for te in (50e-6, 150e-6):
        tasks.append(("t_aps", f"{variant}_aps_{te:.0e}", dict(texp=te, bias=bias)))
    for c in H.CORNERS:
        tasks.append(("t_step", f"{variant}_cstep_{c}", dict(iph=1e-9, corner=c, bias=bias)))
        tasks.append(("t_ramp", f"{variant}_cramp_{c}", dict(t_ramp=10e-3, corner=c, bias=bias)))
    for T in (-40, 85):
        tasks.append(("t_step", f"{variant}_tstep_{T}", dict(iph=1e-9, temp=T, bias=bias)))
        tasks.append(("t_ramp", f"{variant}_tramp_{T}", dict(t_ramp=10e-3, temp=T, bias=bias)))
        tasks.append(("t_dc", f"{variant}_tdc_{T}", dict(temp=T, bias=bias)))
    with ProcessPoolExecutor(jobs) as ex:
        futs = [ex.submit(job, fn, variant, n, kw) for fn, n, kw in tasks]
        for f in futs:
            n, r = f.result()
            res[n] = slim(r)
            if "_w" in "".join(r.keys()) or "f" in r:
                save_wave(variant, n, r)
    print(f"deterministic battery done in {time.time()-t0:.0f} s", flush=True)
    # threshold sweep
    sw = SWEEP.get(variant, SWEEP["default"])
    res["thr"] = P.t_thr_sweep(variant, f"{variant}_thr", von=sw["von"], voff=sw["voff"], t_ramp=10e-3, jobs=jobs, bias=bias)
    print(f"threshold sweep done {time.time()-t0:.0f} s", flush=True)
    # per-corner / temperature trim: pins for theta = 0.2, then step + ramp with those pins
    res["trim"] = {}
    conds = [(c, 27) for c in H.CORNERS if c != "typical"] + [("typical", -40), ("typical", 85)]
    for c, T in conds:
        tr = P.find_trim(variant, f"{variant}_trim_{c}_{T}", target=sw["target"], corner=c, temp=T, jobs=jobs, bias=bias,
                         von=sw["tvon"], voff=sw["tvoff"])
        entry = dict(von=tr["von"], voff=tr["voff"], sweep={k: v for k, v in tr["sweep"].items()})
        if tr["von"] == tr["von"] and tr["voff"] == tr["voff"]:
            b2 = dict(bias, VON=round(tr["von"], 3), VOFF=round(tr["voff"], 3))
            try:
                st = P.t_step(variant, f"{variant}_trstep_{c}_{T}", iph=1e-9, corner=c, temp=T, bias=b2)
                rp = P.t_ramp(variant, f"{variant}_trramp_{c}_{T}", t_ramp=10e-3, corner=c, temp=T, bias=b2)
                entry.update(step=slim(st), ramp=slim(rp))
            except Exception as e:
                entry.update(error=repr(e))
        res["trim"][f"{c}_{T}"] = entry
        print(f"trim {c} {T}C: VON {tr['von']:.3f} VOFF {tr['voff']:.3f}", flush=True)
    print(f"trim done {time.time()-t0:.0f} s", flush=True)
    # Monte Carlo mismatch
    mc = []
    with ProcessPoolExecutor(jobs) as ex:
        futs = [ex.submit(mc_job, variant, s, bias) for s in range(1, mc_runs + 1)]
        for f in futs:
            mc.append(f.result())
    res["mc"] = mc
    on = np.array([m["theta_on"] for m in mc]); off = np.array([m["theta_off"] for m in mc])
    res["mc_summary"] = dict(n=len(mc), on_mean=float(np.nanmean(on)), on_std=float(np.nanstd(on, ddof=1)),
                             off_mean=float(np.nanmean(off)), off_std=float(np.nanstd(off, ddof=1)),
                             stuck=int(np.sum(np.isnan(on)) + np.sum(np.isnan(off))), wrong=int(sum(m["wrong"] for m in mc)))
    print(f"MC done {time.time()-t0:.0f} s", flush=True)
    (OUT / f"{variant}.json").write_text(json.dumps(res, indent=1, default=float))
    return res


def mc_job(variant, seed, bias):
    H_seed = seed
    import harness
    # seed through .spiceinit: run() takes seed
    try:
        r = _ramp_seed(variant, f"{variant}_mc{seed}", seed, bias)
    except Exception as e:
        r = dict(_ok=False)
    return dict(seed=seed, theta_on=r.get("theta_on", float("nan")), theta_off=r.get("theta_off", float("nan")),
                wrong=r.get("wrong", 0), ok=r.get("_ok", False))


def _ramp_seed(variant, name, seed, bias):
    # same as P.t_ramp but with mismatch on and a seed
    import pixel_tests as PT
    orig = H.run
    def run_seeded(n, deck, **kw):
        return orig(n, deck, seed=seed, **kw)
    H.run = run_seeded
    try:
        return PT.t_ramp(variant, name, t_ramp=10e-3, mismatch=True, bias=bias)
    finally:
        H.run = orig


def save_wave(variant, name, r):
    import matplotlib; matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    if "vdiff_w" in r and "on_w" in r and "t" in r:
        t = r["t"] * 1e6
        fig, ax = plt.subplots(3, 1, figsize=(10, 6), sharex=True)
        ax[0].plot(t, r["vlog_w"]); ax[0].set_ylabel("VLOG (V)")
        ax[1].plot(t, r["vdiff_w"]); ax[1].set_ylabel("VDIFF (V)")
        ax[2].plot(t, r["on_w"], label="ON"); ax[2].plot(t, r["off_w"] + 0.1, label="OFF"); ax[2].legend(loc="upper right")
        ax[2].set_xlabel("time (us)"); ax[2].set_ylabel("V")
        fig.suptitle(name); fig.tight_layout(); fig.savefig(OUT / f"wave_{name}.png", dpi=80); plt.close(fig)
    elif "vdiff_w" in r and "t" in r:
        t = r["t"] * 1e3
        fig, ax = plt.subplots(2, 1, figsize=(10, 5), sharex=True)
        ax[0].plot(t, r["vlog_w"]); ax[0].set_ylabel("VLOG (V)")
        ax[1].plot(t, r["vdiff_w"]); ax[1].set_ylabel("VDIFF (V)"); ax[1].set_xlabel("time (ms)")
        for x in r.get("on_times", []): ax[1].axvline(x * 1e3, color="tab:green", lw=0.6)
        for x in r.get("off_times", []): ax[1].axvline(x * 1e3, color="tab:red", lw=0.6)
        fig.suptitle(name + "  (green = ON, red = OFF)"); fig.tight_layout(); fig.savefig(OUT / f"wave_{name}.png", dpi=80); plt.close(fig)
    if "vint_w" in r:
        t = r["t"] * 1e6
        fig, ax = plt.subplots(3, 1, figsize=(10, 6), sharex=True)
        ax[0].plot(t, r["vlog_w"]); ax[0].set_ylabel("VLOG (V)")
        ax[1].plot(t, r["vint_w"], label="vint"); ax[1].plot(t, r["col_w"], label="COL"); ax[1].legend(); ax[1].set_ylabel("V")
        ax[2].plot(t, r["on_w"], label="ON"); ax[2].plot(t, r["off_w"] + 0.1, label="OFF"); ax[2].legend(); ax[2].set_xlabel("time (us)")
        fig.suptitle(name); fig.tight_layout(); fig.savefig(OUT / f"wave_{name}.png", dpi=80); plt.close(fig)


def run_trim_only(variant, jobs=2):
    res = json.loads((OUT / f"{variant}.json").read_text())
    bias = NOM.get(variant, {})
    sw = SWEEP.get(variant, SWEEP["default"])
    res["trim"] = {}
    conds = [(c, 27) for c in H.CORNERS if c != "typical"] + [("typical", -40), ("typical", 85)]
    for c, T in conds:
        tr = P.find_trim(variant, f"{variant}_trim_{c}_{T}", target=sw["target"], corner=c, temp=T, jobs=jobs, bias=bias,
                         von=sw["tvon"], voff=sw["tvoff"])
        entry = dict(von=tr["von"], voff=tr["voff"], sweep={k: v for k, v in tr["sweep"].items()})
        if tr["von"] == tr["von"] and tr["voff"] == tr["voff"]:
            b2 = dict(bias, VON=round(tr["von"], 3), VOFF=round(tr["voff"], 3))
            try:
                st = P.t_step(variant, f"{variant}_trstep_{c}_{T}", iph=1e-9, corner=c, temp=T, bias=b2)
                rp = P.t_ramp(variant, f"{variant}_trramp_{c}_{T}", t_ramp=10e-3, corner=c, temp=T, bias=b2)
                entry.update(step=slim(st), ramp=slim(rp))
            except Exception as e:
                entry.update(error=repr(e))
        res["trim"][f"{c}_{T}"] = entry
        print(f"trim {c} {T}C: VON {tr['von']:.3f} VOFF {tr['voff']:.3f}", flush=True)
    (OUT / f"{variant}.json").write_text(json.dumps(res, indent=1, default=float))


if __name__ == "__main__":
    v = sys.argv[1]
    if len(sys.argv) > 2 and sys.argv[2] == "trim":
        run_trim_only(v)
    else:
        mc = int(sys.argv[2]) if len(sys.argv) > 2 else 50
        main(v, mc_runs=mc)
