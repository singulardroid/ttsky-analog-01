#!/usr/bin/env python3
"""Whole-tile simulation (27 pixels from the xschem netlist) with a behavioural board/periphery that scans the 54 ON/OFF
lines group by group and issues the global RST (+ AZ / EVEN for pixel C), then a Python model of the readout:
PIO group scan (TT board) and an on-chip AER scanner (the slot block). Outputs results/readout.json + charts."""
import re, json, math, sys
import numpy as np
import harness as H

T_SCAN = 3.5e-6      # board: 7 groups x 0.5 us
T_RST = 10e-6       # board ack width; the A/B amplifier needs >= 10 us to reset fully (see pixel_tests.T_ACK)
AZ_HOLD, EV_HOLD = 3e-6, 2e-6
GROUPS = 7


def tile_subckt():
    s = (H.ROOT / "lib/cells_xschem.spice").read_text()
    m = re.search(r"\.subckt tt_um_singulardroid_davis .*?\n\.ends", s, re.S)
    t = m.group(0).replace(".subckt tt_um_singulardroid_davis", ".subckt tt_tile_rd")
    # pixel C threshold lines from resistive dividers on VON / VOFF (design option A; ideal resistors here)
    t = re.sub(r"^(xc\d+ VDPWR pd_c\d+ ua\[5\] VDB )ua\[3\] ua\[4\]", r"\1von_c voff_c", t, flags=re.M)
    t = t.replace("\n.ends", "\nRd1a ua[3] von_c 660k\nRd1b von_c VGND 100k\nRd2a ua[4] voff_c 350k\nRd2b voff_c VGND 100k\n.ends")
    return t


def lines():
    out = []
    for tag in "abc":
        for i in range(9):
            out += [f"on_{tag}{i}", f"off_{tag}{i}"]
    return out


def build_deck(iph=1e-6, corner="typical", temp=27):
    L = lines()
    anyexpr = " + ".join(f"(v(x1.{n}) > 1.65)" for n in L)
    pins = ("VDPWR VGND ui7 ui6 ui5 ui4 ui3 ui2 ui1 ui0 uioi7 uioi6 uioi5 uioi4 uioi3 uioi2 uioi1 uioi0 ena clk rst_n "
            "uo7 uo6 uo5 uo4 uo3 uo2 uo1 uo0 uioo7 uioo6 uioo5 uioo4 uioo3 uioo2 uioo1 uioo0 "
            "uiooe7 uiooe6 uiooe5 uiooe4 uiooe3 uiooe2 uiooe1 uiooe0 ua7 ua6 ua5 ua4 ua3 ua2 ua1 ua0")
    deck = H.header(corner, temp, title="tile readout") + tile_subckt() + f"""
x1 {pins} tt_tile_rd
V1 VDPWR 0 3.3
Rg VGND 0 1u
Vena ena 0 3.3
Vclk clk 0 0
Vrstn rst_n 0 3.3
* stimulus: emulator 1 uA (2 nA per pixel) with a +50 % step 1.0-1.5 ms, then a decade ramp 2-4 ms
Iph VDPWR ua0 pwl(0 {iph:.3g} 2m {iph:.3g} 2.2m {iph*1.26:.3g} 2.4m {iph*1.58:.3g} 2.6m {iph*2:.3g} 2.8m {iph*2.51:.3g} 3m {iph*3.16:.3g} 3.3m {iph*3.16:.3g})
Ibias VDPWR ua2 1u
Vemu ui4 0 3.3
Vstep ui5 0 pwl(0 0 1m 0 1.00005m 3.3 1.5m 3.3 1.50005m 0)
Vrstb ui1 0 0
Vtxb ui2 0 0
Vsel ui3 0 0
Vs0 ui6 0 0
Vs1 ui7 0 3.3
Vs2 uioi0 0 0
Vs3 uioi1 0 0
Vs4 uioi2 0 0
Vg0 uioi3 0 0
Vg1 uioi4 0 0
Vg2 uioi5 0 0
Von ua3 0 2.43
Voff ua4 0 2.25
Vpr ua5 0 2.7
Ramon ua1 amon_pad 500
Camon amon_pad 0 5p
* ---- board / periphery model: any line high -> after T_SCAN a global RST pulse; AZ, EVEN for pixel C
Bany any 0 V = {anyexpr}
Vinit init 0 PWL(0 3.3 500u 3.3 500.01u 0)
BchgS capS 0 I = ((v(any) > 0.5) && (v(capS) < 3.3)) ? -3.3e-14 / {2*T_SCAN:.3g} : 0
BdisS capS 0 I = (v(cap) > 3.2) ? v(capS) * 1e-5 : 0
CcapS capS 0 10f
Bev ev 0 V = 3.3 / (1 + exp(-(v(capS) - 1.65) / 0.02))
Bchg cap 0 I = -(3.3 - v(cap)) * 1e-5 / (1 + exp(-(v(ev) - 1.65) / 0.05))
Ccap cap 0 10f
Rdis cap 0 {T_RST / 0.693 / 1e-14:.4g}
Brst RSTg 0 V = 3.3 / (1 + exp(-(max(v(cap), v(init)) - 1.65) / 0.05))
Vrst ui0 RSTg 0
Bchg2 cap2 0 I = -(3.3 - v(cap2)) * 1e-5 / (1 + exp(-(v(RSTg) - 1.65) / 0.05))
Ccap2 cap2 0 10f
Rdis2 cap2 0 {AZ_HOLD / 0.693 / 1e-14:.4g}
Baz AZg 0 V = 3.3 / (1 + exp(-(v(cap2) - 1.65) / 0.05))
Vaz uioi6 AZg 0
Bchg3 cap3 0 I = -(3.3 - v(cap3)) * 1e-5 / (1 + exp(-(max(v(AZg), v(RSTg)) - 1.65) / 0.05))
Ccap3 cap3 0 10f
Rdis3 cap3 0 {EV_HOLD / 0.693 / 1e-14:.4g}
Beven EVg 0 V = 3.3 / (1 + exp((v(cap3) - 1.65) / 0.05))
Veven uioi7 EVg 0
.ic v(cap)=0 v(cap2)=3.3 v(cap3)=3.3 v(capS)=0
.control
tran 0.5u 3.3m
wrdata lines.txt {" ".join(f"v(x1.{n})" for n in L)}
wrdata ctrl.txt v(RSTg) v(AZg) v(EVg) v(any) v(x1.vdiff_a0) v(x1.vdiff_b0) v(x1.vdiff_c0) v(amon_pad) v(x1.von_c) v(x1.voff_c) v(uo0) v(uo1) i(V1)
quit
.endc
"""
    return deck


