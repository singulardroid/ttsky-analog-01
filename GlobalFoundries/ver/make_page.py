#!/usr/bin/env python3
"""Results page: results/verification.html (self-contained, charts embedded)."""
import json, base64, math, html
from pathlib import Path
import numpy as np
import harness as H

OUT = H.ROOT / "results"
NAMES = {"A2": "A  standard DAVIS (rev 2)", "B2": "B  classic DVS", "C": "C  high-sensitivity DAVIS"}
COL = {"A2": "#d62728", "B2": "#2ca02c", "C": "#1f77b4", "A": "#999"}


def img(name):
    p = OUT / name
    if not p.exists():
        return f"<div class='missing'>missing: {name}</div>"
    b = base64.b64encode(p.read_bytes()).decode()
    return f"<img src='data:image/png;base64,{b}'>"


def f(x, nd=2, unit=""):
    if x is None or (isinstance(x, float) and math.isnan(x)):
        return "—"
    return f"{x:.{nd}f}{unit}"


def load(v):
    p = OUT / f"{v}.json"
    return json.loads(p.read_text()) if p.exists() else None


def pixel_summary_row(v, r):
    if not r:
        return f"<tr><td>{NAMES[v]}</td><td colspan='9'>not run</td></tr>"
    rp = r.get(f"{v}_ramp", {}); st = r.get(f"{v}_step_1e-09", {}); st10 = r.get(f"{v}_step_1e-11", {})
    mc = r.get("mc_summary", {}); nz = r.get(f"{v}_noise_1e-09", {})
    g = 0.251 if v != "C" else 1.32
    return (f"<tr><td style='color:{COL[v]};font-weight:600'>{NAMES[v]}</td>"
            f"<td>{f(rp.get('theta_on'),3)} / {f(rp.get('theta_off'),3)}</td>"
            f"<td>{f(mc.get('on_std'),3)} / {f(mc.get('off_std'),3)}<br><small>{mc.get('stuck','—')} stuck, {mc.get('wrong','—')} wrong of {mc.get('n','—')}</small></td>"
            f"<td>{f((st.get('lat_on') or float('nan'))*1e6,1)} / {f((st.get('lat_off') or float('nan'))*1e6,1)} µs</td>"
            f"<td>{f((st10.get('lat_on') or float('nan'))*1e6,0)} / {f((st10.get('lat_off') or float('nan'))*1e6,0)} µs</td>"
            f"<td>{st.get('wrong','—')} + {st.get('spurious','—')}</td>"
            f"<td>{f((st.get('power_nw') or float('nan'))/1e3,1)} µW</td>"
            f"<td>{f(nz.get('onoise_total',float('nan'))*1e3,1)} mV → {f(nz.get('onoise_total',float('nan'))/g*100,1)} %</td>"
            f"<td>{f(r.get('bias',{}).get('VON'),2)} / {f(r.get('bias',{}).get('VOFF'),2)} V</td></tr>")


def trim_table(v, r):
    if not r or "trim" not in r:
        return ""
    rows = ""
    for k, e in r["trim"].items():
        rp = e.get("ramp", {}); st = e.get("step", {})
        rows += (f"<tr><td>{k.replace('_',' ')} °C</td><td>{f(e.get('von'),3)}</td><td>{f(e.get('voff'),3)}</td>"
                 f"<td>{f(rp.get('theta_on'),3)} / {f(rp.get('theta_off'),3)}</td>"
                 f"<td>{f((st.get('lat_on') or float('nan'))*1e6,1)} / {f((st.get('lat_off') or float('nan'))*1e6,1)}</td>"
                 f"<td>{st.get('wrong','—')} / {st.get('spurious','—')}</td></tr>")
    return (f"<table><tr><th>corner / temp</th><th>VON (V)</th><th>VOFF (V)</th><th>θ ON / OFF after trim</th>"
            f"<th>latency ON / OFF at 1 nA (µs)</th><th>wrong / spurious</th></tr>{rows}</table>")


