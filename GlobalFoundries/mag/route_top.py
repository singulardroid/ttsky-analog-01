#!/usr/bin/env python3
"""Tile-level wiring of the DAVIS tile: everything between the pixel buses, the trunk, the periphery blocks and the
Tiny Tapeout pins, on Metal3 (vertical preferred) and Metal4 (horizontal preferred).

    python3 route_top.py            # needs W_bus.mag / bus.json (route_tile.py), W_B_*.mag / wiring_<block>.json
                                    # (route_block.py) and the generated tile; writes W_top.mag and top.json

How
- Every Metal3 / Metal4 / via3 shape of the generated tile is rasterised at 0.05 um. Shapes whose net is known (row
  buses, trunk, event tracks, block tap pads and rails, pins, power stripes) carry their top-level net; all other
  shapes are obstacles for every net.
- Each top-level net is a set of terminal groups (connected shapes that must be joined). The router grows a tree
  from the first group with A* on a grid of 0.6 um (plus the centre lines of every terminal), Metal3 vertical and
  Metal4 horizontal preferred, via3 between them. A node is legal for a net when nothing but that net lies within
  pad half width + spacing (0.19 + 0.28 um) of it.
- Wires are 0.3 um wide, via3 pads 0.38 um. Nets are routed one after the other in a fixed order (power, analog,
  control, events, outputs, monitor); a net that cannot be finished is reported, not forced.
"""
import heapq
import json
import math
import os
import sys
import time
import zlib
from collections import defaultdict

import numpy as np
from scipy import ndimage

import gen_tile as g
import route_pixel as rp

U = 200
RES = 0.05                     # raster step (um)
GRID = 0.6                     # node pitch (um)
WHW = 0.19                     # wire half width = via pad half width: no steps where wires meet pads
THW = 0.15                     # a terminal node needs this much of the terminal shape around it (0.3 um pins)
PADH = 0.19                    # via3 pad half width
CUTH = rp.VIA_DRAWN[3] / 2     # via3 cut half width
SPC = 0.28                     # Metal3 / Metal4 spacing
CL = PADH + SPC                # half window that must be free of other nets around a node
BIG = 1 << 30                  # id of shapes that belong to no known net
COST_VIA, COST_WRONG = 3.0, 4.0
LAY = {0: "metal3", 1: "metal4"}
TOP = g.TOP


# ------------------------------------------------------------------------------------------------ geometry
_flat = {}


def flat(cell):
    """metal3 / metal4 / via3 rects (um) of a cell with everything below it"""
    if cell in _flat:
        return _flat[cell]
    _, _, L, uses, _, _ = g.read_mag(cell + ".mag")
    out = {k: [tuple(v / U for v in r) for r in L.get(k, [])] for k in ("metal3", "metal4", "via3")}
    for c, inst, t, box in uses:
        if c.startswith("D_n_") or c.startswith("D_p_") or c == "D_pd_8x8":
            continue                                   # transistors / diode: Metal1-2 only
        sub = flat(c)
        for k in out:
            out[k] += [tuple(v / U for v in rp.tr_rect(t, tuple(int(round(q * U)) for q in r))) for r in sub[k]]
    _flat[cell] = out
    return out


def topnet_maps():
    subs = g.read_netlist(g.NETLIST)
    ports = g.read_ports(g.NETLIST)
    inst = {}
    for s in subs[TOP]:
        t = s.split()
        i = next((j for j, x in enumerate(t) if "=" in x), len(t))
        model = t[i - 1]
        inst[t[0].lower()] = dict(zip(ports.get(model, []), t[1:i - 1]))
    return inst, ports[TOP]


