#!/usr/bin/env python3
"""Row buses and trunk of the DAVIS tile: the wiring from the bus to the pixels.

    python3 route_tile.py        # reads placement.json + wiring_A/B/C.json, writes W_bus.mag and bus.json

What is drawn (tile coordinates, one cell W_bus placed at the tile origin by gen_tile.py):
- per pixel row, on Metal4 over the transistor band: VSS and VDD rails, 6 analog and 8 control tracks, 18 event tracks.
  Every pixel already ends on a via3 under its track (route_pixel.py), so the track itself makes the connection.
- per pixel, two via3 from its ON and OFF spines (Metal3) onto the pair of event tracks that belongs to its position
  in the row (position = 3 * cell column + A/B/C; tracks 2 * position and 2 * position + 1).
- trunk on Metal3 beside the pixels: one vertical line per analog and control net, the 5 monitor-select lines, and a
  VSS and a VDD rail; a via3 where a row track meets its trunk line.
- the row rails reach the Tiny Tapeout power stripes at the left edge: VSS directly on Metal4, VDD through a short
  Metal3 link under the VGND stripe.
Not drawn here (they need the periphery blocks to be wired first): event lanes into the output selector, monitor
lines to the multiplexer, the trunk's connections to the pins and to the bias blocks.
"""
import json
import os
import zlib

import gen_tile as g
import route_pixel as rp

U = 200
POS = {"A": 0, "B": 1, "C": 2}
PITCH_T = 0.7
TRUNK_AN0 = 224.35                       # centre of the first analog trunk line (set from placement.json in main)
TRUNK_CT0 = 231.15                       # centre of the first control trunk line
TRUNK_RAIL = {"VSS": (228.7, 230.3), "VDD": (240.4, 242.0)}
MONSEL = ["MS0", "MS1", "MS2", "MS3", "MS4"]      # monitor select (ui6, ui7, uio0..2): trunk only, no row tracks
TRUNK_BOTTOM = 34.0                      # above the bias generator and its tap / rail strip (top 28.56 + 4)
EVENT_END = 243.2                        # event tracks stop here until the lanes into the selector are drawn
HB = rp.BUS_W / 2
VP = rp.VP
V3 = rp.VIA_DRAWN[3] / 2
STRIPE = {"VDPWR": (1.0, 3.0), "VGND": (4.0, 6.0)}   # Tiny Tapeout Metal4 power stripes of the template (x range)


def um(v):
    return int(round(v * U))