def run_tile(name="tile_rd", **kw):
    r = H.run(name, build_deck(**kw), timeout=7200)
    return r


def analyse(name="tile_rd", t_group=0.5e-6):
    rundir = H.BUILD / name
    L = lines()
    t, ys = H.wrdata(rundir, "lines.txt")
    tc, (rst, az, ev, anyv, vda, vdb, vdc, amon, vonc, voffc, uo0, uo1, i1) = H.wrdata(rundir, "ctrl.txt")
    rst_rise = H.count_pulses(tc, rst, dead=0.5e-6)
    # ideal events: rising edges of each line
    ideal = []
    for k, n in enumerate(L):
        for x in H.count_pulses(t, ys[k], dead=0.5e-6):
            ideal.append((x, n))
    ideal.sort()
    # board model: PIO scans group g at times t = t0 + g*t_group (mod T_SCAN); a line is reported the first time it is sampled high since the last RST
    T_scan = GROUPS * t_group
    reported = []
    last_rst = -1.0
    seen = set()
    samples = np.arange(0, t[-1], t_group)
    rst_idx = 0
    rst_times = rst_rise
    for ts in samples:
        while rst_idx < len(rst_times) and rst_times[rst_idx] <= ts:
            last_rst = rst_times[rst_idx]; rst_idx += 1; seen = set()
        g = int(round(ts / t_group)) % GROUPS
        for b in range(8):
            li = 8 * g + b
            if li >= len(L):
                continue
            k = np.searchsorted(t, ts)
            if k < len(t) and ys[li][min(k, len(t) - 1)] > 1.65 and (li not in seen):
                seen.add(li)
                reported.append((ts, L[li]))
    # match reported to ideal: for each ideal edge, the first report of that line after the edge and before the next RST
    lat = []
    missed = 0
    rep_by_line = {}
    for ts, n in reported:
        rep_by_line.setdefault(n, []).append(ts)
    for x, n in ideal:
        nxt_rst = next((r for r in rst_times if r > x), 1e9)
        cand = [ts for ts in rep_by_line.get(n, []) if x <= ts < nxt_rst + 1e-9]
        if cand:
            lat.append(cand[0] - x)
        else:
            missed += 1
    lat = np.array(lat)
    # on-chip scanner model: all 54 lines sampled every t_clk; first high sample after an edge = report
    def scanner(t_clk):
        la = []
        for x, n in ideal:
            la.append(math.ceil(x / t_clk) * t_clk - x)
        return np.array(la)
    la_chip = scanner(100e-9)
    # per-array event counts
    counts = {}
    for x, n in ideal:
        a = n.split("_")[1][0]
        counts[a] = counts.get(a, 0) + 1
    burst = [x for x, n in ideal if 1.0e-3 <= x < 1.1e-3]
    out = dict(n_ideal=len(ideal), n_reported=len(reported), missed=missed, n_rst=len(rst_times),
               lat_board_us=dict(mean=float(lat.mean() * 1e6) if len(lat) else None, max=float(lat.max() * 1e6) if len(lat) else None,
                                 p95=float(np.percentile(lat, 95) * 1e6) if len(lat) else None),
               lat_chip_us=dict(mean=float(la_chip.mean() * 1e6), max=float(la_chip.max() * 1e6)),
               counts=counts, burst_events=len(burst),
               burst_span_us=float((max(burst) - min(burst)) * 1e6) if burst else None,
               idd_mA=float(-np.mean(i1[np.searchsorted(tc, 0.9e-3):np.searchsorted(tc, 0.99e-3)]) * 1e3),
               von_c=float(vonc[-1]), voff_c=float(voffc[-1]), t_group=t_group, t_scan=T_scan)
    return out, dict(t=t, ys=ys, tc=tc, rst=rst, ideal=ideal, reported=reported, lat=lat, vda=vda, vdb=vdb, vdc=vdc, amon=amon, uo0=uo0, uo1=uo1)


