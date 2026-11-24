#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Vorctis Digital. Research and educational use; not a product.
"""
Plots from the ngspice raw files written by the testbenches.

  cd GlobalFoundries/xschem && ./run_all.sh     # makes simulation/*.raw
  python3 ../sim/plots.py                       # -> ../docs/plots/*.png
"""
from pathlib import Path
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

HERE = Path(__file__).resolve().parent
RAW = HERE.parent / "xschem" / "simulation"
OUT = HERE.parent / "docs" / "plots"
OUT.mkdir(parents=True, exist_ok=True)


def read_raw(path):
    """all plots in an ngspice binary raw file (appendwrite) -> list of dicts"""
    data = Path(path).read_bytes()
    plots, pos = [], 0
    while pos < len(data):
        hdr = {}
        names = []
        while True:
            end = data.index(b"\n", pos)
            line = data[pos:end].decode("latin-1")
            pos = end + 1
            if line.startswith("Variables:"):
                nv = int(hdr["No. Variables"])
                for _ in range(nv):
                    end = data.index(b"\n", pos)
                    parts = data[pos:end].decode("latin-1").split()
                    names.append(parts[1].lower())
                    pos = end + 1
                continue
            if line.startswith("Binary:"):
                break
            if ":" in line:
                k, v = line.split(":", 1)
                hdr[k.strip()] = v.strip()
        nv, npnt = int(hdr["No. Variables"]), int(hdr["No. Points"])
        cplx = "complex" in hdr.get("Flags", "")
        width = 16 if cplx else 8
        n = nv * npnt * width
        arr = np.frombuffer(data[pos:pos + n], dtype=np.float64)
        pos += n
        if cplx:
            arr = arr[0::2]
        arr = arr.reshape(npnt, nv)
        plots.append({"name": hdr.get("Plotname", ""), "v": {nm: arr[:, i] for i, nm in enumerate(names)}})
        if pos < len(data) and data[pos:pos + 1] == b"\n":
            pos += 1
    return plots


plt.rcParams.update({"figure.dpi": 110, "font.size": 9, "axes.grid": True, "grid.alpha": 0.3,
                     "axes.spines.top": False, "axes.spines.right": False})
C = ["#2a6fdb", "#e0663a", "#2a9d6f", "#9b59b6"]


def save(fig, name):
    fig.tight_layout()
    fig.savefig(OUT / f"{name}.png")
    plt.close(fig)


def g(p, *keys):
    for k in keys:
        if k in p["v"]:
            return p["v"][k]
    raise KeyError(f"{keys} not in {list(p['v'])[:40]}")


# ---- block 1
P = read_raw(RAW / "tb_photo_emul.raw")
fig, ax = plt.subplots(1, 2, figsize=(9, 3.2))
p = P[0]
iin = np.abs(g(p, "i(vamm)", "vamm#branch"))
iout = np.abs(g(p, "i(vout)", "vout#branch"))
ax[0].loglog(iin, iout, color=C[0], label="Iout")
ax[0].loglog(iin, iin / 100, "--", color="gray", label="Iin/100 (ideal)")
ax[0].set_xlabel("Iin (A)"); ax[0].set_ylabel("Iout (A)"); ax[0].legend()
ax[0].set_title("Iout vs Iin, Vout = 1.65 V")
p2 = P[1]
iin2 = np.abs(g(p2, "i(vamm)", "vamm#branch")); iout2 = np.abs(g(p2, "i(vout)", "vout#branch"))
m = iin2 > 9e-9
ax[1].semilogx(iin2[m], iout2[m] / iin2[m], color=C[1])
ax[1].semilogx(iin, iout / iin, color=C[0])
ax[1].axhline(0.01, color="gray", ls="--")
ax[1].set_xlabel("Iin (A)"); ax[1].set_ylabel("Iout / Iin"); ax[1].set_title("mirror ratio (ideal 0.01)")
save(fig, "b1_emulator")

# ---- block 2
P = read_raw(RAW / "tb_sf_buf.raw")
fig, ax = plt.subplots(1, 2, figsize=(9, 3.2))
p = P[0]
vin = g(p, "v(vin)", "vin"); vout = g(p, "v(vout)", "vout")
ax[0].plot(vin, vout, color=C[0], label="Vout"); ax[0].plot(vin, vin, "--", color="gray", label="Vin")
ax[0].set_xlabel("Vin (V)"); ax[0].set_ylabel("V"); ax[0].legend(); ax[0].set_title("DC transfer, Ibias 1 uA")
for k, lab in ((1, "1 uA"), (2, "10 uA")):
    p = P[k]
    t = g(p, "time"); ax[1].plot(t * 1e6, g(p, "v(vpin)", "vpin"), color=C[k], label=f"pin, Ibias {lab}")