def pixel_section(v):
    r = load(v)
    if not r:
        return f"<h2>{NAMES[v]}</h2><p>battery not run.</p>"
    s = f"<h2 style='color:{COL[v]}'>{NAMES[v]}</h2>"
    s += "<div class='row'>" + img(f"chart_{v}_dc.png") + img(f"chart_{v}_thr.png") + "</div>"
    s += "<div class='row'>" + img(f"chart_{v}_latency.png") + img(f"chart_{v}_ac.png") + "</div>"
    s += "<div class='row'>" + img(f"chart_{v}_noise.png") + img(f"chart_{v}_mc.png") + "</div>"
    s += "<div class='row'>" + img(f"chart_{v}_corners.png") + "</div>"
    s += "<h3>Trim table: VON / VOFF that give the target threshold at each corner and temperature</h3>" + trim_table(v, r)
    if v == "C":
        s += ("<p><b>Monte Carlo note:</b> the auto-zeroed comparators cancel transistor mismatch, and the PDK's statistical model (sm141064) "
              "has no capacitor mismatch, so the simulated spread of C is essentially zero. On silicon the threshold of C is set by the ratios "
              "Cth / Caz and C1 / C2 (5 fF / 40 fF and 200 fF / 4 fF MOM caps): expect ~1–3 % relative spread from capacitor matching, i.e. "
              "σ(θ) ≈ 0.001, still far below A / B. Power during the 10 µs reset + 3 µs auto-zero is ~7 µA (vs 0.8 µA static), so the average "
              "rises with event rate; at −40 °C the slow comparator edges leave the output logic mid-level for tens of µs after an event "
              "(60–110 µA bursts) — worth a Schmitt stage on the C outputs.</p>")
    if v in ("A2", "B2"):
        s += ("<p><b>Corner note:</b> with the nominal pins (hatched bars) the pixel is blind or one-sided at ss / ff / sf / −40 °C: the amplifier "
              "reset level moves from 0.80 V (ss) to 0.58 V (ff) with the corner and VDB, so the voltage-biased comparators need the per-corner "
              "pins above. With those pins every corner reaches θ ≈ 0.20 both ways (solid bars). An instantaneous +50 % step at the slow "
              "corners (ss, fs, −40 °C) gives one wrong-polarity OFF glitch before the ON event: the photodiode node dips before the loop "
              "responds and the dip couples into VLOG through Cc; ramps do not show it.</p>")
    s += "<h3>Waveforms</h3><div class='row'>" + img(f"wave_{v}_step_1e-09.png") + img(f"wave_{v}_ramp.png") + "</div>"
    if v != "B2":
        s += "<div class='row'>" + img(f"wave_{v}_aps_5e-05.png") + img(f"wave_{v}_aps_1e-04.png") + "</div>"
        a1 = r.get(f"{v}_aps_1e-04", {}); a0 = r.get(f"{v}_aps_5e-05", {})
        s += (f"<p>APS frames: 50 µs exposure → swing {f(a0.get('vint_swing'),2)} V at vint, {a0.get('events_in_constant_light','—')} events in constant light; "
              f"150 µs → {f(a1.get('vint_swing'),2)} V, {a1.get('events_in_constant_light','—')} events; light step inside an exposure gives an ON after {f((a1.get('step_latency') or float('nan'))*1e6,1)} µs.</p>")
    return s