def main():
    t0 = time.time()
    P = json.load(open("placement.json"))
    TW, TH = P["tile"]
    inst, top_ports = topnet_maps()
    pixport = defaultdict(set)
    for p in P["pixels"]:
        # the pixel and the emulator sink that lives in its column (x<k><n> and xe<k><n>): EMU_EN, STEP, EMU_SRC
        for nm in (p["inst"].lower(), "xe" + p["inst"].lower()[1:]):
            for k, v in inst.get(nm, {}).items():
                pixport[k].add(v)
    pix2top = {k: next(iter(v)) for k, v in pixport.items() if len(v) == 1}
    pix2top.update({"VDD": "VDPWR", "VSS": "VGND"})
    nid, nname = {}, {}

    def idof(net):
        if net not in nid:
            nid[net] = len(nid) + 1
            nname[nid[net]] = net
        return nid[net]

    NX, NY = int(math.ceil(TW / RES)) + 1, int(math.ceil(TH / RES)) + 1
    R = [np.zeros((NY, NX), np.int32) for _ in LAY]

    def cells(r):
        return (max(0, int(math.floor(r[0] / RES))), max(0, int(math.floor(r[1] / RES))),
                min(NX, int(math.ceil(r[2] / RES))), min(NY, int(math.ceil(r[3] / RES))))

    def paint(lay, r, v):
        x1, y1, x2, y2 = cells(r)
        R[lay][y1:y2, x1:x2] = v

    # 1. everything in the tile is an obstacle
    _, _, TL, tuses, tlabels, _ = g.read_mag(TOP + ".mag")
    for c, i_, t, box in tuses:
        if c == "W_top":
            continue
        sub = flat(c)
        for lay, k in ((0, "metal3"), (1, "metal4")):
            for r in sub[k]:
                rr = tuple(v / U for v in rp.tr_rect(t, tuple(int(round(q * U)) for q in r)))
                paint(lay, rr, BIG)
    for lay, k in ((0, "metal3"), (1, "metal4")):
        for r in TL.get(k, []):
            paint(lay, tuple(v / U for v in r), BIG)
    V = np.zeros((NY, NX), np.uint8)              # via3 cuts of everything (spacing is net-blind)
    for c, i_, t, box in tuses:
        if c == "W_top":
            continue
        for r in flat(c)["via3"]:
            x1, y1, x2, y2 = cells(tuple(v / U for v in rp.tr_rect(t, tuple(int(round(q * U)) for q in r))))
            V[y1:y2, x1:x2] = 1
    for r in TL.get("via3", []):
        x1, y1, x2, y2 = cells(tuple(v / U for v in r))
        V[y1:y2, x1:x2] = 1

    # 2. shapes with a known net: terminals
    term = defaultdict(list)                       # top net -> [(layer, rect)]
    tag = {}                                       # (net, layer, rect) -> group tag: shapes already connected elsewhere
    ownsh = defaultdict(list)                      # top net -> every known shape of it (for the exact spacing test)
    B = json.load(open("bus.json"))
    for net, shapes in B["shapes"].items():
        if net.startswith(("ON_", "OFF_")):
            ev, ins = net.split("_", 1)
            tn = inst.get(ins.lower(), {}).get(ev)
        elif net.startswith("MS"):
            tn = ["ui_in[6]", "ui_in[7]", "uio_in[0]", "uio_in[1]", "uio_in[2]"][int(net[2:])]
        else:
            tn = pix2top.get(net)
        if tn is None:
            continue
        for s in shapes:
            lay = {"metal3": 0, "metal4": 1}.get(s[0])
            if lay is None:
                continue
            paint(lay, tuple(s[1:]), idof(tn))
            ownsh[tn].append((lay, tuple(s[1:])))
            # terminals: the trunk line (Metal3) of a bus net, the whole Metal4 track of an event net; the row tracks
            # of the bus nets stay their own metal but are not joined (their ends crowd at the trunk)
            if net not in ("VSS", "VDD") and (lay == 0 or net.startswith(("ON_", "OFF_"))):
                term[tn].append((lay, tuple(s[1:])))
    # the power network that already exists (row rails, trunk rails, stripes) is one terminal per power net
    for net in ("VSS", "VDD"):
        tn = pix2top[net]
        for s in B["shapes"].get(net, []):
            lay = {"metal3": 0, "metal4": 1}.get(s[0])
            if lay is not None:
                term[tn].append((lay, tuple(s[1:])))
    pins = {}
    for s in tlabels:
        p = s.split()
        if p[0] in ("flabel", "rlabel") and p[1] == "metal4":
            k = 3 if p[0] == "rlabel" else 3
            x1, y1, x2, y2 = (int(v) for v in p[3:7]) if p[2] == "s" else (int(v) for v in p[2:6])
            name = p[-1]
            cx, cy = (x1 + x2) / 2 / U, (y1 + y2) / 2 / U
            rect = next((tuple(v / U for v in r) for r in TL.get("metal4", []) if r[0] / U <= cx <= r[2] / U and r[1] / U <= cy <= r[3] / U), None)
            if rect:
                pins[name] = rect
    for name, rect in pins.items():
        if name in ("VDPWR", "VGND") or name in top_ports:
            paint(1, rect, idof(name))
            term[name].append((1, rect))
    # monitor lines: the pixel-internal Metal3 of VLOG / VSF / VDIFF / COL in the monitored pixels are terminals
    monitored = {n for n in inst.get("xmux", {}).values()}
    for p in P["pixels"]:
        pm = inst.get(p["inst"].lower(), {})
        jf = f"wiring_{p['kind']}.json"
        if not os.path.exists(jf):
            continue
        Wp = json.load(open(jf))
        for port in ("VLOG", "VSF", "VDIFF", "COL"):
            tn = pm.get(port)
            if not tn or not tn.lower().startswith(("vlog_", "vsf_", "vdiff_", "col_")):
                continue
            if tn not in monitored:               # only the pixels the multiplexer looks at
                continue
            for sh in Wp["shapes"].get(port, []):
                if sh[0] != 2:
                    continue
                rr = (p["x"] + sh[1], p["y"] + sh[2], p["x"] + sh[3], p["y"] + sh[4])
                paint(0, rr, idof(tn))
                term[tn].append((0, rr))
                ownsh[tn].append((0, rr))
                tag[(tn, 0, rr)] = p["inst"]              # all pieces of the net in this pixel are one terminal
    stubs = defaultdict(list)                      # access stubs of part tap pads (drawn even if the net is not routed)
    # periphery blocks: tap pads and rails of their wiring cells
    for c, i_, t, box in tuses:
        if not c.startswith("W_B_"):
            continue
        kind = c[4:]                               # W_B_<kind>
        W = json.load(open(f"wiring_{kind}.json"))
        iname = i_[1:]                            # w<block instance>[_<part>]
        part = any(kind.startswith(sub + "_") for sub in g.SPLIT)
        pinst = iname.rsplit("_", 1)[0] if part else iname
        pm = inst.get(pinst.lower(), {})
        for net, shapes in W["shapes"].items():
            tn = pm.get(net)
            if tn is None and part:               # a net between the parts of a split block
                tn = f"{pinst}/{net}"
            if tn is None:
                continue
            for s in shapes:
                if s[0] not in (2, 3):
                    continue
                lay = s[0] - 2
                rr = tuple(v / U for v in rp.tr_rect(t, tuple(int(round(q * U)) for q in s[1:])))
                if s[0] == 2:                      # Metal3 inside a block stays an obstacle: enter only at its pads
                    continue
                paint(lay, rr, idof(tn))
                ownsh[tn].append((lay, rr))
                if s[0] == 3:                      # Metal4: tap pads and rails are the terminals
                    term[tn].append((1, rr))
                    # a tap pad below a part (split blocks): a 1.2 um stub down into the channel keeps its way in free
                    if part and s[2] < 0 and s[3] - s[1] < 0.5 and s[4] - s[2] < 0.5:
                        st = (rr[0], rr[1] - 1.2, rr[2], rr[3])
                        paint(1, st, idof(tn))
                        term[tn].append((1, st))
                        stubs[tn].append((1, st))
    # no tile wiring on Metal4 inside the row-bus bands (track ends crowd at the trunk); event tracks stay reachable
    # at their east ends, beyond the trunk
    tx = P.get("trunk_x0", 224.35) + 17.65 + 0.3
    for wc in P["window_centres"]:
        x1_, y1_, x2_, y2_ = cells((0.0, wc + 18.6, tx, wc + 46.6))
        sub_ = R[1][y1_:y2_, x1_:x2_]
        sub_[sub_ == 0] = BIG
    log = []
    say = lambda m: (print(m), log.append(m))
    # 2b. KEEP_FROM=<an earlier top.json>: the wires of that run stay as they are, except for the nets named in ONLY,
    # which are routed again around them. For a change inside one pixel or block (its terminals moved): the rest of
    # the tile-level wiring is not disturbed. A kept wire that now lies on or beside foreign metal is reported.
    # The report only catches wires clearly inside the spacing; Magic DRC on the tile (check_tile.py) is the test.
    # 6 Dec, after pixel C was wired again (its Metal3 moved under 12 event lines that cross the C columns):
    #   KEEP_FROM=<top.json of the tile before> ONLY=vlog_c0,vlog_c1,vdiff_c0,vdiff_c1,off_a0,off_a4,off_a5,off_a6,off_b2,off_b5,off_c6,off_c7,on_b0,on_b2,on_b6,on_c4
    # A run without KEEP_FROM routes everything from nothing and, with the present order (FIRST), loses off_b2, off_b7
    # and xsel/p4_0 on this tile.
    kept_w, kept_v = {}, {}
    if os.environ.get("KEEP_FROM"):
        old = json.load(open(os.environ["KEEP_FROM"]))
        redo = set(os.environ.get("ONLY", "").split(","))
        gapc = int(math.ceil(SPC / RES)) - 3          # clearly inside the spacing (the raster rounds outwards)
        clash = defaultdict(int)
        for tn, sh in old["wires"].items():
            if tn in redo or not sh:
                continue
            me = idof(tn)
            for s_ in sh:
                x1, y1, x2, y2 = cells(tuple(s_[1:]))
                win = R[s_[0]][max(0, y1 - gapc):y2 + gapc, max(0, x1 - gapc):x2 + gapc]
                if np.any((win != 0) & (win != me)):
                    clash[tn] += 1
            kept_w[tn] = [(s_[0], tuple(s_[1:])) for s_ in sh]
            kept_v[tn] = [tuple(v_) for v_ in old["vias"].get(tn, [])]
        for tn, sh in kept_w.items():
            for lay, r in sh:
                paint(lay, r, idof(tn))
            for x, y in kept_v[tn]:
                vx1, vy1, vx2, vy2 = cells((x - CUTH, y - CUTH, x + CUTH, y + CUTH))
                V[vy1:vy2, vx1:vx2] = 1
        say(f"kept {len(kept_w)} nets from {os.environ['KEEP_FROM']}; kept wires beside foreign metal: {dict(clash) or 'none'}")
    say(f"raster {NX} x {NY}, {len(term)} nets with terminals, set-up {time.time() - t0:.0f} s")

    # 3. node grid
    def lines(n, extra):
        base = [round(0.5 + i * GRID, 3) for i in range(int((n - 1.0) / GRID) + 1)]
        return sorted(set(base) | {round(v, 3) for v in extra if 0.4 <= v <= n - 0.4})
    ex, ey = [], []
    for tn, lst in term.items():
        for lay, r in lst:
            ex.append(round(round((r[0] + r[2]) / 2 / 0.005) * 0.005, 3))
            ey.append(round(round((r[1] + r[3]) / 2 / 0.005) * 0.005, 3))
    xs, ys = np.array(lines(TW, ex)), np.array(lines(TH, ey))
    nx, ny = len(xs), len(ys)
    ixs, iys = np.round(xs / RES).astype(int), np.round(ys / RES).astype(int)
    k = int(math.ceil(CL / RES))
    say(f"grid {nx} x {ny} nodes per layer")

    def summaries(lay, region=None):
        """per node: largest id and smallest non-zero id within the clearance window"""
        A = R[lay]
        if region is None:
            ylo, yhi, xlo, xhi = 0, NY, 0, NX
        else:
            xlo, ylo, xhi, yhi = region
        sl = A[max(0, ylo - k):min(NY, yhi + k), max(0, xlo - k):min(NX, xhi + k)]
        mx = ndimage.maximum_filter(sl, size=2 * k + 1, mode="constant", cval=0)
        nz = np.where(sl == 0, BIG + 1, sl)
        mn = ndimage.minimum_filter(nz, size=2 * k + 1, mode="constant", cval=BIG + 1)
        return mx, mn, max(0, ylo - k), max(0, xlo - k)

    SMX = [np.zeros((ny, nx), np.int64) for _ in LAY]
    SMN = [np.zeros((ny, nx), np.int64) for _ in LAY]

    def resample(lay, region=None):
        mx, mn, oy, ox = summaries(lay, region)
        if region is None:
            jj, ii = np.arange(ny), np.arange(nx)
        else:
            xlo, ylo, xhi, yhi = region
            ii = np.nonzero((ixs >= xlo) & (ixs < xhi))[0]
            jj = np.nonzero((iys >= ylo) & (iys < yhi))[0]
        if len(ii) == 0 or len(jj) == 0:
            return
        SMX[lay][np.ix_(jj, ii)] = mx[np.ix_(iys[jj] - oy, ixs[ii] - ox)]
        SMN[lay][np.ix_(jj, ii)] = mn[np.ix_(iys[jj] - oy, ixs[ii] - ox)]
    for lay in LAY:
        resample(lay)
    kv = int(math.ceil((CUTH + 0.24) / RES))
    VS = np.zeros((ny, nx), np.uint8)

    def resample_v(region=None):
        if region is None:
            xlo, ylo, xhi, yhi = 0, 0, NX, NY
        else:
            xlo, ylo, xhi, yhi = region
        y0_, x0_ = max(0, ylo - kv), max(0, xlo - kv)
        sl = V[y0_:min(NY, yhi + kv), x0_:min(NX, xhi + kv)]
        mx = ndimage.maximum_filter(sl, size=2 * kv + 1, mode="constant", cval=0)
        ii = np.nonzero((ixs >= xlo) & (ixs < xhi))[0]
        jj = np.nonzero((iys >= ylo) & (iys < yhi))[0]
        if len(ii) and len(jj):
            VS[np.ix_(jj, ii)] = mx[np.ix_(iys[jj] - y0_, ixs[ii] - x0_)]
    resample_v()
    say(f"node summaries done, {time.time() - t0:.0f} s")

    OR = {}                                       # own rects of the net being routed, per layer (numpy, x1 y1 x2 y2)

    def free(lay, j, i, me):
        m = SMX[lay][j, i]
        if m == 0:
            return True
        if not (m == me and SMN[lay][j, i] == me):
            return False
        # only own metal near: the node's pad must overlap it or keep the full spacing (no notch)
        a = OR.get(lay)
        if a is None or not len(a):
            return True
        x, y = xs[i], ys[j]
        gx = np.maximum(a[:, 0] - (x + PADH), (x - PADH) - a[:, 2])
        gy = np.maximum(a[:, 1] - (y + PADH), (y - PADH) - a[:, 3])
        gap = np.maximum(gx, gy)
        return not np.any((gap > 1e-6) & (gap < SPC - 1e-6))

    # 4. terminal groups of a net: connected terminal shapes merged
    def groups(tn):
        rs = term[tn]
        par = list(range(len(rs)))

        def f(a):
            while par[a] != a:
                par[a] = par[par[a]]
                a = par[a]
            return a
        first = {}
        for a in range(len(rs)):
            t_ = tag.get((tn, rs[a][0], rs[a][1]))
            if t_ is not None:
                if t_ in first:
                    par[f(a)] = f(first[t_])
                else:
                    first[t_] = a
        for a in range(len(rs)):
            for b in range(a + 1, len(rs)):
                la, ra = rs[a]
                lb, rb = rs[b]
                if ra[0] <= rb[2] and rb[0] <= ra[2] and ra[1] <= rb[3] and rb[1] <= ra[3]:
                    par[f(a)] = f(b)
        out = defaultdict(list)
        for a in range(len(rs)):
            out[f(a)].append(rs[a])
        return list(out.values())

    def nodes_of(grp, me):
        out = set()
        for lay, r in grp:
            ii = np.nonzero((xs >= r[0] - 1e-6) & (xs <= r[2] + 1e-6))[0]
            jj = np.nonzero((ys >= r[1] - 1e-6) & (ys <= r[3] + 1e-6))[0]
            for j in jj:
                for i in ii:
                    # inside the net's own shape: no clearance test (a wire or pad no wider than the shape
                    # stays inside it); only a 0.3 um wire centre within the shape counts
                    if xs[i] - THW >= r[0] - 1e-6 and xs[i] + THW <= r[2] + 1e-6 and ys[j] - THW >= r[1] - 1e-6 and ys[j] + THW <= r[3] + 1e-6:
                        out.add((lay, j, i))
        return out

    wires = defaultdict(list)                     # net -> [(layer, rect)]
    vias = defaultdict(list)                      # net -> [(x, y)]
    for tn in kept_w:
        wires[tn] += kept_w[tn]
        vias[tn] += kept_v[tn]

    own = set()

    def astar(src, goal, me, gb):
        """cheapest path from any src node to any goal node; gb = goal bounding box for the heuristic"""
        dist = {}
        prev = {}
        h = lambda j, i: max(0.0, gb[0] - xs[i], xs[i] - gb[2]) + max(0.0, gb[1] - ys[j], ys[j] - gb[3])
        pq = []
        for n in src:
            dist[n] = 0.0
            heapq.heappush(pq, (h(n[1], n[2]), 0.0, n))
        seen = 0
        while pq:
            f_, d, n = heapq.heappop(pq)
            if d > dist.get(n, 1e18):
                continue
            if n in goal:
                path = [n]
                while path[-1] in prev:
                    path.append(prev[path[-1]])
                return path[::-1]
            seen += 1
            if seen > 1500000:
                return None
            lay, j, i = n
            nb = []
            if i > 0: nb.append(((lay, j, i - 1), (xs[i] - xs[i - 1]) * (1.0 if lay == 1 else COST_WRONG)))
            if i < nx - 1: nb.append(((lay, j, i + 1), (xs[i + 1] - xs[i]) * (1.0 if lay == 1 else COST_WRONG)))
            if j > 0: nb.append(((lay, j - 1, i), (ys[j] - ys[j - 1]) * (1.0 if lay == 0 else COST_WRONG)))
            if j < ny - 1: nb.append(((lay, j + 1, i), (ys[j + 1] - ys[j]) * (1.0 if lay == 0 else COST_WRONG)))
            if not VS[j, i]:
                nb.append(((1 - lay, j, i), COST_VIA))
            for m, c in nb:
                if m not in own and not free(m[0], m[1], m[2], me):
                    continue
                if m in own and m[0] != lay:            # a via inside a terminal: the other layer must be free too
                    pass
                nd = d + c
                if nd < dist.get(m, 1e18):
                    dist[m] = nd
                    prev[m] = n
                    heapq.heappush(pq, (nd + h(m[1], m[2]), nd, m))
        return None

    def unhop(path, me):
        """a hop to the other layer and back within 0.6 um puts two via3 too close: stay on the first layer there"""
        out = list(path)
        k_ = 0
        while k_ < len(out) - 1:
            if out[k_][0] != out[k_ + 1][0]:                       # via at out[k_]
                for m_ in range(k_ + 2, len(out) - 1):
                    if out[m_][0] != out[m_ + 1][0]:               # next via
                        a_, b_ = out[k_], out[m_]
                        if abs(xs[a_[2]] - xs[b_[2]]) + abs(ys[a_[1]] - ys[b_[1]]) < 0.6 and out[m_ + 1][0] == a_[0]:
                            mid = [(a_[0], n_[1], n_[2]) for n_ in out[k_ + 1:m_ + 1]]
                            if all(n_ in own or free(n_[0], n_[1], n_[2], me) for n_ in mid):
                                out = out[:k_ + 1] + mid + out[m_ + 1:]
                        break
            k_ += 1
        return out

    def emit(tn, path):
        me = idof(tn)
        path = unhop(path, me)
        segs = []
        for a, b in zip(path, path[1:]):
            if a[0] != b[0]:
                x, y = xs[a[2]], ys[a[1]]
                vias[tn].append((round(x, 3), round(y, 3)))
                vx1, vy1, vx2, vy2 = cells((x - CUTH, y - CUTH, x + CUTH, y + CUTH))
                V[vy1:vy2, vx1:vx2] = 1
                resample_v((vx1 - kv, vy1 - kv, vx2 + kv, vy2 + kv))
                for lay in LAY:
                    segs.append((lay, (x - PADH, y - PADH, x + PADH, y + PADH)))
            else:
                x1, y1, x2, y2 = xs[a[2]], ys[a[1]], xs[b[2]], ys[b[1]]
                segs.append((a[0], (min(x1, x2) - WHW, min(y1, y2) - WHW, max(x1, x2) + WHW, max(y1, y2) + WHW)))
        # ends: a pad so that a wire ending on a terminal overlaps it fully
        for n in (path[0], path[-1]):
            x, y = xs[n[2]], ys[n[1]]
            segs.append((n[0], (x - WHW, y - WHW, x + WHW, y + WHW)))
        reg = {0: None, 1: None}
        for lay, r in segs:
            paint(lay, r, me)
            wires[tn].append((lay, tuple(round(v, 3) for v in r)))
            c = cells(r)
            o = reg[lay]
            reg[lay] = c if o is None else (min(o[0], c[0]), min(o[1], c[1]), max(o[2], c[2]), max(o[3], c[3]))
        for lay, c in reg.items():
            if c is not None:
                resample(lay, (c[0] - k, c[1] - k, c[2] + k, c[3] + k))
        term[tn] += segs

    def route_net(tn):
        me = idof(tn)
        gs = groups(tn)
        if len(gs) < 2:
            return "nothing to join" if gs else "no terminals"
        def refresh():
            for lay in LAY:
                OR[lay] = np.array([r for l_, r in term[tn] + ownsh[tn] if l_ == lay] or np.zeros((0, 4)), float).reshape(-1, 4)
        refresh()
        nodes = [nodes_of(gr, me) for gr in gs]
        own.clear()
        for n_ in nodes:
            own.update(n_)
        if any(not n for n in nodes):
            return f"a terminal has no free node ({sum(1 for n in nodes if not n)} of {len(nodes)})"
        # start from the largest group (for power: the existing network)
        order = sorted(range(len(gs)), key=lambda q: -sum((r[2] - r[0]) * (r[3] - r[1]) for _, r in gs[q]))
        tree = set(nodes[order[0]])
        left = order[1:]
        fails = []
        while left:
            # nearest remaining group
            def gd(q):
                b = (min(r[0] for _, r in gs[q]), min(r[1] for _, r in gs[q]), max(r[2] for _, r in gs[q]), max(r[3] for _, r in gs[q]))
                return b
            q = min(left, key=lambda q: min(abs(xs[n[2]] - (gd(q)[0] + gd(q)[2]) / 2) + abs(ys[n[1]] - (gd(q)[1] + gd(q)[3]) / 2)
                                            for n in list(tree)[:: max(1, len(tree) // 50)]))
            gb = gd(q)
            path = astar(tree, nodes[q], me, gb)
            blocked_v = []
            for _try in range(5):                  # two via3 of one path closer than the cut spacing: block one, retry
                if path is None:
                    break
                pu = unhop(path, me)
                vp = [(n_[1], n_[2]) for n_, m_ in zip(pu, pu[1:]) if n_[0] != m_[0]]
                bad_ = next(((b2) for k_, b1 in enumerate(vp) for b2 in vp[k_ + 1:]
                             if math.hypot(xs[b1[1]] - xs[b2[1]], ys[b1[0]] - ys[b2[0]]) < 2 * CUTH + 0.24 + 1e-6), None)
                if bad_ is None:
                    break
                VS[bad_] = 1
                blocked_v.append(bad_)
                path = astar(tree, nodes[q], me, gb)
            for b_ in blocked_v:                   # back to the real via map
                VS[b_] = 0
            if blocked_v:
                resample_v()
            if path is None and os.environ.get("DEBUG_NET") == tn:
                for n_ in sorted(nodes[q])[:6]:
                    l_, j_, i_ = n_
                    nb_ = [(l_, j_, i_ - 1), (l_, j_, i_ + 1), (l_, j_ - 1, i_), (l_, j_ + 1, i_), (1 - l_, j_, i_)]
                    say(f"    goal {n_} at ({xs[i_]:.3f},{ys[j_]:.3f}) VS={VS[j_, i_]} " + " ".join(
                        f"{m_}:{'own' if m_ in own else int(free(*m_, me))}/mx{SMX[m_[0]][m_[1], m_[2]]}" for m_ in nb_))
            if path is None:
                fails.append((round((gb[0] + gb[2]) / 2, 1), round((gb[1] + gb[3]) / 2, 1)))
                left.remove(q)
                continue
            emit(tn, path)
            refresh()
            tree |= set(path) | nodes[q]
            left.remove(q)
        OR.clear()
        if fails:
            return f"{len(fails)} of {len(gs) - 1} connections blocked, at " + " ".join(f"({x},{y})" for x, y in fails[:6])
        return None

    # 5. order: power, pins of the pixel bus, block links, events, outputs
    nets = [n for n in term if n not in ("VDPWR", "VGND")]
    if os.environ.get("ONLY"):
        nets = [n for n in nets if n in os.environ["ONLY"].split(",")]
    prio = lambda n: (0 if n in ("VGND", "VDPWR") else 0.5 if "/" in n else       # short links inside split blocks first
                      1 if n.startswith("ua[") or n in ("VDB", "IB_SF", "emu_src", "IB_BUF") else
                      2 if n.startswith(("ui_in", "uio_in")) else 3 if n.startswith(("on_", "off_")) else 4, n)
    # nets routed before the rest (they failed when routed in plain order, 6 Dec); FIRST= in the environment overrides
    first = [n for n in os.environ.get("FIRST", "on_a3,off_c2,on_a2,uo_out[5],on_c2,on_a5,on_b0,on_b2,off_c5,on_c5,off_a1,off_a4,off_a8,off_c2,on_a1,xsel/p7_2,uo_out[6],off_a0,off_b8,on_a0,on_a6,on_b1,on_b8,on_c0,on_c4,on_b5,uo_out[7],xsel/p6_2,off_c8,on_c8").split(",") if n in nets]
    todo = ([] if os.environ.get("ONLY") else ["VGND", "VDPWR"]) + first + sorted((n for n in nets if n not in first), key=prio)
    res = {}
    for tn in todo:
        if tn not in term:
            continue
        t1 = time.time()
        why = route_net(tn)
        res[tn] = why or "ok"
        if why not in ("nothing to join", "no terminals"):
            say(f"  {tn:12s} {'ok' if why is None else why}  ({time.time() - t1:.1f} s)")
    if os.environ.get("KEEP_FROM"):                # what the earlier run reported for the nets that were kept
        for n, v in old["result"].items():
            res.setdefault(n, v)
    done = [n for n, v in res.items() if v == "ok"]
    bad = {n: v for n, v in res.items() if v not in ("ok", "nothing to join", "no terminals")}
    say(f"routed {len(done)} nets, failed {len(bad)}: {sorted(bad)}; {time.time() - t0:.0f} s")

    # 6. same-net gaps below the spacing (notches): fill them where no other net is near
    gap = int(math.ceil(SPC / RES))
    nfill, nbad = 0, 0
    for tn, sh in (list(wires.items()) if os.environ.get("RASTER_FILL", "0") == "1" else []):
        me = idof(tn)
        for lay in LAY:
            rs = [r for l_, r in sh if l_ == lay]
            if not rs:
                continue
            x1 = max(0, int(min(r[0] for r in rs) / RES) - 3 * gap); y1 = max(0, int(min(r[1] for r in rs) / RES) - 3 * gap)
            x2 = min(NX, int(max(r[2] for r in rs) / RES) + 3 * gap); y2 = min(NY, int(max(r[3] for r in rs) / RES) + 3 * gap)
            sub = R[lay][y1:y2, x1:x2]
            mine = sub == me
            closed = ndimage.binary_closing(mine, structure=np.ones((gap + 1, gap + 1), bool))
            add = closed & ~mine
            if not add.any():
                continue
            other = (sub != 0) & (sub != me)
            near = ndimage.binary_dilation(other, structure=np.ones((2 * gap + 1, 2 * gap + 1), bool))
            ok = add & ~near
            nbad += int((add & near).any())
            lab, n = ndimage.label(ok)
            for sl in ndimage.find_objects(lab):
                if sl is None:
                    continue
                # a little more on every side (shape edges lie on 0.01 um, the raster on 0.05 um), as far as the
                # spacing to every other net allows
                for e in (2, 1, 0):
                    ya, yb = y1 + sl[0].start - e, y1 + sl[0].stop + e
                    xa, xb = x1 + sl[1].start - e, x1 + sl[1].stop + e
                    win = R[lay][max(0, ya - gap):yb + gap, max(0, xa - gap):xb + gap]
                    if not np.any((win != 0) & (win != me)):
                        break
                r = (xa * RES, ya * RES, xb * RES, yb * RES)
                wires[tn].append((lay, tuple(round(v, 3) for v in r)))
                R[lay][y1 + sl[0].start:y1 + sl[0].stop, x1 + sl[1].start:x1 + sl[1].stop] = me
                nfill += 1
    say(f"notch fills {nfill}; nets with a gap next to another net: {nbad}")

    # 6b. exact same-net gaps (shape edges on 0.01 um, below the raster): bridge FACING pairs closer than the spacing
    nexact = 0
    for tn in list(wires):
        if tn in kept_w:                       # kept as it was, bridges included
            continue
        me = idof(tn)
        for lay in LAY:
            mine = sorted({r for l_, r in wires[tn] if l_ == lay})
            if not mine:
                continue
            x0_ = min(r[0] for r in mine) - 1.0; x1m = max(r[2] for r in mine) + 1.0
            y0_ = min(r[1] for r in mine) - 1.0; y1m = max(r[3] for r in mine) + 1.0
            rs = sorted({r for l_, r in wires[tn] + ownsh[tn] + term[tn] if l_ == lay
                         and r[2] > x0_ and r[0] < x1m and r[3] > y0_ and r[1] < y1m})
            done_ = set()
            for a_ in mine:
                for b_ in rs:
                    if a_ == b_ or (b_, a_) in done_:
                        continue
                    done_.add((a_, b_))
                    gx = max(b_[0] - a_[2], a_[0] - b_[2])
                    gy = max(b_[1] - a_[3], a_[1] - b_[3])
                    if (gx > 1e-6) == (gy > 1e-6):        # touching / overlapping, or only corners face each other
                        continue
                    g_ = gx if gx > 1e-6 else gy
                    if g_ >= SPC - 1e-6:
                        continue
                    if gx > 1e-6:                          # side by side: bridge across x over the common y range
                        lo, hi = max(a_[1], b_[1]), min(a_[3], b_[3])
                        br = (min(a_[2], b_[2]), lo, max(a_[0], b_[0]), hi)
                    else:
                        lo, hi = max(a_[0], b_[0]), min(a_[2], b_[2])
                        br = (lo, min(a_[3], b_[3]), hi, max(a_[1], b_[1]))
                    if hi - lo < 0.28 - 1e-6:              # facing over less than the minimum width: leave it
                        continue
                    x1_, y1_, x2_, y2_ = cells((br[0] - SPC, br[1] - SPC, br[2] + SPC, br[3] + SPC))
                    win = R[lay][y1_:y2_, x1_:x2_]
                    if np.any((win != 0) & (win != me)):
                        continue
                    wires[tn].append((lay, tuple(round(v, 3) for v in br)))
                    paint(lay, br, me)
                    nexact += 1
    say(f"exact same-net bridges {nexact}")

    for tn, st in stubs.items():
        wires[tn] += [(l_, tuple(round(v, 3) for v in r_)) for l_, r_ in st]

    # 7. output
    L = {"metal3": [], "metal4": [], "via3": []}
    for tn, sh in wires.items():
        for lay, r in sh:
            L[LAY[lay]].append(tuple(int(round(v * U)) for v in r))
        for x, y in vias[tn]:
            L["via3"].append(tuple(int(round(v * U)) for v in (x - CUTH, y - CUTH, x + CUTH, y + CUTH)))
    body = []
    for lay, rs in L.items():
        if rs:
            body.append(f"<< {lay} >>")
            body += ["rect %d %d %d %d" % t for t in sorted(set(rs))]
    body.append("<< end >>")
    stamp = 1700000000 + zlib.crc32("\n".join(body).encode()) % 90000000
    open("W_top.mag", "w").write("\n".join(["magic", f"tech {g.PDK}", "magscale 1 10", f"timestamp {stamp}"] + body) + "\n")
    json.dump(dict(result=res, failed=bad, wires={n: [[l] + list(r) for l, r in v] for n, v in wires.items()},
                   vias={n: v for n, v in vias.items()}, log=log), open("top.json", "w"), indent=1)


if __name__ == "__main__":
    main()