def charts(out, w):
    import matplotlib; matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    L = lines()
    fig, ax = plt.subplots(3, 1, figsize=(13, 9), sharex=True)
    for x, n in w["ideal"]:
        a = n.split("_")[1][0]; pol = n.split("_")[0]
        row = L.index(n)
        ax[0].plot([x * 1e3], [row], marker="|" if pol == "on" else "_", color={"a": "#d62728", "b": "#2ca02c", "c": "#1f77b4"}[a], ms=6, mew=1.5)
    ax[0].set_ylabel("line (A0..A8, B0..B8, C0..C8; ON | / OFF -)"); ax[0].set_title("events of all 27 pixels (emulator +50 % step at 1 ms, back at 1.5 ms, half-decade ramp 2-3 ms)")
    ax[0].set_yticks([0, 18, 36, 53]); ax[0].set_yticklabels(["A0", "B0", "C0", "C8"])
    ax[1].plot(w["tc"] * 1e3, w["vda"], label="A0 VDIFF", color="#d62728"); ax[1].plot(w["tc"] * 1e3, w["vdb"], label="B0 VDIFF", color="#2ca02c"); ax[1].plot(w["tc"] * 1e3, w["vdc"], label="C0 VDIFF", color="#1f77b4")
    ax[1].legend(loc="upper right"); ax[1].set_ylabel("V")
    ax[2].plot(w["tc"] * 1e3, w["rst"], label="global RST (board)"); ax[2].plot(w["tc"] * 1e3, w["uo0"] + 4, label="uo_out[0] (A0 ON)"); ax[2].plot(w["tc"] * 1e3, w["uo1"] + 8, label="uo_out[1] (A0 OFF)")
    ax[2].legend(loc="upper right"); ax[2].set_xlabel("ms")
    fig.tight_layout(); fig.savefig(H.ROOT / "results/chart_tile_events.png", dpi=100); plt.close(fig)
    fig, ax = plt.subplots(1, 2, figsize=(11, 4))
    ax[0].hist(w["lat"] * 1e6, bins=30); ax[0].set_xlabel("us"); ax[0].set_title(f"board readout latency (7 groups x {out['t_group']*1e6:.1f} us scan)")
    k = (w["tc"] > 0.99e-3) & (w["tc"] < 1.03e-3)
    ax[1].plot(w["tc"][k] * 1e6, w["rst"][k], label="RST"); ax[1].plot(w["tc"][k] * 1e6, w["vda"][k] * 3, label="A0 VDIFF x3")
    for x, n in w["ideal"]:
        if 0.99e-3 < x < 1.03e-3:
            ax[1].axvline(x * 1e6, color="#999", lw=0.5)
    ax[1].legend(); ax[1].set_xlabel("us"); ax[1].set_title("the +50 % burst: 27 pixels, one global reset")
    fig.tight_layout(); fig.savefig(H.ROOT / "results/chart_tile_burst.png", dpi=100); plt.close(fig)


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "analyse":
        out, w = analyse()
    else:
        r = run_tile()
        print("ok" if r.ok else "FAILED", r["_t"])
        if not r.ok:
            print(r.out[-2000:]); sys.exit(1)
        out, w = analyse()
    print(json.dumps(out, indent=1))
    (H.ROOT / "results/readout.json").write_text(json.dumps(out, indent=1))
    charts(out, w)