def blocks_section():
    p = OUT / "blocks.json"
    if not p.exists():
        return "<h2>Support blocks</h2><p>not run</p>"
    b = json.loads(p.read_text())
    e = b.get("emu", {}); bg = b.get("bias", {}); ob = b.get("obuf", {}); am = b.get("amux", {})
    s = "<h2>Support blocks</h2><table><tr><th>block</th><th>measured (tt, 27 °C)</th><th>corners / temperature</th></tr>"
    if e.get("_ok"):
        rat = e["ratio"]
        s += (f"<tr><td>photocurrent emulator (emu_mirror + emu_sink)</td><td>I(pixel)/IPH = {rat[0]*1e3:.2f}‰ at 0.1 µA … {rat[-1]*1e3:.2f}‰ at 100 µA "
              f"(spec IPH/500 = 2‰); STEP = ×{e['step_ratio'][2]:.2f}; floor {e['floor_en_off']*1e15:.0f} fA with EMU_EN low, {e['floor_iph0']*1e15:.0f} fA with IPH = 0; "
              f"pin voltage {e['viph'][0]:.2f}–{e['viph'][-1]:.2f} V</td><td>{b.get('emu_corners','')}</td></tr>")
    if bg.get("_ok"):
        s += (f"<tr><td>bias generator (IBIAS 1 µA)</td><td>VDB {bg['vdb']:.3f} V → {bg['i_vdb_replica']*1e6:.2f} µA per diff-amp load; IB_SF {bg['i_sf_total']*1e6:.2f} µA; "
              f"IB_BUF {bg['i_buf']*1e6:.1f} µA; pin at {bg['v_ibias']:.2f} V; total {bg['idd']*1e6:.1f} µA</td><td>{b.get('bias_corners','')}</td></tr>")
    if ob.get("_ok"):
        s += (f"<tr><td>monitor buffer obuf into 500 Ω + 5 pF</td><td>error ≤ {ob['err_max_mv']:.1f} mV over 0.15–2.3 V; f3dB {ob['f3db']/1e6:.2f} MHz; "
              f"1 V step rise/fall {ob['t_rise']*1e6:.2f} / {ob['t_fall']*1e6:.2f} µs; {ob['idd']*1e6:.0f} µA</td><td>{b.get('obuf_corners','')}</td></tr>")
    if am.get("_ok"):
        s += f"<tr><td>analog mux amux4 (one of the levels)</td><td>on-resistance {min(am['ron'])/1e3:.1f}–{am['ron_max']/1e3:.1f} kΩ over 0.2–3 V; off leakage {am['off_leak']*1e15:.1f} fA</td><td></td></tr>"
    s += "</table>"
    return s


def readout_section():
    p = OUT / "readout.json"
    if not p.exists():
        return "<h2>Readout: 27 pixels, output selector, AER</h2><p>tile simulation not finished.</p>"
    o = json.loads(p.read_text())
    s = "<h2>Readout: all 27 pixels through the output selector and a scanning readout</h2>"
    s += ("<p>Whole-tile ngspice run (xschem netlist of tt_um_singulardroid_davis: 9 A + 9 B + 9 C, emulator, bias, mux, selector) with a behavioural board: "
          f"any ON/OFF line high → after one full scan of the 7 groups ({o['t_scan']*1e6:.1f} µs) a global RST pulse (10 µs), AZ and EVEN for the C pixels. "
          f"Stimulus: 2 nA per pixel, +50 % step at 1 ms (all 27 fire within {f(o['burst_span_us'],1)} µs), back at 1.5 ms, a decade ramp 2–4 ms.</p>")
    s += "<div class='row'>" + img("chart_tile_events.png") + "</div><div class='row'>" + img("chart_tile_burst.png") + "</div>"
    s += (f"<table><tr><th>events generated (A / B / C)</th><th>reported by the board scan</th><th>lost to the global reset</th><th>global resets</th>"
          f"<th>board latency mean / p95 / max</th><th>on-chip scanner (10 MHz) latency mean / max</th><th>tile supply current</th><th>C threshold lines</th></tr>"
          f"<tr><td>{o['n_ideal']} ({o['counts'].get('a',0)} / {o['counts'].get('b',0)} / {o['counts'].get('c',0)})</td><td>{o['n_reported']}</td><td>{o['missed']}</td><td>{o['n_rst']}</td>"
          f"<td>{f(o['lat_board_us']['mean'],1)} / {f(o['lat_board_us']['p95'],1)} / {f(o['lat_board_us']['max'],1)} µs</td>"
          f"<td>{f(o['lat_chip_us']['mean'],2)} / {f(o['lat_chip_us']['max'],2)} µs</td><td>{o['idd_mA']*1e3:.0f} µA</td><td>VON_C {o['von_c']:.2f} V, VOFF_C {o['voff_c']:.2f} V (dividers)</td></tr></table>")
    s += """<h3>What the AER slot block has to do (derived from this run)</h3>
<p>The pixels have no handshake: an ON or OFF line goes high and stays high until the global RST. A readout therefore has three jobs: sample the 54 lines
fast enough that no line is missed, give every sample a timestamp, and reset. With one global RST every reset re-references all 27 pixels, so a pixel
can report at most one event per reset cycle, and any line that goes high after its group was scanned but before the reset is lost — that is the
"lost" column above: in a burst where all 27 pixels fire within 30 µs, a 3.5 µs group scan followed by one global reset throws most of them away.
The cycle (scan + RST 10 µs + AZ 3 µs + EVEN 2 µs for C) is also the refractory period of the whole tile.
The on-chip block in the 84 × 240 µm slot: a 54-bit sampler at 10 MHz, a 6-bit address + polarity + 16-bit timestamp encoder, a FIFO of 64 words,
a serial or 8-bit parallel output on uo_out, and the RST / AZ / EVEN sequencer. Per-pixel reset lines (54 more wires through the lattice) would remove the
tile-wide refractory period; that is the per-pixel-reset decision still open in the spec.</p>"""
    return s


