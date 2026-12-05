#!/usr/bin/env python3
"""Internal wiring of the periphery blocks, with the pixel router (route_pixel.py) in block mode.

    python3 route_block.py osel8      # reads B_osel8.mag + device cells + the netlist, writes W_B_osel8.mag

Same router, same pins (transistor contact strips and gate pads, guard rings). What differs from a pixel:
- every port of the block (except VDD / VSS) ends on a via3 with a Metal4 pad in a tap row just outside the block,
  on the side its connection comes from (SIDES below); the tile router (route_tile.py) connects those pads;
- the guard rings go to two Metal4 rails (VSS, VDD) in a strip outside the block, drawn across its width; the tile
  router connects their ends to the power network.
Strip on one side, from the block edge outwards: signal tap row at +0.8 um, VSS rail 1.5..2.5, VDD rail 3.0..4.0.
"""
import json
import os
import re
import sys

import gen_tile as G
import route_pixel as rp

ROW = 0.8                              # signal tap row, distance outside the block edge
RAILS = {"VSS": (1.5, 2.5), "VDD": (3.0, 4.0)}
# port -> side ("top" / "bottom"); ports not listed leave on DEFAULT; RAIL_SIDE: where the power rails go
BLOCKS = {
    "biasgen":    dict(cell="B_biasgen", sides={"IBIAS": "bottom"}),
    "obuf":       dict(cell="B_obuf", sides={"VOUT": "bottom"}),
    "emu_mirror": dict(cell="B_emu_mirror", sides={"IPH": "bottom"}),
    "amux32":     dict(cell="B_amux32", sides={}, inner=True),
    "osel8":      dict(cell="B_osel8", sides={f"I{i}_{j}": "bottom" for i in range(7) for j in range(8)}, inner=True),
    "tielo":      dict(cell="B_tielo", sides={}, rails_abs={"VSS": (0.4, 1.2), "VDD": (2.8, 3.6)}),   # inside: no room below
}
for _sub, _parts in G.SPLIT.items():     # parts of split blocks (gen_tile.SPLIT): a subset of the parent's devices
    for _part, _pat, _lim in _parts:
        BLOCKS[f"{_sub}_{_part}"] = dict(cell=f"B_{_sub}_{_part}", sides={}, parent=_sub, select=_pat, both=True)
        # both=True: every port may end on the tap row above or below the part
DEFAULT = "top"
INNER = 2.5
TAP_PITCH = 0.8                        # parts of split blocks: tap pads 1.2 um apart (the tile router reaches them)                            # pitch of the tap rows inside a block (inner=True)


def block_devices(kind):
    """devices {inst: d, g, s, b, kind} and ports of a block, or of a part of a split block (its ports: the nets it
    shares with the rest of the parent or with the parent's ports)"""
    b = BLOCKS.get(kind, {})
    if b.get("parent"):
        alld, pports = _block_devices(b["parent"])
        mine = {k: v for k, v in alld.items() if re.match(b["select"], k)}
        rest = {k: v for k, v in alld.items() if k not in mine}
        used = {v[t] for v in mine.values() for t in ("d", "g", "s", "b")}
        out = {v[t] for v in rest.values() for t in ("d", "g", "s", "b")} | set(pports)
        return mine, [n for n in pports if n in used] + sorted(n for n in used & out if n not in pports)
    return _block_devices(kind)


def _block_devices(sub):
    subs = G.read_netlist(G.NETLIST)
    ports = G.read_ports(G.NETLIST)
    devs = {}

    def walk(name, pre, path, netmap):
        for s in subs[name]:
            t = s.split()
            if t[0][0].upper() != "X":
                continue
            i = next((j for j, x in enumerate(t) if "=" in x), len(t))
            model = t[i - 1]
            nets = [netmap.get(n, path + n) for n in t[1:i - 1]]
            if model in ("nfet_03v3", "pfet_03v3"):
                devs[pre + t[0][1:]] = dict(d=nets[0], g=nets[1], s=nets[2], b=nets[3], kind=model[0])
            else:
                walk(model, pre + t[0] + "_", path + t[0] + ".", dict(zip(ports[model], nets)))
    walk(sub, "", "", {p: p for p in ports[sub]})
    return devs, ports[sub]


def geometry(kind):
    b = BLOCKS[kind]
    w, h = G.size_of(b["cell"])
    _, ports = block_devices(kind)
    side = {p: b["sides"].get(p, DEFAULT) for p in ports if p not in ("VDD", "VSS")}
    rs = b.get("rail_side", DEFAULT)
    edge = lambda s, d: h + d if s == "top" else -d
    track = {p: round(edge(s, ROW), 3) for p, s in side.items()}
    if b.get("both"):
        track = {p: [round(-ROW, 3), round(h + ROW, 3)] for p in side}
    if b.get("inner"):                    # taps on rows inside the block: each port ends near its own devices
        rows = [round(1.0 + i * INNER, 3) for i in range(int((h - 2.0) / INNER) + 1)]
        track = {p: rows for p in side}
    rail = {n: tuple(sorted((round(edge(rs, a), 3), round(edge(rs, c), 3)))) for n, (a, c) in RAILS.items()}
    if "rails_abs" in b:
        rail = dict(b["rails_abs"])
    ys = [v for t in track.values() for v in (t if isinstance(t, list) else [t])] + [v for r in rail.values() for v in r]
    yr = (min([0.0] + ys) - 1.0, max([h] + ys) + 1.0)
    return w, h, track, rail, yr


