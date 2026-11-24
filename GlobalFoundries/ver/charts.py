#!/usr/bin/env python3
"""Charts of output vs input for one pixel variant from results/<V>.json (+ wrdata files in build/)."""
import sys, json, math
import numpy as np
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
import harness as H

OUT = H.ROOT / "results"
COL = {"A": "#d62728", "B": "#2ca02c", "C": "#1f77b4"}


def load(v):
    return json.loads((OUT / f"{v}.json").read_text())


def chart_dc(v, r):
    fig, ax = plt.subplots(1, 2, figsize=(11, 4))
    for key, lab in ((f"{v}_tdc_-40", "-40 C"), (f"{v}_dc", "27 C"), (f"{v}_tdc_85", "85 C")):
        d = r.get(key)
        if d and d.get("_ok"):
            ax[0].semilogx(d["iph"], d["vlog"], marker="o", ms=3, label=f"VLOG {lab}")
            ax[1].semilogx(d["iph"], d["vsf"], marker="o", ms=3, label=f"VSF {lab}")
    ax[0].set_xlabel("photocurrent (A)"); ax[0].set_ylabel("V"); ax[0].set_title(f"{v}: log photoreceptor output vs photocurrent"); ax[0].grid(alpha=.3); ax[0].legend()
    ax[1].set_xlabel("photocurrent (A)"); ax[1].set_ylabel("V"); ax[1].set_title("source follower output"); ax[1].grid(alpha=.3); ax[1].legend()
    fig.tight_layout(); fig.savefig(OUT / f"chart_{v}_dc.png", dpi=100); plt.close(fig)


def chart_thr(v, r):
    t = r["thr"]
    fig, ax = plt.subplots(1, 2, figsize=(11, 4))
    ax[0].plot(t["von"], t["theta_on"], marker="o", color=COL.get(v)); ax[0].set_xlabel("VON (V)"); ax[0].set_ylabel("theta_ON (ln contrast)")
    ax[0].set_title(f"{v}: ON threshold vs VON pin"); ax[0].grid(alpha=.3); ax[0].axhspan(0.15, 0.20, color="#ccc", alpha=.4)
    ax[1].plot(t["voff"], t["theta_off"], marker="o", color=COL.get(v)); ax[1].set_xlabel("VOFF (V)"); ax[1].set_ylabel("theta_OFF (ln contrast)")
    ax[1].set_title("OFF threshold vs VOFF pin"); ax[1].grid(alpha=.3); ax[1].axhspan(0.15, 0.20, color="#ccc", alpha=.4)
    for a in ax:
        a.set_ylim(0, 0.8)
    fig.tight_layout(); fig.savefig(OUT / f"chart_{v}_thr.png", dpi=100); plt.close(fig)


def chart_lat(v, r):
    ip, lon, loff, pw = [], [], [], []
    for i in (10e-12, 100e-12, 1e-9, 10e-9):
        d = r.get(f"{v}_step_{i:.0e}")
        if d and d.get("_ok"):
            ip.append(i); lon.append(d["lat_on"] * 1e6); loff.append(d["lat_off"] * 1e6); pw.append(d["power_nw"])
    fig, ax = plt.subplots(1, 2, figsize=(11, 4))
    ax[0].loglog(ip, lon, marker="o", label="ON latency (+50 % step)"); ax[0].loglog(ip, loff, marker="s", label="OFF latency (-33 % step)")
    ax[0].set_xlabel("photocurrent (A)"); ax[0].set_ylabel("latency (us)"); ax[0].set_title(f"{v}: event latency vs photocurrent"); ax[0].grid(alpha=.3, which="both"); ax[0].legend()
    ax[1].semilogx(ip, pw, marker="o", color="k"); ax[1].set_xlabel("photocurrent (A)"); ax[1].set_ylabel("nW"); ax[1].set_title("static pixel power (3.3 V)"); ax[1].grid(alpha=.3)
    fig.tight_layout(); fig.savefig(OUT / f"chart_{v}_latency.png", dpi=100); plt.close(fig)


