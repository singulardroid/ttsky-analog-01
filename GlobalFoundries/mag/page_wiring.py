#!/usr/bin/env python3
"""Review page of the pixel wiring: python3 page_wiring.py  ->  ../docs/pixel_wiring.html (self-contained)

Reads wiring_<kind>.json, check_pixel_<kind>.txt and draws the routed columns with draw_pixels.py.
"""
import io
import json
import os
import re

import draw_pixels
import route_pixel as rp

KINDS = [k for k in "ABC" if os.path.exists(f"wiring_{k}.json")]
NAMES = {"A": "standard DAVIS", "B": "classic DVS", "C": "high-sensitivity DAVIS"}

CSS = """
/* layout: one reading column; the to-scale drawing is the centre piece and scrolls inside its own frame */
:root {
  --bg: #f5f6f8; --panel: #ffffff; --ink: #18202b; --muted: #5d6877; --line: #d5dae1; --accent: #1f5fa8;
  --good: #1d7a46; --bad: #b3261e; --warn: #8a5a00;
  --m1: #8a919c; --m2: #2b6cb8; --m3: #c9412f; --m4: #c79400; --via: #111820; --cap: #b9a98a; --pd: #7aa37a;
  --font-display: "Space Grotesk", "Segoe UI", system-ui, sans-serif;
  --font-body: "Inter", "Segoe UI", system-ui, sans-serif;
  --font-mono: ui-monospace, "SF Mono", Menlo, Consolas, monospace;
}
@media (prefers-color-scheme: dark) { :root:not([data-theme="light"]) {
  --bg: #12161c; --panel: #1a2029; --ink: #e6eaf0; --muted: #98a3b3; --line: #2e3744; --accent: #7fb2ee;
  --good: #5cc48a; --bad: #f08a80; --warn: #e2b354;
  --m1: #6f7885; --m2: #5a9be6; --m3: #ee6a57; --m4: #e3b52e; --via: #f2f4f7; --cap: #7d7361; --pd: #5f8a5f;
  color-scheme: dark } }
:root[data-theme="dark"] {
  --bg: #12161c; --panel: #1a2029; --ink: #e6eaf0; --muted: #98a3b3; --line: #2e3744; --accent: #7fb2ee;
  --good: #5cc48a; --bad: #f08a80; --warn: #e2b354;
  --m1: #6f7885; --m2: #5a9be6; --m3: #ee6a57; --m4: #e3b52e; --via: #f2f4f7; --cap: #7d7361; --pd: #5f8a5f;
  color-scheme: dark }
body { background: var(--bg); color: var(--ink); font-family: var(--font-body); font-size: 15px; line-height: 1.55;
  padding-left: max(16px, env(safe-area-inset-left, 0px)); padding-right: max(16px, env(safe-area-inset-right, 0px)); padding-block: 28px 56px; }
main { max-width: 1180px; margin: 0 auto; display: grid; gap: 28px; }
main > * { min-width: 0; }
h1, h2 { font-family: var(--font-display); text-wrap: balance; margin: 0; letter-spacing: -0.01em; }
h1 { font-size: 30px; }
h2 { font-size: 20px; }
h3 { font-family: var(--font-display); font-size: 16px; margin: 8px 0 0; }
thead tr + tr th { font-weight: 400; color: var(--muted); font-size: 12.5px; }
p { margin: 0; max-width: 68ch; }
.lede { font-size: 17px; }
.stamp { color: var(--muted); font-size: 13px; }
section { display: grid; gap: 12px; }
.status { display: grid; grid-template-columns: repeat(auto-fit, minmax(230px, 1fr)); gap: 12px; }
.status div { background: var(--panel); border: 1px solid var(--line); border-radius: 6px; padding: 12px 14px; display: grid; gap: 4px; }
.status b { font-family: var(--font-display); font-size: 15px; }
.status span { color: var(--muted); font-size: 13.5px; }
.tag { font-size: 11.5px; letter-spacing: 0.06em; text-transform: uppercase; font-weight: 600; }
.status .done { color: var(--good); } .status .open { color: var(--warn); } .status .fail { color: var(--bad); }
.scroll { overflow-x: auto; }
table { border-collapse: collapse; font-variant-numeric: tabular-nums; width: 100%; background: var(--panel); border: 1px solid var(--line); }
th, td { padding: 7px 12px; border-bottom: 1px solid var(--line); text-align: right; white-space: nowrap; }
th:first-child, td:first-child { text-align: left; }
thead th { font-family: var(--font-display); font-weight: 600; font-size: 13.5px; }
tbody th { font-weight: 500; color: var(--muted); }
td.ok { color: var(--good); font-weight: 600; } td.no { color: var(--bad); font-weight: 600; }
table.files td, table.files th { text-align: left; white-space: normal; }
.frame { background: var(--panel); border: 1px solid var(--line); border-radius: 6px; overflow: auto; max-height: 82vh; }
.frame svg { display: block; }
.legend { display: flex; flex-wrap: wrap; gap: 6px 18px; font-size: 13px; color: var(--muted); }
.legend i { display: inline-block; width: 22px; height: 10px; margin-right: 6px; vertical-align: -1px; }
svg text { font-family: var(--font-body); fill: var(--muted); }
svg .bus { font-size: 8.5px; }
svg .head { font-family: var(--font-display); font-size: 15px; font-weight: 600; fill: var(--ink); }
svg .outline { fill: none; stroke: var(--line); stroke-dasharray: 4 3; }
svg .rail { fill: var(--m4); opacity: 0.16; }
svg .evband { fill: var(--m4); opacity: 0.07; }
svg .track { stroke: var(--m4); stroke-width: 1; opacity: 0.45; }
svg .m1 { fill: var(--m1); opacity: 0.55; }
svg .cap { fill: var(--cap); opacity: 0.5; }
svg .m2 { fill: var(--m2); opacity: 0.8; }
svg .m3 { fill: var(--m3); opacity: 0.62; }
svg .m4 { fill: var(--m4); opacity: 0.8; }
svg .via { fill: var(--via); }
svg .v3 { fill: var(--m4); stroke: var(--via); stroke-width: 0.8; }
svg path:hover { opacity: 1; stroke: var(--ink); stroke-width: 1; }
svg .band { fill: var(--m1); opacity: 0.25; }
svg .capbox { fill: var(--cap); opacity: 0.45; stroke: var(--ink); stroke-width: 1; }
svg .capname { font-family: var(--font-display); font-size: 12px; font-weight: 600; fill: var(--ink); }
svg .lab { font-size: 11.5px; fill: var(--ink); }
svg .captiny { font-size: 9px; fill: var(--ink); }
svg .blocked { fill: var(--bad); opacity: 0.28; }
svg .chan { fill: var(--accent); opacity: 0.22; stroke: var(--accent); stroke-width: 1; }
svg .chanlab { font-size: 10px; fill: var(--accent); font-weight: 600; }
svg .limit { stroke: var(--bad); stroke-width: 1.5; stroke-dasharray: 6 4; }
.opts { display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 16px; align-items: end; }
.opt { display: grid; gap: 4px; min-width: 0; }
.opt b { font-family: var(--font-display); }
.opt span { font-size: 13px; }
.opt .frame { overflow-x: auto; }
.opt .fail { color: var(--bad); } .opt .done { color: var(--good); }
table.trade td, table.trade th { text-align: left; white-space: normal; vertical-align: top; }
ol, ul { margin: 0; padding-left: 20px; max-width: 72ch; display: grid; gap: 6px; }
code { font-family: var(--font-mono); font-size: 0.92em; }
.cols { display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 24px; }
.cols > div { display: grid; gap: 10px; align-content: start; min-width: 0; }
"""