def changes_section():
    return """<h2>Design changes made during verification</h2>
<table><tr><th>what</th><th>why (measured)</th><th>where</th></tr>
<tr><td>Photoreceptor loop compensation: Cc 10 fF (VLOG–PD) + Cg 20 fF (VLOG–VSS), cell logpr_c</td><td>uncompensated: 9.5 dB peaking at 100 pA, 6 dB at 10 pA, wrong-polarity events on 10–100 pA steps. Compensated: ≤ 0.3 dB everywhere, no wrong events; latency at 1 nA 1.4 → 3 µs</td><td>A rev 2, B</td></tr>
<tr><td>APS drain cascode Mac (gate VDB) between the integration node and Mfb</td><td>without it a 150 µs frame caused 11 false events (frame reset kicks VLOG by 4 mV); with it 0 events, VLOG disturbance 9 µV</td><td>A rev 2, C</td></tr>
<tr><td>VON / VOFF nominal 2.5 / 2.25 → 2.465 / 2.31 V; board acknowledge (RST pulse) width specified ≥ 3 µs (10 µs used here)</td><td>θ depends on how long the amplifier is held in reset: 0.235 at 0.3 µs, 0.21 at 1 µs, 0.175 at 3 µs, 0.16 at 10 µs and beyond (A, VON 2.46 V) — the reset settles in ~3 µs, so the ack width is part of the threshold calibration. With a settled reset θ vs VON is smooth: 0.10 at 2.44 V … 0.28 at 2.50 V (×1.4 per 20 mV), VOFF 0.47 at 2.20 … 0.09 at 2.37 V; the pins still want ≤ 10 mV accuracy (DAC) and a per-chip trim</td><td>A, B; board / AER sequencer</td></tr>
<tr><td>Simulation method: Gear integration, behavioural ack sources scaled to µA</td><td>the default trapezoidal integration rang after every reset edge (µA-level phantom currents through the reset switch gate, supply currents not conserved) and produced paired, irregular events that looked like incomplete resets; with Gear the events are evenly spaced and the supply currents balance to nA</td><td>ver/harness.py</td></tr>
<tr><td>Testbench: real biasgen in every pixel test (not ideal VDB / 100 nA); biasgen Mpsf m = 4 → 28</td><td>VDB from the biasgen moves 2.22 (ss) … 2.48 V (ff) and the trims below are taken with it; the tile biasgen was sized for 4 pixels, so 27 pixels would have had ~15 nA per SF instead of 100 nA</td><td>tile (biasgen.sch, build_top.py), ver/harness.py</td></tr>
<tr><td>Trim procedure: VON first, then VOFF with the trimmed VON; coarse 50 mV sweep + fine 10 mV sweep</td><td>at ff / sf the ON comparator saturates with the nominal VON (amp reset level 0.58 V vs 0.69 V at tt), which blanked every OFF event — the old table showed nan there; the ss / −40 °C C entries were ngspice operating-point failures of the behavioural ack (fixed with tanh sources + uic), not circuit failures</td><td>ver/pixel_tests.py</td></tr>
<tr><td>Pixel C designed: logpr with Cg 100 fF, gain-50 amp (C1 200 fF / C2 4 fF, long devices, minimum reset switch), auto-zeroed comparators (Caz 40 fF, Cth 5 fF), in-pixel AZ re-timing (3 inverters), EVEN gating (2 NOR)</td><td>θ ≈ 0.04–0.05 with 0 wrong events at 10 pA–10 nA; noise 1.3 % rms; thresholds set by VON·Cth/Caz/gain = 0.095·VON and VOFF</td><td>C (new)</td></tr>
<tr><td>Two global digital lines for C: AZ (uio_in[6]) and EVEN (uio_in[7]); C's threshold lines from VON/VOFF through dividers (÷7.6, ÷4.5) or dedicated pins</td><td>C needs 0.3–0.5 V where A/B need 2.25–2.5 V on the same pins</td><td>tile, decision for Pavel</td></tr>
<tr><td>Output selector 8 × 8:1 (osel8), monitor mux 32:1 (amux32), group select on uio_in[5:3]</td><td>27 pixels = 54 event lines on 8 pins; 12 monitor nodes</td><td>tile</td></tr>
</table>"""