def chart_ac(v, r):
    fig, ax = plt.subplots(1, 2, figsize=(11, 4))
    for i in (10e-12, 100e-12, 1e-9, 10e-9):
        name = f"{v}_ac_{i:.0e}"
        try:
            f, (glog, plog, gdiff, pdiff, gsf) = H.wrdata(H.BUILD / name, "ac.txt")
        except Exception:
            continue
        ax[0].semilogx(f, glog - glog[0], label=f"{i*1e12:g} pA")
        ax[1].semilogx(f, gdiff - gdiff[0], label=f"{i*1e12:g} pA")
    ax[0].set_title(f"{v}: photoreceptor VLOG, normalised (dB)"); ax[0].set_xlabel("Hz"); ax[0].set_ylabel("dB"); ax[0].grid(alpha=.3, which="both"); ax[0].legend(); ax[0].set_ylim(-30, 10)
    ax[1].set_title("VDIFF (whole chain), normalised (dB)"); ax[1].set_xlabel("Hz"); ax[1].grid(alpha=.3, which="both"); ax[1].legend(); ax[1].set_ylim(-30, 10)
    fig.tight_layout(); fig.savefig(OUT / f"chart_{v}_ac.png", dpi=100); plt.close(fig)


def chart_noise(v, r):
    fig, ax = plt.subplots(1, 1, figsize=(6.5, 4))
    for i in (100e-12, 1e-9):
        name = f"{v}_noise_{i:.0e}"
        try:
            f, (on_s, in_s) = H.wrdata(H.BUILD / name, "noise.txt")
        except Exception:
            continue
        ax.loglog(f, on_s * 1e6, label=f"VDIFF at {i*1e12:g} pA")
    ax.set_xlabel("Hz"); ax.set_ylabel("uV / sqrt(Hz)"); ax.set_title(f"{v}: output noise density at VDIFF"); ax.grid(alpha=.3, which="both"); ax.legend()
    fig.tight_layout(); fig.savefig(OUT / f"chart_{v}_noise.png", dpi=100); plt.close(fig)