def build(kind):
    b = BLOCKS[kind]
    cell = b["cell"]
    rep = json.load(open(os.path.join(rp.HERE, "placement.json")))["cells"][cell]
    devs, ports = block_devices(kind)
    chains = rep.get("chains", {})
    _, _, PL, PU, _, _ = G.read_mag(os.path.join(rp.HERE, cell + ".mag"))
    W, H, track, rail, yr = geometry(kind)
    pins, obst = [], []
    for cname, inst, t, box in PU:
        if not (cname.startswith("D_n_") or cname.startswith("D_p_")):
            continue
        sd, gs, rot = rp.device_pins(inst, cname, t)
        sdp = [rp.Pin(f"{inst}.sd{i}", 0, [rp.bbox(s)], "via1") for i, s in enumerate(sd)]
        gp = [rp.Pin(f"{inst}.g{i}", 0, [rp.bbox(g[0])], "via1", alts=[[rp.bbox(x)] for x in g[1:]]) for i, g in enumerate(gs)]
        for p in sdp:
            p.role = "sd"
        for p in gp:
            p.role = "gate"
        for p in sdp + gp:
            p.centre = (t[2] / rp.U, t[5] / rp.U)
        pins += sdp + gp
        for p, raw in list(zip(sdp, sd)) + [(p, [q for c in g for q in c]) for p, g in zip(gp, gs)]:
            for r in raw:
                obst.append((0, r, p))
        if inst in chains:
            ch = chains[inst]
            nets = [ch[0][1]] + [c[2] for c in ch]
            for p, n in zip(sdp, nets):
                p.net = n
            for p, c in zip(gp, ch):
                p.net = devs[c[0]]["g"]
        else:
            dv = devs[inst] if inst in devs else devs[inst.rsplit("_", 1)[0]]   # split device: Mpsf_a -> Mpsf
            for p in gp:
                p.net = dv["g"]
            a, s = dv["d"], dv["s"]
            nf = len(sdp) - 1
            opts = [[a if i % 2 == 0 else s for i in range(nf + 1)], [s if i % 2 == 0 else a for i in range(nf + 1)]]
            pins_choice = opts[0] if opts[0] == opts[1] else None
            if pins_choice:
                for p, n in zip(sdp, pins_choice):
                    p.net = n
            else:
                # drain / source by distance to the rest of the net: decided below
                for p in sdp:
                    p._opts = (sdp, opts)
    for typ, net in (("psubdiffcont", "VSS"), ("nsubdiffcont", "VDD")):
        rs = [tuple(v / rp.U for v in r) for r in PL.get(typ, [])]
        for c in rp.components(rs):
            p = rp.Pin(f"ring_{net}_{len(pins)}", 0, c, "via1")
            p.net = net
            pins.append(p)
            for r in c:
                obst.append((0, r, p))
    rings = [p for p in pins if p.name.startswith("ring_")]
    for r in PL.get("metal1", []):
        rr = tuple(v / rp.U for v in r)
        own = next((p for p in rings if any(q[0] < rr[2] and rr[0] < q[2] and q[1] < rr[3] and rr[1] < q[3] for q in p.rects)), None)
        obst.append((0, rr, own))
    # free choices: each option's nets next to the rest of their nets (and their tap row)
    def centre(rs):
        bb = rp.bbox(rs)
        return ((bb[0] + bb[2]) / 2, (bb[1] + bb[3]) / 2)
    fixed = {}
    for p in pins:
        if p.net:
            fixed.setdefault(p.net, []).append(centre(p.rects))
    for n, y in list(track.items()) + [(n, (a + c) / 2) for n, (a, c) in rail.items()]:
        for yy in (y if isinstance(y, list) else [y]):
            fixed.setdefault(n, []).append((W / 2, yy))
    done = set()
    for p in pins:
        if hasattr(p, "_opts") and id(p._opts[0]) not in done:
            plist, opts = p._opts
            done.add(id(plist))

            def cost(o):
                c = 0.0
                for q, n in zip(plist, o):
                    pts = fixed.get(n, [])
                    if pts:
                        x, y = centre(q.rects)
                        c += min(abs(x - a) + abs(y - bb) for a, bb in pts)
                return c
            best = min(opts, key=cost)
            for q, n in zip(plist, best):
                q.net = n
                fixed.setdefault(n, []).append(centre(q.rects))
    missing = [p.name for p in pins if not p.net]
    assert not missing, missing
    return dict(cell=cell, W=W, pins=pins, obst=obst, ports=ports, rep=rep, devs=devs, viakeep=[], yr=yr,
                **({"tap_pitch": TAP_PITCH} if b.get("parent") else {}))


def setup(kind):
    """point the router's module-level bus geometry at this block's tap rows and rails"""
    W, H, track, rail, yr = geometry(kind)
    rp.TRACK = track
    rp.RAIL = rail
    rp.EVENT_Y = []
    rp.EVENTS = ()
    rp.build = build


if __name__ == "__main__":
    kind = sys.argv[1]
    setup(kind)
    if "--search" in sys.argv:
        best = rp.search(kind, int(sys.argv[sys.argv.index("--search") + 1]))
        if best is None:
            sys.exit("no seed gave a complete wiring")
        P, rt, dead = rp.run(kind, first=best, attempts=1)
    else:
        P, rt, dead = rp.run(kind, first=int(os.environ.get("SEED", 0)), attempts=int(os.environ.get("ATTEMPTS", 20)))
    rp.write_wiring(P, rt, kind, dead)
    sys.exit(1 if dead else 0)