def main():
    P = json.load(open("placement.json"))
    global TRUNK_AN0, TRUNK_CT0, TRUNK_RAIL, EVENT_END
    if "trunk_x0" in P:                   # follows the pixel lattice (gen_tile.py)
        TRUNK_AN0 = P["trunk_x0"]
        TRUNK_CT0 = round(TRUNK_AN0 + 6.8, 3)
        TRUNK_RAIL = {"VSS": (round(TRUNK_AN0 + 4.35, 3), round(TRUNK_AN0 + 5.95, 3)),
                      "VDD": (round(TRUNK_AN0 + 16.05, 3), round(TRUNK_AN0 + 17.65, 3))}
        EVENT_END = round(TRUNK_AN0 + 18.85, 3)
    W = {k: json.load(open(f"wiring_{k}.json")) for k in "ABC" if os.path.exists(f"wiring_{k}.json")}
    WC = P["window_centres"]
    x_left = min(p["x"] for p in P["pixels"])
    trunk = {n: TRUNK_AN0 + PITCH_T * i for i, n in enumerate(rp.ANALOG)}
    trunk.update({n: TRUNK_CT0 + PITCH_T * i for i, n in enumerate(rp.CONTROL + MONSEL)})
    L = {"metal3": [], "metal4": [], "via3": []}
    labels = []
    nets = {}                             # net -> list of [layer, x1, y1, x2, y2] (um), for later steps and drawings

    def add(layer, net, r):
        L[layer].append(tuple(um(v) for v in r))
        nets.setdefault(net, []).append([layer] + [round(v, 3) for v in r])

    def via3(net, x, y):
        add("via3", net, (x - V3, y - V3, x + V3, y + V3))
        add("metal3", net, (x - VP, y - VP, x + VP, y + VP))
        add("metal4", net, (x - VP, y - VP, x + VP, y + VP))

    top = WC[-1]
    # trunk lines (Metal3)
    for n, x in trunk.items():
        ytop = top + rp.EVENT_Y[-1] + 2.0      # all lines end in the free space above the top row's bus (pins come from above)
        add("metal3", n, (x - HB, TRUNK_BOTTOM, x + HB, ytop))
        labels += g.label("metal3", um(x - HB), um(TRUNK_BOTTOM), um(x + HB), um(TRUNK_BOTTOM + 1.0), n, 40)
    for n, (a, b) in TRUNK_RAIL.items():
        add("metal3", n, (a, TRUNK_BOTTOM, b, top + rp.RAIL[n][1]))
        labels += g.label("metal3", um(a), um(TRUNK_BOTTOM), um(b), um(TRUNK_BOTTOM + 1.0), n, 40)
    events = {}
    for r, wc in enumerate(WC):
        # rails: from the power stripes to the trunk rail
        for n, (a, b) in rp.RAIL.items():
            ta, tb = TRUNK_RAIL[n]
            xl = STRIPE["VGND"][0] if n == "VSS" else STRIPE["VGND"][1] + 0.6
            add("metal4", n, (xl, wc + a, tb, wc + b))
            for dx in (-0.6, 0.0, 0.6):                # via3 cuts 0.28, 0.32 apart (rule 0.24)
                for dy in (-0.6, 0.0, 0.6):
                    x, y = (ta + tb) / 2 + dx, wc + (a + b) / 2 + dy
                    add("via3", n, (x - V3, y - V3, x + V3, y + V3))
            if n == "VDD":                # link to VDPWR on Metal3, under the VGND stripe
                ym = wc + (a + b) / 2
                x1, x2 = STRIPE["VDPWR"][0] + 0.2, STRIPE["VGND"][1] + 1.6
                add("metal3", n, (x1, ym - 0.6, x2, ym + 0.6))
                for xv in (STRIPE["VDPWR"][0] + 0.6, STRIPE["VDPWR"][0] + 1.4, x2 - 0.45):   # last one under the rail
                    for dy in (-0.3, 0.3):
                        add("via3", n, (xv - V3, ym + dy - V3, xv + V3, ym + dy + V3))
                add("metal4", n, (STRIPE["VDPWR"][0], ym - 0.6, STRIPE["VDPWR"][1], ym + 0.6))
        # analog and control tracks
        for n, y in rp.TRACK.items():
            add("metal4", n, (x_left, wc + y - HB, trunk[n] + HB, wc + y + HB))
            via3(n, trunk[n], wc + y)
        # event tracks and the two vias of every pixel
        for p in P["pixels"]:
            if p["row"] != r or p["kind"] not in W:     # pixel kind not wired yet: no event vias
                continue
            pos = 3 * p["col"] + POS[p["kind"]]
            for i, ev in enumerate(rp.EVENTS):
                sp = W[p["kind"]]["spines"][ev][0]
                sx = p["x"] + (sp[0] + sp[2]) / 2
                y = wc + rp.EVENT_Y[2 * pos + i]
                net = f"{ev}_{p['inst']}"
                via3(net, sx, y)
                add("metal4", net, (sx - VP, y - HB, EVENT_END, y + HB))
                events[net] = dict(row=r, track=2 * pos + i, y=round(y, 3), x_end=EVENT_END)
    body = []
    for lay, rects in L.items():
        body.append(f"<< {lay} >>")
        body += ["rect %d %d %d %d" % t for t in sorted(set(rects))]
    body += ["<< labels >>"] + labels + ["<< end >>"]
    stamp = 1700000000 + zlib.crc32("\n".join(body).encode()) % 90000000
    open("W_bus.mag", "w").write("\n".join(["magic", f"tech {g.PDK}", "magscale 1 10", f"timestamp {stamp}"] + body) + "\n")
    json.dump(dict(trunk={n: round(x, 3) for n, x in trunk.items()}, trunk_rails=TRUNK_RAIL, events=events, shapes=nets),
              open("bus.json", "w"), indent=1)
    print(f"wrote W_bus.mag: {len(L['metal4'])} Metal4 and {len(L['metal3'])} Metal3 shapes, {len(L['via3'])} via3; "
          f"{len(events)} event lines, {len(trunk)} trunk lines + 2 rails")


if __name__ == "__main__":
    main()