def results(kind):
    txt = open(f"check_pixel_{kind}.txt").read() if os.path.exists(f"check_pixel_{kind}.txt") else ""
    def line(pat):
        m = re.search(r"^\s+(ok|FAIL)\s+" + pat + r"(.*)$", txt, re.M)
        return (m.group(1) == "ok", m.group(2).strip()) if m else (None, "not run")
    return dict(drc_h=line("hierarchical: "), drc_f=line("flattened: "), probes=line(r"(?=\d+ of \d+ probes)"),
                opens=line("opens: "), shorts=line("shorts: "), netgen=line("netgen: "),
                fingers=line("transistor fingers: "), all="all checks pass" in txt)


def cell(v):
    ok, text = v
    return f'<td class="{"ok" if ok else "no"}">{text}</td>' if ok is not None else "<td>not run</td>"


def cap_diagram(kind):
    """to-scale sketch of the capacitor block above the transistor band, with the nets on the plates"""
    P = rp.build(kind)
    caps = {}
    for p in P["pins"]:
        if p.access == "touch" and p.outline[1] > 40:
            caps.setdefault(p.name.split(".")[0], {})[p.name.split(".")[1]] = (p.net, p.outline)
    S, W = 14.0, P["W"]
    y0, y1 = 44.0, max(v["A"][1][3] for v in caps.values()) + 1.5
    X0 = 16
    o = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W * S + 2 * X0 + 130:.0f} {(y1 - y0) * S:.0f}" width="{W * S + 2 * X0 + 130:.0f}" '
         f'height="{(y1 - y0) * S:.0f}" role="img" aria-label="Capacitor block of pixel {kind}, to scale">']
    Y = lambda v: (y1 - v) * S
    o.append(f'<rect class="band" x="{X0}" y="{Y(46.6):.1f}" width="{W * S:.1f}" height="{(46.6 - y0) * S:.1f}"/>')
    o.append(f'<text class="lab" x="{X0 + W * S / 2:.1f}" y="{Y(44.9):.1f}" text-anchor="middle">transistor band: every wire starts here</text>')
    for name, v in caps.items():
        (na, ob), (nb, _) = v["A"], v["B"]
        o.append(f'<rect class="capbox" x="{X0 + ob[0] * S:.1f}" y="{Y(ob[3]):.1f}" width="{(ob[2] - ob[0]) * S:.1f}" height="{(ob[3] - ob[1]) * S:.1f}"/>')
        cx, cy = X0 + (ob[0] + ob[2]) / 2 * S, Y((ob[1] + ob[3]) / 2)
        small = ob[3] - ob[1] < 4
        if small:
            o.append(f'<text class="capname" x="{X0 + ob[2] * S + 8:.1f}" y="{cy + 4:.1f}">{name}: {na} | {nb}</text>')
        else:
            o.append(f'<text class="capname" x="{cx:.1f}" y="{cy - 6:.1f}" text-anchor="middle">{name}</text>')
        if not small:
            o.append(f'<text class="lab" x="{cx:.1f}" y="{cy + 11:.1f}" text-anchor="middle">{na} | {nb}</text>')
    o.append("</svg>")
    return "\n".join(o)