def chart_corners(v, r):
    """theta and latency per corner: nominal pins (hatched) next to the per-corner trimmed pins (solid)."""
    cs = H.CORNERS + ["-40 C", "85 C"]
    keys = [(f"{v}_cstep_{c}", f"{v}_cramp_{c}") for c in H.CORNERS] + [(f"{v}_tstep_-40", f"{v}_tramp_-40"), (f"{v}_tstep_85", f"{v}_tramp_85")]
    tkeys = [None] + [f"{c}_27" for c in H.CORNERS if c != "typical"] + ["typical_-40", "typical_85"]
    tr = r.get("trim", {})
    def g(d, k):
        x = d.get(k, np.nan)
        return np.nan if x is None else x
    th_on = [g(r.get(k[1], {}), "theta_on") for k in keys]; th_off = [g(r.get(k[1], {}), "theta_off") for k in keys]
    lat = [g(r.get(k[0], {}), "lat_on") * 1e6 for k in keys]; latf = [g(r.get(k[0], {}), "lat_off") * 1e6 for k in keys]
    tth_on = [th_on[0]] + [g(tr.get(k, {}).get("ramp", {}), "theta_on") for k in tkeys[1:]]
    tth_off = [th_off[0]] + [g(tr.get(k, {}).get("ramp", {}), "theta_off") for k in tkeys[1:]]
    tlat = [lat[0]] + [g(tr.get(k, {}).get("step", {}), "lat_on") * 1e6 for k in tkeys[1:]]
    tlatf = [latf[0]] + [g(tr.get(k, {}).get("step", {}), "lat_off") * 1e6 for k in tkeys[1:]]
    pins = [""] + [f"{tr[k]['von']:.2f}/{tr[k]['voff']:.2f}" if k in tr else "" for k in tkeys[1:]]
    x = np.arange(len(cs)); w = 0.2
    fig, ax = plt.subplots(1, 2, figsize=(12, 4.2))
    ax[0].bar(x - 1.5 * w, th_on, w, color="#1f77b4", alpha=.35, hatch="//", label="θ ON, nominal pins")
    ax[0].bar(x - 0.5 * w, th_off, w, color="#ff7f0e", alpha=.35, hatch="//", label="θ OFF, nominal pins")
    ax[0].bar(x + 0.5 * w, tth_on, w, color="#1f77b4", label="θ ON, trimmed pins")
    ax[0].bar(x + 1.5 * w, tth_off, w, color="#ff7f0e", label="θ OFF, trimmed pins")
    mx = np.nanmax(th_on + th_off + tth_on + tth_off)
    ax[0].set_ylim(0, max(0.1, mx * 1.3) if np.isfinite(mx) else 0.5)
    ax[0].set_xticks(x); ax[0].set_xticklabels([f"{c}\n{p}" for c, p in zip(cs, pins)], fontsize=8); ax[0].set_title(f"{v}: contrast threshold per corner / temperature\n(hatched: nominal pins; solid: per-corner trim, trimmed VON/VOFF under the label)", fontsize=10)
    ax[0].legend(fontsize=8); ax[0].grid(alpha=.3, axis="y")
    ax[1].bar(x - 1.5 * w, lat, w, color="#1f77b4", alpha=.35, hatch="//", label="ON latency, nominal pins")
    ax[1].bar(x - 0.5 * w, latf, w, color="#ff7f0e", alpha=.35, hatch="//", label="OFF latency, nominal pins")
    ax[1].bar(x + 0.5 * w, tlat, w, color="#1f77b4", label="ON latency, trimmed")
    ax[1].bar(x + 1.5 * w, tlatf, w, color="#ff7f0e", label="OFF latency, trimmed")
    ax[1].set_yscale("log"); ax[1].set_ylabel("µs at 1 nA, +50 % / −33 % step")
    ax[1].set_xticks(x); ax[1].set_xticklabels(cs); ax[1].set_title("latency per corner / temperature (missing bar = no event)", fontsize=10); ax[1].legend(fontsize=8); ax[1].grid(alpha=.3, axis="y", which="both")
    fig.tight_layout(); fig.savefig(OUT / f"chart_{v}_corners.png", dpi=100); plt.close(fig)


def chart_mc(v, r):
    mc = r.get("mc", [])
    on = np.array([m["theta_on"] for m in mc], float); off = np.array([m["theta_off"] for m in mc], float)
    fig, ax = plt.subplots(1, 1, figsize=(6.5, 4))
    bins = np.linspace(0, 0.8, 33)
    ax.hist(on[~np.isnan(on)], bins, alpha=.6, label=f"theta_ON  {np.nanmean(on):.3f} +/- {np.nanstd(on, ddof=1):.3f}")
    ax.hist(off[~np.isnan(off)], bins, alpha=.6, label=f"theta_OFF {np.nanmean(off):.3f} +/- {np.nanstd(off, ddof=1):.3f}")
    s = r.get("mc_summary", {})
    ax.set_title(f"{v}: Monte Carlo mismatch, {len(mc)} pixels ({s.get('stuck', 0)} stuck, {s.get('wrong', 0)} wrong-polarity)")
    ax.set_xlabel("contrast threshold (ln)"); ax.set_ylabel("pixels"); ax.legend(); ax.grid(alpha=.3, axis="y")
    fig.tight_layout(); fig.savefig(OUT / f"chart_{v}_mc.png", dpi=100); plt.close(fig)


def all_charts(v):
    r = load(v)
    for fn in (chart_dc, chart_thr, chart_lat, chart_ac, chart_noise, chart_corners, chart_mc):
        try:
            fn(v, r)
        except Exception as e:
            print("chart failed", fn.__name__, e)


if __name__ == "__main__":
    all_charts(sys.argv[1])