def matrix_section():
    rows = [("photo_emul / emu_sink", "✓", "✓", "✓", "—", "—", "—", "85 °C floor", "cells clean", "—", "—"),
            ("sf_buf, logpr_c, diffamp, cmp_onoff", "✓", "✓ (in pixel)", "✓ (in pixel)", "✓ (in pixel)", "✓ (in pixel)", "✓ (in pixel)", "✓ (in pixel)", "in strips", "—", "—"),
            ("obuf, amux", "✓", "✓", "—", "—", "—", "—", "—", "cells clean", "—", "—"),
            ("biasgen", "✓", "✓", "—", "—", "—", "—", "—", "cell clean", "—", "—"),
            ("Pixel A rev 2 (davis_pixel_v2)", "✓", "✓", "✓ 5 corners + trim", "✓ 50 runs", "✓ .noise", "✓ AC, peaking", "✓ −40 / 85 °C + trim", "strip (rev 1 devices) clean", "—", "—"),
            ("Pixel B (dvs_pixel)", "✓", "✓", "✓ 5 corners + trim", "✓ 50 runs", "✓", "✓", "✓ −40 / 85 °C + trim", "strip (rev 1) clean", "—", "—"),
            ("Pixel C (hs_pixel)", "✓", "✓", "✓ 5 corners + trim", "✓ 50 runs (no cap mismatch in PDK)", "✓", "✓", "✓ −40 / 85 °C + trim", "placeholder strip", "—", "—"),
            ("Tile top, 27 pixels", "✓ xschem", "✓ whole-tile transient with board model", "—", "—", "—", "—", "—", "v5 placement clean", "—", "—"),
            ("AER readout block", "spec only", "behavioural (Python scanner)", "—", "—", "—", "—", "—", "slot reserved", "—", "—")]
    s = "<h2>Verification matrix after this run</h2><table><tr><th>block</th><th>schematic</th><th>tt sim</th><th>corners</th><th>Monte Carlo</th><th>noise</th><th>AC / stability</th><th>temperature</th><th>DRC</th><th>LVS / PEX</th><th>silicon</th></tr>"
    for r in rows:
        s += "<tr>" + "".join(f"<td>{c}</td>" for c in r) + "</tr>"
    return s + "</table><p>Still open: LVS and parasitic extraction need routed strips (next step: route A rev 2), and the strips themselves must be regenerated for the rev-2 device lists (A: +2 caps +1 transistor; C: 404 fF of capacitors, ~75 % more than A — it does not fit the 82 µm pitch at 24 µm height without reducing Cg to 50 fF and Caz to 25 fF, or a taller C row).</p>"