def fnum(v, unit="", digits=3):
    if v is None or v != v:
        return "–"
    return f"{v:.{digits}g}{unit}"


def post_section(kinds):
    """parasitic extraction and the simulated comparison of the drawn pixel with its schematic"""
    par = {k: json.load(open(f"parasitics_{k}.json")) for k in kinds if os.path.exists(f"parasitics_{k}.json")}
    post = {k: json.load(open(f"../ver/results/post_{k}.json")) for k in kinds if os.path.exists(f"../ver/results/post_{k}.json")}
    if not par:
        return ""
    ks = [k for k in kinds if k in par]
    # designed capacitors
    names = [d["name"] for d in par[ks[0]]["designed_capacitors"]]
    crow = ""
    for n in names:
        crow += f"<tr><th>{n}</th>"
        for k in ks:
            d = next((x for x in par[k]["designed_capacitors"] if x["name"] == n), None)
            crow += (f"<td>{d['schematic_fF']:.0f} fF</td><td>{d['layout_fF']:.1f} fF</td><td>{d['layout_fF'] / d['schematic_fF']:.2f}</td>" if d else "<td></td><td></td><td></td>")
        crow += "</tr>"
    gain = "".join(f"<td colspan='3'>{next(x for x in par[k]['designed_capacitors'] if x['name'] == 'C1')['layout_fF'] / next(x for x in par[k]['designed_capacitors'] if x['name'] == 'C2')['layout_fF']:.2f} (schematic 10.00)</td>" for k in ks)
    # wiring parasitics of the sensitive nets
    sens = [("PD", "photodiode node"), (None, "amplifier input, floating"), ("VLOG", "photoreceptor output"), ("VSF", "buffer output"), ("VDIFF", "amplifier output")]
    prow = ""
    for net, what in sens:
        prow += f"<tr><th>{net or 'X'}<br><span style='font-weight:400'>{what}</span></th>"
        for k in ks:
            n = net or par[k]["xnode"]
            d = par[k]["nets"].get(n)
            prow += (f"<td>{d['to_ground_fF']:.1f} fF</td><td>{d['wiring_only_other_fF']:.1f} fF</td>" if d else "<td></td><td></td>")
        prow += "</tr>"
    alt = {k: json.load(open(f"parasitics_{k}_magic8.3.464.json")) for k in ks if os.path.exists(f"parasitics_{k}_magic8.3.464.json")}
    alt_note = ""
    if alt:
        k0 = ks[0]
        c = {d["name"]: d["layout_fF"] for d in alt[k0]["designed_capacitors"]}
        now = {d["name"]: d["layout_fF"] for d in par[k0]["designed_capacitors"]}
        alt_note = (f"<b>The two Magic versions disagree by a factor of two on the finger capacitors:</b> Magic 8.3.464 gives C1 = {c['C1']:.0f} fF and "
                    f"C2 = {c['C2']:.0f} fF for the same layout, this one {now['C1']:.0f} fF and {now['C2']:.0f} fF. The absolute values are therefore not settled; "
                    f"the ratio C1 / C2, which sets the gain, is {now['C1'] / now['C2']:.1f} against {c['C1'] / c['C2']:.1f}.")
    html = f"""<section>
  <h2>Layout against schematic</h2>
  <p>Three independent comparisons were run on each wired pixel. The first two are in the table above: netgen finds the same
  transistors with the same connections as the schematic, and every capacitor plate, the photodiode and every pad sits on its
  schematic net. The third is below: Magic extracted the drawn pixel with all its capacitances, and that netlist was simulated
  next to the schematic.</p>
  <div class="cols">
    <div>
      <h3>Capacitors as drawn</h3>
      <div class="scroll"><table>
        <thead><tr><th></th>{"".join(f"<th colspan='3'>Pixel {k}</th>" for k in ks)}</tr>
        <tr><th></th>{"".join("<th>schematic</th><th>layout</th><th>ratio</th>" for k in ks)}</tr></thead>
        <tbody>{crow}<tr><th>Amplifier gain C1 / C2</th>{gain}</tr></tbody>
      </table></div>
      <p class="stamp">Layout values are the estimate of Magic {par[ks[0]].get("magic") or magic_version()}, including the wires on the plates. {alt_note}
      The fingers were sized with 0.34 fF per µm of facing finger. Nothing has been trimmed.</p>
    </div>
    <div>
      <h3>Wiring capacitance on the sensitive nets</h3>
      <div class="scroll"><table>
        <thead><tr><th></th>{"".join(f"<th colspan='2'>Pixel {k}</th>" for k in ks)}</tr>
        <tr><th></th>{"".join("<th>to ground</th><th>to other nets</th>" for k in ks)}</tr></thead>
        <tbody>{prow}</tbody>
      </table></div>
      <p class="stamp">"To other nets" leaves out the net's own capacitors. Wire resistance was not extracted; the longest wire is about
      100 µm of 0.28 µm metal, a few tens of ohms, against node impedances of megohms and more.</p>
    </div>
  </div>
"""
    if post:
        def g(k, tag, test, key):
            return post[k].get(f"post_{k}{tag}_{test}", {}).get(key)
        rows = [("Photoreceptor output at 1 nA", "step_1n", "vlog", 1.0, " V", 4),
                ("Amplifier output after a reset", "step_1n", "vdiff_park", 1.0, " V", 3),
                ("Bandwidth at 1 nA", "ac_1n", "f3db_vlog", 1e-3, " kHz", 3),
                ("Gain, amplifier output over photoreceptor", "ac_1n", "gain_diff_over_log_db", 1.0, " dB", 3),
                ("ON threshold, contrast per event", "ramp", "theta_on", 1.0, "", 3),
                ("OFF threshold, contrast per event", "ramp", "theta_off", 1.0, "", 3),
                ("Events of the wrong polarity in the ramps", "ramp", "wrong", 1.0, "", 3),
                ("Latency ON, +50 % step at 1 nA", "step_1n", "lat_on", 1e6, " µs", 3),
                ("Latency OFF, −33 % step at 1 nA", "step_1n", "lat_off", 1e6, " µs", 3),
                ("Latency ON at 100 pA", "step_100p", "lat_on", 1e6, " µs", 3),
                ("Spurious events after a step", "step_1n", "spurious", 1.0, "", 3),
                ("Frame readout swing on the column", "aps", "col_swing", 1e3, " mV", 3),
                ("Events during frame readout", "aps", "events_in_constant_light", 1.0, "", 3)]
        srow = ""
        for label, test, key, scale, unit, dg in rows:
            vals = [(g(k, "S", test, key), g(k, "L", test, key)) for k in post]
            if all(a is None and b is None for a, b in vals):
                continue
            srow += f"<tr><th>{label}</th>" + "".join(
                f"<td>{fnum(a * scale if a is not None else None, unit, dg)}</td><td>{fnum(b * scale if b is not None else None, unit, dg)}</td>" for a, b in vals) + "</tr>"
        trow = ""
        for k in post:
            t = post[k].get("trim_layout")
            if t:
                r = post[k].get(f"post_{k}L_trramp", {})
                trow += (f"<tr><th>Pixel {k}</th><td>{post[k]['bias']['VON']:.3f} V / {post[k]['bias']['VOFF']:.3f} V</td>"
                         f"<td>{fnum(t['von'], ' V', 4)} / {fnum(t['voff'], ' V', 4)}</td>"
                         f"<td>{fnum(r.get('theta_on'), '', 3)} / {fnum(r.get('theta_off'), '', 3)}</td><td>{fnum(r.get('wrong'), '', 2)}</td></tr>")
        html += f"""
  <h3>Schematic and drawn pixel in simulation</h3>
  <p>Same test bench, same bias pins, typical corner, 27 °C. "Schematic" is the schematic pixel with its emulator sink tied off;
  "layout" is the extracted pixel with the same sink tied off.</p>
  <div class="scroll"><table>
    <thead><tr><th></th>{"".join(f"<th colspan='2'>Pixel {k}</th>" for k in post)}</tr>
    <tr><th></th>{"".join("<th>schematic</th><th>layout</th>" for k in post)}</tr></thead>
    <tbody>{srow}</tbody>
  </table></div>
"""
        a = post.get("A", {})
        ev_s, ev_l = a.get("post_AS_aps", {}).get("events_in_constant_light"), a.get("post_AL_aps", {}).get("events_in_constant_light")
        if ev_l and ev_l > (ev_s or 0):
            sw_s, sw_l = a.get("post_AS_aps", {}).get("col_swing"), a.get("post_AL_aps", {}).get("col_swing")
            html += f"""
  <p><b>What the comparison found.</b> The operating point is identical, so the drawn circuit is the schematic circuit.
  The capacitors as drawn change the bandwidth and the amplifier gain, which moves the thresholds; the last table shows how far the threshold pins
  bring them back. One real problem: in pixel A the frame readout produces {ev_l} false events in constant light, where the schematic has none.
  Removing capacitances from the extracted netlist one group at a time shows the cause: the frame control wires TX_B and RST_B run next to
  the amplifier output and its input. Without those few capacitances the false events are gone, so the wiring of pixel A has to keep these
  wires away from the amplifier nodes. The frame swing is {100 * (1 - sw_l / sw_s):.0f} % smaller than in the schematic, because the
  integration node carries more capacitance.</p>
"""
        elif ev_l == 0 and ev_s == 0:
            sw_s, sw_l = a.get("post_AS_aps", {}).get("col_swing"), a.get("post_AL_aps", {}).get("col_swing")
            html += f"""
  <p><b>What the comparison found, and what the re-routing of pixel A did (5 December).</b> The operating point is identical, so the
  drawn circuit is the schematic circuit. The first wiring of pixel A produced false events during frame readout (4 in this test),
  because the frame control wires TX_B, RST_B and SEL ran next to the amplifier. The router now has a keep-apart rule for these wires,
  pixel A was routed again, and the false events are gone in this extraction. Two reservations: with the capacitor values of the other
  Magic version one false event remains, and the integration node <code>vs</code> still runs next to the amplifier (about 0.9 fF and 0.7 fF
  in that extraction). So the margin is thin and <code>vs</code> has to move away as well. The frame swing is
  {100 * (1 - sw_l / sw_s):.0f} % smaller than in the schematic, because the integration node carries more capacitance.</p>
"""
        if trow:
            html += f"""
  <h3>Threshold pins for a 0.2 threshold on the drawn pixel</h3>
  <div class="scroll"><table>
    <thead><tr><th></th><th>VON / VOFF, schematic setting</th><th>VON / VOFF for the drawn pixel</th><th>ON / OFF threshold with them</th><th>wrong-polarity events</th></tr></thead>
    <tbody>{trow}</tbody>
  </table></div>
"""
    return html + "</section>"