ax[1].set_xlabel("time (us)"); ax[1].set_ylabel("V"); ax[1].legend()
ax[1].set_title("50 mV step into 500 ohm + 5 pF")
save(fig, "b2_sf")

# ---- block 3
P = read_raw(RAW / "tb_logpr.raw")
fig, ax = plt.subplots(1, 2, figsize=(9, 3.2))
ip = np.array([100e-12, 1e-9, 10e-9, 100e-9, 1e-6])
vl = np.array([0.9376, 1.0182, 1.1032, 1.1999, 1.3339])  # op points, see logs/tb_logpr.log
ax[0].semilogx(ip, vl, "o-", color=C[0])
ax[0].set_xlabel("Iph (A)"); ax[0].set_ylabel("Vlog (V)"); ax[0].set_title("Vlog vs photocurrent (81-97 mV/dec)")
for k, lab in ((1, "10 -> 20 nA"), (2, "1 -> 2 nA")):
    p = P[k]
    t = g(p, "time"); v = g(p, "v(vlog)", "vlog")
    ax[1].plot(t * 1e6, (v - v[np.searchsorted(t, 19e-6)]) * 1e3, color=C[k - 1], label=lab)
ax[1].set_xlim(15, 30); ax[1].set_xlabel("time (us)"); ax[1].set_ylabel("dVlog (mV)")
ax[1].legend(); ax[1].set_title("one-octave step (same contrast)")
save(fig, "b3_logpr")

# ---- block 4
P = read_raw(RAW / "tb_diffamp.raw")
p = P[0]
fig, ax = plt.subplots(figsize=(9, 3.2))
t = g(p, "time") * 1e6
ax.plot(t, g(p, "v(vout)", "vout"), color=C[0], label="VOUT (Vdiff)")
ax2 = ax.twinx()
ax2.plot(t, (g(p, "v(vin)", "vin") - 0.9) * 1e3, color=C[1], label="VIN - 0.9 V (mV)")
ax2.set_ylabel("Vin - 0.9 (mV)", color=C[1]); ax2.grid(False)
for a, b in ((0, 1), (20, 21)):
    ax.axvspan(a, b, color="gray", alpha=0.2)
ax.set_xlabel("time (us)"); ax.set_ylabel("Vout (V)")
ax.set_title("differencing amp: gain -9.4, reset (grey) parks Vout at 0.76 V")
ax.legend(loc="upper left"); ax2.legend(loc="upper right")
save(fig, "b4_diffamp")

# ---- block 5
P = read_raw(RAW / "tb_cmp_onoff.raw")
p = P[-1]
fig, ax = plt.subplots(figsize=(9, 3.2))
vd = g(p, "v(vdiff)", "vdiff")
ax.plot(vd, g(p, "v(on)", "on"), color=C[0], label="ON  (Von 2.5 V)")
ax.plot(vd, g(p, "v(off)", "off"), color=C[1], label="OFF (Voff 2.25 V)")
ax.axvline(0.76, color="gray", ls="--"); ax.text(0.77, 1.6, "diff-amp park 0.76 V", color="gray")
ax.set_xlim(0, 1.6); ax.set_xlabel("Vdiff (V)"); ax.set_ylabel("V"); ax.legend()
ax.set_title("comparator outputs: ON trips at 0.62 V, OFF at 0.78 V")
save(fig, "b5_cmp")

# ---- obuf
P = read_raw(RAW / "tb_obuf.raw")
fig, ax = plt.subplots(1, 2, figsize=(9, 3.2))
p = P[0]
vin = g(p, "v(vin)", "vin"); err = (g(p, "v(vout)", "vout") - vin) * 1e3
ax[0].plot(vin, err, color=C[0]); ax[0].set_ylim(-60, 60)
ax[0].set_xlabel("Vin (V)"); ax[0].set_ylabel("Vout - Vin (mV)"); ax[0].set_title("pin driver error (usable 0.15-2.3 V)")
p = P[1]
t = g(p, "time") * 1e6
ax[1].plot(t, g(p, "v(vin)", "vin"), "--", color="gray", label="Vin")
ax[1].plot(t, g(p, "v(vpin)", "vpin"), color=C[1], label="pin")
ax[1].set_xlabel("time (us)"); ax[1].legend(); ax[1].set_title("100 mV step, 10 uA, 500 ohm + 5 pF")
save(fig, "obuf")

