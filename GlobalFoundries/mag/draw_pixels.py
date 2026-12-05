#!/usr/bin/env python3
"""Drawing of the routed pixel columns as one SVG (to scale), for the review page.

    python3 draw_pixels.py A B C > pixels.svg        # any subset, side by side in this order

Reads <cell>.mag (placement, through route_pixel.build) and wiring_<kind>.json (the wiring with the net of every
shape). Colours come from CSS classes of the page that shows it (m1, m2, m3, m4, via, cap, rail, track, ...).
Every shape group carries a <title> with its net, so the net shows when the pointer rests on a wire.
"""
import json
import sys

import route_pixel as rp

S = 13.0          # px per um
GAP = 5.0         # um between the columns in the drawing
LEFT = 11.0       # um for the bus labels on the left


def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;")


def main(kinds, out=sys.stdout):
    cols, x0 = [], LEFT
    ylo, yhi = 1e9, -1e9
    for k in kinds:
        P = rp.build(k)
        info = json.load(open(f"wiring_{k}.json"))
        ys = [v for _, r, _ in P["obst"] for v in (r[1], r[3])]
        ylo, yhi = min(ylo, min(ys)), max(yhi, max(ys))
        cols.append((k, P, info, x0))
        x0 += P["W"] + GAP
    ylo -= 1.0
    yhi += 3.0
    xr = x0 - GAP
    width, height = (xr + 1.0) * S, (yhi - ylo) * S
    o = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {width:.0f} {height:.0f}" width="{width:.0f}" '
         f'height="{height:.0f}" role="img" aria-label="Routed pixel columns {", ".join(kinds)}, to scale">']

    def X(v):
        return f"{v * S:.1f}"

    def Y(v):
        return f"{(yhi - v) * S:.1f}"

    def group(cls, title, rects, x):
        if not rects:
            return
        d = "".join(f"M{X(x + r[0])} {Y(r[3])}h{(r[2] - r[0]) * S:.1f}v{(r[3] - r[1]) * S:.1f}h{-(r[2] - r[0]) * S:.1f}z" for r in rects)
        t = f"<title>{esc(title)}</title>" if title else ""
        o.append(f'<path class="{cls}" d="{d}">{t}</path>' if t else f'<path class="{cls}" d="{d}"/>')
    # the row bus (drawn by the tile): guide lines with names
    for net, (a, b) in rp.RAIL.items():
        o.append(f'<rect class="rail" x="{X(LEFT)}" y="{Y(b)}" width="{X(xr - LEFT)}" height="{X(b - a)}"/>')
        o.append(f'<text class="bus" x="{X(LEFT - 0.6)}" y="{(yhi - (a + b) / 2) * S + 4:.1f}" text-anchor="end">{net} rail</text>')
    for net, y in rp.TRACK.items():
        o.append(f'<line class="track" x1="{X(LEFT)}" x2="{X(xr)}" y1="{Y(y)}" y2="{Y(y)}"/>')
        o.append(f'<text class="bus" x="{X(LEFT - 0.6)}" y="{(yhi - y) * S + 3:.1f}" text-anchor="end">{net}</text>')
    ev = rp.EVENT_Y
    o.append(f'<rect class="evband" x="{X(LEFT)}" y="{Y(ev[-1] + 0.19)}" width="{X(xr - LEFT)}" height="{X(ev[-1] - ev[0] + 0.38)}"/>')
    o.append(f'<text class="bus" x="{X(LEFT - 0.6)}" y="{(yhi - (ev[0] + ev[-1]) / 2) * S + 4:.1f}" text-anchor="end">18 event tracks</text>')
    for k, P, info, x in cols:
        W = P["W"]
        o.append(f'<rect class="outline" x="{X(x)}" y="{Y(yhi - 3.0)}" width="{X(W)}" height="{X(yhi - 3.0 - ylo - 0.5)}"/>')
        o.append(f'<text class="head" x="{X(x + W / 2)}" y="{1.9 * S:.1f}" text-anchor="middle">Pixel {k}</text>')
        m1, caps, seen = {}, {}, set()
        for lay, r, p in P["obst"]:
            if (lay, r) in seen:
                continue
            seen.add((lay, r))
            if lay == 0:
                m1.setdefault(p.net if p is not None else "", []).append(r)
            elif lay == 1 and p is not None and p.access == "touch":
                caps.setdefault(f"{p.name.split('.')[0]} plate, {p.net}", []).append(r)
        for t, rs in sorted(caps.items()):
            group("cap", t, rs, x)
        for net, rs in sorted(m1.items()):
            group("m1", f"Metal1, {net}" if net else None, rs, x)
        for lay, cls, nm in ((1, "m2", "Metal2"), (2, "m3", "Metal3"), (3, "m4", "Metal4")):
            for net, shapes in sorted(info["shapes"].items()):
                group(cls, f"{nm}, {net}", [r for sl, *r in shapes if sl == lay], x)
        for net, vs in sorted(info["via_list"].items()):
            for v in (1, 2, 3):
                d = rp.VIA_DRAWN[v] / 2
                group(f"via v{v}", f"via{v}, {net}", [(vx - d, vy - d, vx + d, vy + d) for vv, vx, vy in vs if vv == v], x)
    o.append("</svg>")
    out.write("\n".join(o) + "\n")


if __name__ == "__main__":
    main(sys.argv[1:] or ["A"])