def cap_options():
    """to-scale sketches of the capacitor block of pixel C: as placed, and the two ways to open it up.
    Sizes of the two options are estimates (same capacitor area, re-shaped), not generated layout."""
    S = 9.0
    W, H1, HR, G = 24.9, 14.28, 8.68, 0.6            # as placed: column width, C1 height, small-cap row height, gap
    LIM = 23.76                                      # height the block may have under the tile's top keep-out
    panels = []

    def panel(title, sub, w, items, chans, top, over):
        hh = max(top, LIM) + 6.5
        o = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {(w + 3) * S:.0f} {hh * S:.0f}" width="{(w + 3) * S:.0f}" height="{hh * S:.0f}" role="img" aria-label="{title}">']
        Y = lambda v: (hh - 3.0 - v) * S
        X = lambda v: (1.5 + v) * S
        o.append(f'<rect class="band" x="{X(0):.1f}" y="{Y(0):.1f}" width="{w * S:.1f}" height="{2.2 * S:.1f}"/>')
        o.append(f'<text class="lab" x="{X(w / 2):.1f}" y="{Y(0) + 13:.1f}" text-anchor="middle">transistors</text>')
        for name, x, y, ww, h, cls in items:
            o.append(f'<rect class="{cls}" x="{X(x):.1f}" y="{Y(y + h):.1f}" width="{ww * S:.1f}" height="{h * S:.1f}"/>')
            fs = "capname" if ww * S > 34 and h * S > 16 else "captiny"
            o.append(f'<text class="{fs}" x="{X(x + ww / 2):.1f}" y="{Y(y + h / 2) + 4:.1f}" text-anchor="middle">{name}</text>')
        for x, y, ww, h, text in chans:
            o.append(f'<rect class="chan" x="{X(x):.1f}" y="{Y(y + h):.1f}" width="{ww * S:.1f}" height="{h * S:.1f}"/>')
            o.append(f'<text class="chanlab" transform="translate({X(x + ww / 2) + 3:.1f} {Y(y + h / 2):.1f}) rotate(-90)" text-anchor="middle">{text}</text>')
        o.append(f'<line class="limit" x1="{X(-1):.1f}" x2="{X(w + 1):.1f}" y1="{Y(LIM + 1.5):.1f}" y2="{Y(LIM + 1.5):.1f}"/>')
        o.append(f'<text class="lab" x="{X(-1):.1f}" y="{Y(LIM + 1.5) - 5:.1f}">height limit (tile top)</text>')
        o.append("</svg>")
        return f'<div class="opt"><b>{title}</b><span class="{("fail" if over else "done")}">{sub}</span><div class="frame" style="max-height:none">{"".join(o)}</div></div>'

    # as placed
    y0 = 1.5
    items = [("C1  200 fF", 0, y0, W, H1, "capbox"), ("Caz1", 0, y0 + H1 + G, 9.2, HR, "capbox blocked"), ("Caz2", 9.8, y0 + H1 + G, 9.2, HR, "capbox blocked"),
             ("Cth1", 19.86, y0 + H1 + G, 5.04, 2.52, "capbox blocked"), ("Cth2", 19.86, y0 + H1 + G + 3.13, 5.04, 2.52, "capbox blocked"),
             ("C2", 19.86, y0 + H1 + G + 6.26, 4.3, 2.52, "capbox blocked")]
    panels.append(panel("As placed", "five capacitors unreachable", W, items, [], y0 + H1 + G + HR, True))
    # option 1: small capacitors next to the transistors, C1 behind, column 1 um wider
    w1 = W + 1.0
    ch, st = 1.4, 0.9                                 # side channel (VSF, X) and the channel beside the stack
    rw = w1 - ch - st
    hr = HR * W / rw                                  # same total area in a narrower row
    h1 = H1 * W / w1
    sx = ch + 2 * (rw - 5.04 - 2 * G) / 2 + 2 * G     # x of the stack
    cw = (rw - 5.04 - 2 * G) / 2
    items = [("Caz1", ch, y0, cw, hr, "capbox"), ("Caz2", ch + cw + G, y0, cw, hr, "capbox"),
             ("Cth1", sx, y0, 5.04, hr / 3 - 0.4, "capbox"), ("Cth2", sx, y0 + hr / 3, 5.04, hr / 3 - 0.4, "capbox"), ("C2", sx, y0 + 2 * hr / 3, 5.04, hr / 3 - 0.4, "capbox"),
             ("C1  200 fF", 0, y0 + hr + G, w1, h1, "capbox")]
    chans = [(0, 0, ch, y0 + hr + G, "VSF, X"), (sx + 5.04, 0, st, y0 + hr, "4 nets")]
    panels.append(panel("Option 1: small capacitors first", "recommended; column 1 µm wider", w1, items, chans, y0 + hr + G + h1, False))
    # option 2: keep the order, channel beside C1
    c6 = 2.0
    h2 = H1 * W / (W - c6)
    items = [("C1  200 fF", 0, y0, W - c6, h2, "capbox"), ("Caz1", 0, y0 + h2 + G, 9.2, HR, "capbox"), ("Caz2", 9.8, y0 + h2 + G, 9.2, HR, "capbox"),
             ("Cth1", 19.86, y0 + h2 + G, 5.04, 2.52, "capbox"), ("Cth2", 19.86, y0 + h2 + G + 3.13, 5.04, 2.52, "capbox"), ("C2", 19.86, y0 + h2 + G + 6.26, 4.3, 2.52, "capbox")]
    chans = [(W - c6, 0, c6, y0 + h2 + G, "6 nets side by side")]
    panels.append(panel("Option 2: channel beside C1", f"{h2 + G + HR - LIM:.1f} µm over the limit", W, items, chans, y0 + h2 + G + HR, True))
    return '<div class="opts">' + "".join(panels) + "</div>"