# ---- top level
P = read_raw(RAW / "tb_davis_px.raw")
fig, ax = plt.subplots(3, 1, figsize=(9, 7), sharex=True)
for k, lab in ((0, "emulator (IPH 10 -> 15 uA at the pin)"), (1, "real photodiode (light 10 -> 15 nA)")):
    p = P[k]
    t = g(p, "time") * 1e6
    if k == 0:
        ax[0].plot(t, g(p, "v(x1.vlog)", "x1.vlog"), color=C[0], label="VLOG")
        ax[1].plot(t, g(p, "v(x1.vdiff)", "x1.vdiff"), color=C[0], label="VDIFF (pixel)")
        ax[1].plot(t, g(p, "v(amon_pad)", "amon_pad"), color=C[2], lw=0.8, ls="--", label="AMON pin")
    off = 0 if k == 0 else 4
    ax[2].plot(t, g(p, "v(on)", "on") + off, color=C[0], label="ON" if k == 0 else None)
    ax[2].plot(t, g(p, "v(off)", "off") + off, color=C[1], label="OFF" if k == 0 else None)
ax[2].text(5, 0.6, "run 1: emulator", fontsize=8); ax[2].text(5, 4.6, "run 2: photodiode", fontsize=8)
for a in ax:
    for x in (150, 350):
        a.axvline(x, color="gray", ls=":", lw=0.8)
ax[0].set_ylabel("V"); ax[1].set_ylabel("V"); ax[2].set_ylabel("V (run 2 +4 V)")
ax[0].legend(); ax[1].legend(); ax[2].legend(loc="center right")
ax[0].set_title("DAVIS pixel: +50 % step at 150 us, back at 350 us; reset every 100 us")
ax[2].set_xlabel("time (us)")
save(fig, "top_events")

p = P[2]
fig, ax = plt.subplots(figsize=(9, 3.2))
t = g(p, "time") * 1e6
ax.plot(t, g(p, "v(x1.vint)", "x1.vint"), color=C[0], label="vint (Mfb drain)")
ax.plot(t, g(p, "v(x1.vs)", "x1.vs"), color=C[1], ls="--", label="vs (Cs)")
ax.plot(t, g(p, "v(amon_pad)", "amon_pad"), color=C[2], label="COL on AMON pin")
ax.axvspan(0, 20, color="gray", alpha=0.15); ax.text(2, 0.2, "reset", color="gray")
ax.axvline(24, color="gray", ls=":"); ax.text(25, 2.6, "shutter closes (TX_B high)", color="gray")
ax.set_xlabel("time (us)"); ax.set_ylabel("V"); ax.legend(loc="center right")
ax.set_title("APS frame on the same photodiode node: 4 us exposure at 10 nA")
save(fig, "top_aps")
print("plots ->", OUT)

# ---- whole tile (tt_um_singulardroid_davis)
TOPRAW = RAW / "tb_tt_um_singulardroid_davis.raw"
if TOPRAW.exists():
    P = read_raw(TOPRAW)
    p = P[0]
    t = g(p, "time") * 1e6
    fig, ax = plt.subplots(2, 1, figsize=(9, 5.6), sharex=True, gridspec_kw={"height_ratios": [1, 1.6]})
    ax[0].plot(t, g(p, "v(x1.vdiff2)", "x1.vdiff2"), color=C[0], label="pixel 2 VDIFF (inside)")
    ax[0].plot(t, g(p, "v(amon_pad)", "amon_pad"), color=C[2], ls="--", lw=0.9, label="ua[1] AMON pin")
    ax[0].set_ylim(0.4, 1.1); ax[0].set_ylabel("V"); ax[0].legend(loc="upper right")
    ax[0].set_title("Whole tile: STEP (+50 % on all 4 pixels) from 150 to 350 us, reset every 100 us")
    for i in range(4):
        on = g(p, f"v(uo{2*i})", f"uo{2*i}"); off = g(p, f"v(uo{2*i+1})", f"uo{2*i+1}")
        ax[1].plot(t, on / 3.3 * 0.8 + 2 * i, color=C[0], lw=1.2, label="ON" if i == 0 else None)
        ax[1].plot(t, off / 3.3 * 0.8 + 2 * i + 1, color=C[1], lw=1.2, label="OFF" if i == 0 else None)
    ax[1].set_yticks([2 * i + 0.4 for i in range(4)] + [2 * i + 1.4 for i in range(4)])
    ax[1].set_yticklabels([f"uo[{2*i}] ON{i}" for i in range(4)] + [f"uo[{2*i+1}] OFF{i}" for i in range(4)], fontsize=8)
    ax[1].set_ylim(-0.3, 8)
    for a in ax:
        for x in (150, 350):
            a.axvline(x, color="gray", ls=":", lw=0.8)
    ax[1].set_xlabel("time (us)")
    save(fig, "tile_events")
print("tile plot done")