def main():
    A2, B2, C = load("A2"), load("B2"), load("C")
    rows = "".join(pixel_summary_row(v, r) for v, r in (("A2", A2), ("B2", B2), ("C", C)))
    head = f"""<!DOCTYPE html><html><head><meta charset='utf-8'><title>DAVIS GF180 tile — verification results</title>
<style>body{{font-family:system-ui,sans-serif;max-width:1500px;margin:20px auto;color:#222;line-height:1.4}}
img{{max-width:100%;height:auto}} .row{{display:flex;gap:12px;flex-wrap:wrap;margin:8px 0}} .row img{{flex:1 1 45%;min-width:420px}}
table{{border-collapse:collapse;margin:10px 0;font-size:14px}} th,td{{border:1px solid #ccc;padding:5px 8px;text-align:left;vertical-align:top}} th{{background:#f3f3f3}}
h2{{border-bottom:2px solid #ddd;padding-bottom:4px;margin-top:36px}} .missing{{color:#a00;border:1px dashed #a00;padding:10px}} small{{color:#666}}
.key{{background:#fff8e1;border-left:4px solid #f0b400;padding:10px 14px;margin:12px 0}}</style></head><body>
<h1>DAVIS GF180 tile — verification results</h1>
<p>ngspice 42 + GF180MCU-D models (sm141064), all pixels from the xschem rev-2 schematics (GlobalFoundries/xschem/build_pixels_v2.py). Conditions unless stated: tt, 27 °C, 3.3 V, 8×8 µm photodiode model, +50 % / −33 % steps, decade contrast ramps at 10–20 ms per decade, behavioural board acknowledge (RST 10 µs after an event), VDB and the SF bias from the real bias generator loaded by the other 26 pixels' SF diodes. θ is the mean ln-contrast per event along the ramp. Generated {__import__('datetime').date.today().isoformat()}.</p>
<div class='key'><b>Headline (15 Nov rerun):</b> all three pixels work at every corner and temperature once VON/VOFF are trimmed — the trim tables below are what the board has to drive. A and B are the same front end (θ 0.17 / 0.23 at the nominal pins, Monte Carlo σ 0.03, 0 stuck, 0 wrong of 50);
C reaches 4–5 % with the nominal pins at all corners, 0 wrong events, zero simulated mismatch spread (auto-zero), but needs its own threshold levels (0.3–0.5 V) and two digital lines (AZ, EVEN).
The contrast threshold of A/B depends on the acknowledge width (settles after ~3 µs) — the board's ack is part of the calibration. Nothing is post-layout yet.</div>
<h2>Pixel summary (tt, 27 °C)</h2>
<table><tr><th>pixel</th><th>θ ON / OFF (ln)</th><th>MC σ ON / OFF</th><th>latency at 1 nA</th><th>latency at 10 pA</th><th>wrong + spurious (1 nA step)</th><th>power</th><th>noise at VDIFF → contrast rms</th><th>VON / VOFF</th></tr>{rows}</table>
"""
    body = pixel_section("A2") + pixel_section("B2") + pixel_section("C") + blocks_section() + readout_section() + changes_section() + matrix_section()
    body += "<h2>Pixel A rev 1 (as drawn on 11 Nov) for reference</h2><div class='row'>" + img("chart_A_thr.png") + img("chart_A_ac.png") + "</div><div class='row'>" + img("chart_A_corners.png") + img("chart_A_mc.png") + "</div>"
    (OUT / "verification.html").write_text(head + body + "</body></html>")
    print("wrote", OUT / "verification.html")


if __name__ == "__main__":
    main()