def magic_version():
    import subprocess
    try:
        return subprocess.run(["magic", "--version"], capture_output=True, text=True, timeout=20).stdout.strip() or "?"
    except Exception:
        return "?"


def main():
    info = {k: json.load(open(f"wiring_{k}.json")) for k in KINDS}
    res = {k: results(k) for k in KINDS}
    svg = io.StringIO()
    draw_pixels.main(KINDS, svg)
    good = [k for k in KINDS if res[k]["all"]]
    rows = []

    def row(name, f):
        rows.append(f"<tr><th>{name}</th>" + "".join(f(k) for k in KINDS) + "</tr>")
    row("Column width", lambda k: f"<td>{info[k]['width']:.1f} µm</td>")
    row("Pins to connect", lambda k: f"<td>{len(info[k]['pins'])}</td>")
    row("Nets", lambda k: f"<td>{len(info[k]['nets'])}</td>")
    row("Wire length, Metal2 + Metal3", lambda k: f"<td>{sum(info[k]['wire_um'].values()):.0f} µm</td>")
    row("Vias (via1 / via2 / via3)", lambda k: "<td>" + " / ".join(str(sum(1 for vs in info[k]['via_list'].values() for v in vs if v[0] == n)) for n in (1, 2, 3)) + "</td>")
    row("Taps under the row bus", lambda k: f"<td>{sum(len(t) for t in info[k]['taps'].values())}</td>")
    row("Nets taken out and re-routed", lambda k: f"<td>{info[k].get('stats', {}).get('rip_ups', '–')}</td>")
    row("Magic DRC, with hierarchy", lambda k: cell(res[k]["drc_h"]))
    row("Magic DRC, flattened", lambda k: cell(res[k]["drc_f"]))
    row("Pins found on a net", lambda k: cell(res[k]["probes"]))
    row("Opens", lambda k: cell(res[k]["opens"]))
    row("Shorts", lambda k: cell(res[k]["shorts"]))
    row("Transistors, layout vs schematic", lambda k: cell(res[k]["fingers"]))
    row("netgen comparison", lambda k: cell(res[k]["netgen"]))
    missing = [k for k in "ABC" if k not in good]
    lede = (("All three pixel columns are" if len(good) == 3 else "Pixel columns " + " and ".join(good) + " are" if len(good) > 1 else f"Pixel column {good[0]} is")
            + " wired inside and end" + ("" if len(good) > 1 else "s") + " on vias under the row bus. Each passes Magic DRC, has every pin on the right net and matches its schematic."
            + (f" Pixel {missing[0]} cannot be wired as it is placed: its largest capacitor closes off the way to the five behind it." if missing else "")
            + " The row bus, the periphery blocks and the links to the pins are not wired yet.")
    blocked_card = blocked_section = ""
    post_card = ""
    if os.path.exists("../ver/results/post_A.json"):
        post_card = ('<div><span class="tag open">Checked, two open points</span><b>Drawn pixel in simulation</b><span>Extracted with all capacitances and simulated next to the schematic: '
                     'same operating point. Pixel A was re-routed and its false events during frame readout are gone, with thin margin. Two Magic versions disagree by a factor of two on the capacitors.</span></div>')
    if "C" in missing:
        blocked_card = ('<div><span class="tag fail">Blocked</span><b>Pixel C</b><span>C1 spans the whole column width on Metal1 to Metal4. '
                        'The five capacitors behind it cannot be reached from the transistors. Needs a new capacitor arrangement.</span></div>')
        blocked_section = f"""<section>
  <h2>Pixel C: why it is not wired, and the two ways out</h2>
  <p>A finger capacitor uses Metal1 to Metal4, so no wire can cross it, and Metal5 belongs to the Tiny Tapeout power grid.
  C1 fills the column from edge to edge, and the five capacitors behind it (red) cannot be reached from the transistors.
  Six nets are cut off: VDIFF, gon, goff, tbon, tboff and X, the floating input of the amplifier.</p>
  {cap_options()}
  <p class="stamp">To scale. Blue strips are wiring channels. The two options keep every capacitor's area and re-shape it; their sizes are
  estimates until the generator has drawn them. The dashed line is the height the block may reach in the top row.</p>
  <div class="scroll"><table class="trade">
    <thead><tr><th></th><th>Option 1: small capacitors first</th><th>Option 2: channel beside C1</th></tr></thead>
    <tbody>
      <tr><th>What moves</th><td>Caz1, Caz2, Cth1, Cth2 and C2 sit directly above the transistors; C1 goes behind them.</td><td>Nothing changes place. C1 gets 2 µm narrower to leave a channel at its side.</td></tr>
      <tr><th>Wires through a channel</th><td>Two: VSF and X, the two plates of C1, for about 10 µm. Capacitance between them simply adds to C1.</td><td>Six event-path nets side by side for about 16 µm, roughly 0.5 to 1 fF between neighbours.</td></tr>
      <tr><th>Effect on the pixel</th><td>C2, the 4 fF capacitor that sets the gain of 50, sits right at the amplifier with the shortest wires.</td><td>0.5 to 1 fF of stray between X and VDIFF is 12 to 25 % of C2: the gain falls from 50 to between 40 and 45, and the auto-zero nodes pick up each other's steps.</td></tr>
      <tr><th>Space</th><td>About 0.9 µm taller. To stay under the limit, the C column becomes 1 µm wider (25.9 µm).</td><td>About 1.2 µm taller, which is 1.0 µm over the limit. Needs the C column about 1.5 µm wider.</td></tr>
      <tr><th>What it costs elsewhere</th><td>Three C columns per row: the trunk and the periphery to the right move 3 µm. Free area there is 78 µm wide. Pixels A and B keep their wiring.</td><td>The same parts move, by 4.5 µm.</td></tr>
      <tr><th>Work</th><td>New arrangement rule for C in the generator, riser on four more capacitors, then route and check C.</td><td>Smaller generator change, harder routing, and a pixel that is worse on paper before it is built.</td></tr>
    </tbody>
  </table></div>
  <p><b>Recommendation: option 1.</b> The high-sensitivity pixel exists for its small C2, so the wires on C2 and on the amplifier input should be the
  shortest in the pixel, and option 1 is the arrangement that gives that. Its price is one micron of column width.</p>
</section>"""
    tracks = "".join(f"<tr><td>{n}</td><td>+{y:.2f}</td><td>{'analog' if n in rp.ANALOG else 'control'}</td></tr>" for n, y in rp.TRACK.items())
    html = f"""<title>Pixel wiring</title>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600&family=Space+Grotesk:wght@500;600&display=swap">
<style>{CSS}</style>
<main>
<header style="display:grid;gap:10px">
  <p class="stamp">DAVIS tile, GF180MCU, Tiny Tapeout analog 1x2 · wiring, state of 5 December 2026</p>
  <h1>Pixel wiring</h1>
  <p class="lede">{lede}</p>
</header>

<section class="status">
  <div><span class="tag done">Done and checked</span><b>Inside pixels {" and ".join(good)}</b><span>{", ".join(f"{k} ({NAMES[k]})" for k in good)}: transistors, capacitors, photodiode, guard rings, power.</span></div>
  <div><span class="tag done">Done and checked</span><b>Pixel to bus, {" and ".join(good)}</b><span>Every net that leaves the pixel ends on a via3 exactly under its Metal4 track; ON and OFF end on Metal3 spines across the 18 event tracks.</span></div>
  {blocked_card}
  {post_card}
  <div><span class="tag open">Not done</span><b>Row buses, periphery, pins</b><span>The bus generator is written (<code>route_tile.py</code>) but waits for pixel C. Multiplexer, bias generator, buffer, emulator mirror, output selector and the links to the pins are not wired.</span></div>
</section>

{blocked_section}

<section>
  <h2>Results per pixel</h2>
  <div class="scroll"><table>
    <thead><tr><th></th>{"".join(f"<th>Pixel {k}<br><span style='font-weight:400;color:var(--muted)'>{NAMES[k]}</span></th>" for k in KINDS)}</tr></thead>
    <tbody>{"".join(rows)}</tbody>
  </table></div>
  <p class="stamp">Checks: Magic {magic_version()} with the gf180mcuD rule set <code>drc(full)</code>; connections from Magic's extraction of the flattened pixel
  with a probe on every pin; transistors compared by netgen. Capacitors and the photodiode are not devices for Magic, so their
  connections are covered by the probes.</p>
</section>

{post_section(good)}

<section>
  <h2>The routed columns, to scale</h2>
  <p>Rest the pointer on a wire to see its net. The dashed frame is the column outline; nothing of a pixel's wiring leaves it.
  The pale bands and lines are the row bus on Metal4, which the tile draws across all columns.</p>
  <div class="legend">
    <span><i style="background:var(--m1);opacity:.55"></i>Metal1: transistor pads, guard rings, photodiode</span>
    <span><i style="background:var(--m2)"></i>Metal2, mostly sideways</span>
    <span><i style="background:var(--m3);opacity:.7"></i>Metal3, mostly up and down</span>
    <span><i style="background:var(--m4)"></i>Metal4: power rails, tap pads</span>
    <span><i style="background:var(--cap);opacity:.6"></i>capacitor plates (Metal1 to Metal4)</span>
    <span><i style="background:var(--via);width:10px"></i>vias</span>
  </div>
  <div class="frame">{svg.getvalue()}</div>
</section>

<section class="cols">
  <div>
    <h2>How the bus reaches a pixel</h2>
    <p>The row bus runs on Metal4 over the 28 µm transistor band. Offsets are from the centre of the photodiode window.</p>
    <div class="scroll"><table>
      <thead><tr><th>Track</th><th>Offset, µm</th><th>Kind</th></tr></thead>
      <tbody><tr><td>VSS rail</td><td>+{rp.RAIL['VSS'][0]:.1f} to +{rp.RAIL['VSS'][1]:.1f}</td><td>power</td></tr>
      <tr><td>VDD rail</td><td>+{rp.RAIL['VDD'][0]:.1f} to +{rp.RAIL['VDD'][1]:.1f}</td><td>power</td></tr>{tracks}
      <tr><td>18 event tracks</td><td>+{rp.EVENT_Y[0]:.2f} to +{rp.EVENT_Y[-1]:.2f}</td><td>ON / OFF per pixel</td></tr></tbody>
    </table></div>
    <p>Tracks are {rp.BUS_W:.2f} µm wide on a 0.70 µm pitch. A pixel in cell column c uses event tracks 2·(3c + k) and 2·(3c + k) + 1,
    with k = 0, 1, 2 for A, B, C; the tile sets one via3 on each spine.</p>
  </div>
  <div>
    <h2>What changed in the layout</h2>
    <ul>
      <li>The tall amplifier capacitors of A and B got a riser: the last finger of the far plate runs down to the transistor side, so both plates are reached from below.</li>
      <li>The wiring is a separate cell per pixel kind (<code>W_PIX_*</code>), placed on top of each pixel. The placement cells stay as committed.</li>
      <li>Power pins go to the nearest guard ring or straight to the rail; each ring has its own vias to the rail.</li>
      <li>Keep-apart rule in the router: the frame control wires avoid the event-path nodes. Pixel A was routed again with it.</li>
      <li>No transistor was moved. Via pads may overhang the end of a contact strip by up to 0.12 µm; on the 1 µm transistors this lets a strap between the two outer strips pass the pad of the middle one.</li>
    </ul>
    <h2>Next</h2>
    <ol>
      <li>Your decision on the capacitor block of pixel C; then regenerate, wire and check C.</li>
      <li>Pixel A: get the integration node <code>vs</code> away from the amplifier (longer router search, or move the integration capacitor).</li>
      <li>A third estimate of the finger capacitance, to settle the factor of two between the Magic versions.</li>
      <li>Row buses and trunk on the tile, tile checks.</li>
      <li>Periphery blocks with the same router (block pins instead of bus taps); event lanes, monitor lines, pins.</li>
      <li>Extraction of each pixel with parasitics, simulation, capacitor trim.</li>
    </ol>
  </div>
</section>
<section>
  <h2>Where things are and how to open them</h2>
  <p>All paths are inside <code>GlobalFoundries/</code> of the repository. Commands run in <code>mag/</code> inside the IIC-OSIC-TOOLS container, after <code>sak-pdk gf180mcuD</code>. Until <code>Makefile.wiring</code> is copied over <code>Makefile</code>, add <code>-f Makefile.wiring</code> to the new targets.</p>
  <div class="scroll"><table class="files">
    <thead><tr><th>To see</th><th>File</th><th>Open with</th></tr></thead>
    <tbody>
      <tr><th>One wired pixel, every net labelled</th><td><code>mag/L_PIX_A_davis.mag</code>, <code>mag/L_PIX_B_dvs.mag</code></td><td><code>make view-A</code>, <code>make view-B</code></td></tr>
      <tr><th>The whole tile with the 18 wired columns</th><td><code>mag/tt_um_singulardroid_davis.mag</code></td><td><code>make magic</code></td></tr>
      <tr><th>Only the wires of a pixel</th><td><code>mag/W_PIX_A_davis.mag</code>, <code>mag/W_PIX_B_dvs.mag</code></td><td>Magic; placed on top of <code>PIX_A_davis</code> / <code>PIX_B_dvs</code></td></tr>
      <tr><th>The schematics</th><td><code>xschem/*.sch</code>; netlist <code>ver/lib/cells_xschem.spice</code></td><td>xschem</td></tr>
      <tr><th>Check results per pixel</th><td><code>mag/check_pixel_A.txt</code>, <code>mag/check_pixel_B.txt</code></td><td>text; <code>make check-pixels</code> repeats them</td></tr>
      <tr><th>The drawn pixel as a netlist</th><td><code>ver/lib/layout_A.spice</code>, <code>ver/lib/layout_B.spice</code></td><td>text; written by <code>make extract-pixels</code></td></tr>
      <tr><th>Capacitance of every net</th><td><code>mag/parasitics_A.json</code>, <code>mag/parasitics_B.json</code></td><td>text</td></tr>
      <tr><th>Schematic against layout, simulated</th><td><code>ver/results/post_A.json</code>, <code>ver/results/post_B.json</code></td><td>text; <code>ver/run_post.py</code> repeats them</td></tr>
      <tr><th>Tile checks, 15 of 15</th><td><code>mag/check_report.txt</code></td><td>text; <code>make check</code></td></tr>
    </tbody>
  </table></div>
  <p class="stamp">Rebuild everything from the placement: <code>make gen</code>, <code>make route</code>, <code>make check-pixels</code>, <code>make extract-pixels</code>, <code>make check</code>.</p>
</section>
</main>
"""
    os.makedirs("../docs", exist_ok=True)
    open("../docs/pixel_wiring.html", "w").write(html)
    print(f"wrote ../docs/pixel_wiring.html, {len(html) // 1024} kB; passing: {good}")


if __name__ == "__main__":
    main()
