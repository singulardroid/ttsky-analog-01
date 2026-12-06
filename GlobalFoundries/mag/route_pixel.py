#!/usr/bin/env python3
"""Router for one pixel column of the DAVIS tile (GF180, Magic).

    python3 route_pixel.py A        # reads PIX_A_davis.mag + device cells + the netlist, writes W_PIX_A_davis.mag

What it does
- Pins: every source/drain contact strip and every gate contact of the transistor cells, the guard rings, the two
  plates of every MOM capacitor, the photodiode cathode strip and ring. Each pin gets the net from the schematic
  (flattened pixel + its emulator sink); the free choices (which strip of a single transistor is drain, which bar of a
  capacitor is which plate) are made by distance to the rest of the net.
- Bus taps: every net that leaves the pixel ends on a via3 under its Metal4 row-bus track (track y from the wiring
  plan); the two event lines end on vertical Metal3 spines that cross all 18 event tracks (the via3 onto the right
  track is placed by the tile, because each pixel position owns a different pair of tracks).
- Router: maze router (A*, search core in astar_core.c, compiled on first use; needs a C compiler) on Metal2
  (horizontal preferred) and Metal3 (vertical preferred) with via1 onto the Metal1 pins and via2 between the layers.
  Spacing is checked on a 0.01 um raster against every shape of the other nets. A net is connected pin by pin to its
  growing tree. A net that is blocked is routed on trial through the wiring in its way; exactly those nets are taken
  out and routed again, and the contested spots get more expensive each time. Power pins are separate small jobs
  (pin -> rail or nearest guard ring).
- Output: cell W_<cell> with the wiring only (Metal2/3 wires, vias, pads, the two Metal4 power rails, labels) and
  wiring_<kind>.json (taps, spines, every shape with its net). gen_tile.py places W_<cell> on top of every instance
  of the pixel; check_pixel.py checks pixel + wiring.
"""
import ctypes
import json
import math
import os
import random
import subprocess
import sys
import time
import zlib

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import gen_tile as G  # noqa: E402

U = 200                       # .mag units per um
R = 0.01                      # raster step (um)
STEP = 0.1                    # routing grid (um); pin coordinates are added to it
SP = {0: 0.23, 1: 0.28, 2: 0.28, 3: 0.28}       # spacing M1..M4
HW = 0.14                     # wire half width (metal2/3)
VP = 0.19                     # via pad half size (0.38 square on both metals)
VIA_DRAWN = {1: 0.26, 2: 0.28, 3: 0.28}         # drawn via size (Magic via1 / via2 / via3)
VIA_SP = {1: 0.26, 2: 0.24, 3: 0.24}
COST_VIA = 2.0
COST_WRONG = 3.0              # factor for a step against the preferred direction
COST_BEND = 0.4               # per change of direction on one layer
M1_TYPES = ("metal1", "ndiffc", "pdiffc", "polycontact", "psubdiffcont", "nsubdiffcont", "via1",
            "mvndiffc", "mvpdiffc", "mvpsubdiffcont", "mvnsubdiffcont")

# Metal4 row bus, offsets from the window centre (= pixel origin y), from the wiring plan
RAIL = {"VSS": (18.9, 20.5), "VDD": (25.7, 27.3)}
ANALOG = ["VPR", "VON", "VOFF", "VDB", "IB_SF", "EMU_SRC"]
CONTROL = ["RST", "RST_B", "TX_B", "SEL", "EMU_EN", "STEP", "AZ", "EVEN"]
TRACK = {n: 21.35 + 0.7 * i for i, n in enumerate(ANALOG)}
TRACK.update({n: 28.15 + 0.7 * i for i, n in enumerate(CONTROL)})
EVENT_Y = [34.25 + 0.7 * i for i in range(18)]  # event tracks, owned by pixel position (set by the tile)
EVENTS = ("ON", "OFF")
BUS_W = 0.38                  # Metal4 bus track width


def mag(x):
    return int(round(x * U))


# ------------------------------------------------------------------------------------------------ geometry
def tr_rect(t, r):
    a, b, c, d, e, f = t
    x1, y1 = a * r[0] + b * r[1] + c, d * r[0] + e * r[1] + f
    x2, y2 = a * r[2] + b * r[3] + c, d * r[2] + e * r[3] + f
    return (min(x1, x2), min(y1, y2), max(x1, x2), max(y1, y2))


def components(rects):
    """connected groups of touching/overlapping rectangles (list of lists)"""
    n = len(rects)
    par = list(range(n))

    def find(i):
        while par[i] != i:
            par[i] = par[par[i]]
            i = par[i]
        return i
    for i in range(n):
        for j in range(i + 1, n):
            a, b = rects[i], rects[j]
            if a[0] <= b[2] and b[0] <= a[2] and a[1] <= b[3] and b[1] <= a[3]:
                par[find(i)] = find(j)
    g = {}
    for i in range(n):
        g.setdefault(find(i), []).append(rects[i])
    return list(g.values())


def bbox(rs):
    return (min(r[0] for r in rs), min(r[1] for r in rs), max(r[2] for r in rs), max(r[3] for r in rs))


_CELL = {}


def cell_layers(name):
    if name not in _CELL:
        _CELL[name] = G.read_mag(os.path.join(HERE, name + ".mag"))
    return _CELL[name]


# ------------------------------------------------------------------------------------------------ netlist
def pixel_devices(kind):
    """flattened transistors with terminals: {inst: dict(d, g, s, b, kind)}, caps {name: (n1, n2)}, diode (anode, cathode)"""
    subs = G.read_netlist(G.NETLIST)
    ports = G.read_ports(G.NETLIST)
    sub = G.PIXEL[kind][0]
    devs, caps, dio = {}, {}, []

    def walk(name, pre, path, netmap):
        for s in subs[name]:
            t = s.split()
            c = t[0][0].upper()
            if c == "X":
                i = next((j for j, x in enumerate(t) if "=" in x), len(t))
                model = t[i - 1]
                nets = [netmap.get(n, path + n) for n in t[1:i - 1]]
                if model in ("nfet_03v3", "pfet_03v3"):
                    devs[pre + t[0][1:]] = dict(d=nets[0], g=nets[1], s=nets[2], b=nets[3], kind=model[0])
                else:
                    walk(model, pre + t[0] + "_", path + t[0] + ".", dict(zip(ports[model], nets)))
            elif c == "C":
                nets = [netmap.get(n, path + n) for n in t[1:3]]
                caps[t[0]] = tuple(nets)
            elif c == "D":
                nets = [netmap.get(n, path + n) for n in t[1:3]]
                dio.append(tuple(nets))
    walk(sub, "", "", {p: p for p in ports[sub]})
    walk(G.SINK, "xe_", "xe.", {p: p for p in ports[G.SINK]})
    for name, (g, other) in list(caps.items()):
        if name in G.MOS_CAPS:                    # Cs drawn as an NMOS: gate = top plate, everything else = bottom
            devs[name] = dict(d=other, g=g, s=other, b=other, kind="n")
            del caps[name]
    return devs, caps, dio[0], ports[sub]


# ------------------------------------------------------------------------------------------------ pins
class Pin:
    """one connection point of a net. shapes: [(layer, rect um)] metal that belongs to the pin (layer 0 = M1 ...).
    access: 'via1' (route lands with a via1 on the M1 shape) or 'touch' (route touches the shape on M2/M3)"""
    def __init__(self, name, layer, rects, access, alts=None):
        self.name, self.layer, self.rects, self.access = name, layer, rects, access
        self.alts = alts or []        # alternative shapes that are the same electrical node (gate top/bottom)
        self.net = None
        self.role = None
        self.outline = None


def device_pins(inst, cell, t):
    """S/D strips (left to right) and gate pads (per finger: bottom, top) of a transistor cell, in pixel um"""
    _, _, L, _, _, _ = cell_layers(cell)
    m1 = [r for k in M1_TYPES for r in L.get(k, [])]
    diffc = [r for k in ("ndiffc", "pdiffc", "mvndiffc", "mvpdiffc") for r in L.get(k, [])]
    polyc = L.get("polycontact", [])
    comps = components(m1)

    def comp_of(r):
        for c in comps:
            for q in c:
                if q[0] <= r[0] and q[1] <= r[1] and q[2] >= r[2] and q[3] >= r[3]:
                    return c
        raise RuntimeError("contact without metal1")
    um_ = lambda r: tuple(v / U for v in tr_rect(t, r))
    rot = t[1] != 0                                  # turned by 90 degrees
    strips = sorted({id(comp_of(r)): comp_of(r) for r in diffc}.values(), key=lambda c: bbox(c)[0])
    gates_raw = {id(comp_of(r)): comp_of(r) for r in polyc}.values()
    # group gate pads by finger (x centre), bottom first
    fingers = {}
    for c in gates_raw:
        b = bbox(c)
        fingers.setdefault(round((b[0] + b[2]) / 2), []).append(c)
    gates = [sorted(fingers[k], key=lambda c: bbox(c)[1]) for k in sorted(fingers)]
    sd = [[um_(r) for r in c] for c in strips]
    gs = [[[um_(r) for r in c] for c in pads] for pads in gates]
    return sd, gs, rot


def build(kind):
    sub, cell, pre = G.PIXEL[kind]
    rep = json.load(open(os.path.join(HERE, "placement.json")))["cells"][cell]
    devs, caps, (dio_a, dio_k), ports = pixel_devices(kind)
    chains = rep["chains"]
    _, _, PL, PU, _, _ = G.read_mag(os.path.join(HERE, cell + ".mag"))
    W = rep["width"]
    pins, obst = [], []           # obst: (layer, rect, net or None) fixed shapes
    viakeep = []                  # via2 areas of the placement (capacitor bars): no routed via2 closer than the cut spacing
    choice = []                   # (pin list, [net assignment options]) to decide by distance

    for cname, inst, t, box in PU:
        if cname.startswith("D_n_") or cname.startswith("D_p_"):
            sd, gs, rot = device_pins(inst, cname, t)
            nf = len(gs)
            sdp = [Pin(f"{inst}.sd{i}", 0, [bbox(s)], "via1") for i, s in enumerate(sd)]
            gp = [Pin(f"{inst}.g{i}", 0, [bbox(g[0])], "via1", alts=[[bbox(x)] for x in g[1:]]) for i, g in enumerate(gs)]
            for p in sdp:
                p.role = "sd"
            for p in gp:
                p.role = "gate"
            for p in sdp + gp:
                p.centre = (t[2] / U, t[5] / U)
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
                dv = devs[inst]
                for p in gp:
                    p.net = dv["g"]
                a, b = dv["d"], dv["s"]
                opts = [[a if i % 2 == 0 else b for i in range(nf + 1)], [b if i % 2 == 0 else a for i in range(nf + 1)]]
                if opts[0] == opts[1]:
                    for p, n in zip(sdp, opts[0]):
                        p.net = n
                else:
                    choice.append((sdp, opts))
        elif cname.startswith("D_mom_"):
            _, _, L, _, labels, _ = cell_layers(cname)
            m = {k: [tuple(v / U for v in tr_rect(t, r)) for r in L.get(k, [])] for k in ("metal1", "metal2", "metal3", "metal4")}
            comps = components(m["metal2"])
            # plate shapes: component containing label A / B
            def lab(tag):
                for s in labels:
                    p = s.split()
                    if p[-1] == tag:
                        x1, y1, x2, y2 = map(int, p[3:7])
                        return tuple(v / U for v in tr_rect(t, (x1, y1, x2, y2)))
            plates = []
            for tag in ("A", "B"):
                lr = lab(tag)
                cx, cy = lr[0] + 0.1, (lr[1] + lr[3]) / 2
                c = next(c for c in comps if any(r[0] <= cx <= r[2] and r[1] <= cy <= r[3] for r in c))
                plates.append(c)
            viakeep += [tuple(v / U for v in tr_rect(t, r)) for r in L.get("via2", [])]
            pa = [Pin(f"{inst}.{tag}", 1, c, "touch") for tag, c in zip("AB", plates)]
            for p in pa:
                p.outline = bbox(m["metal2"])
            for p in pa:
                for lay in (1, 2):
                    for r in p.rects:
                        obst.append((lay, r, p))
                for r in p.rects:
                    obst.append((0, r, p))
                    obst.append((3, r, p))
            pins += pa
            n1, n2 = caps[inst] if inst in caps else caps[next(k for k in caps if k.split("_")[-1] == inst)]
            if cname.endswith("_r"):              # riser: bar A (near) = floating amplifier node
                fl = [n for n in (n1, n2) if "." in n]
                near = fl[0] if fl else n1
                pa[0].net, pa[1].net = near, (n2 if near == n1 else n1)
            else:
                choice.append((pa, [[n1, n2], [n2, n1]]))
        elif cname == "D_pd_8x8":
            _, _, L, _, _, _ = cell_layers(cname)
            m1 = [tuple(v / U for v in tr_rect(t, r)) for r in L["metal1"]]
            nw = tuple(v / U for v in tr_rect(t, L["nwell"][0]))
            k = [r for r in m1 if r[0] > nw[0] and r[2] < nw[2]]
            ring = [r for r in m1 if r not in k]
            pk, pr = Pin(f"{inst}.K", 0, k, "via1"), Pin(f"{inst}.A", 0, ring, "via1")
            pk.net, pr.net = dio_k, dio_a
            pins += [pk, pr]
            for p in (pk, pr):
                for r in p.rects:
                    obst.append((0, r, p))
            # keep metal off the diode opening, except the strip of the cathode contact and above it
            keep = (nw[0], nw[1], nw[2], k[0][1] - 0.3)
            for lay in (1, 2):
                obst.append((lay, keep, None))
    # guard rings (in the pixel cell itself): psubdiffcont -> VSS, nsubdiffcont -> VDD
    for typ, net in (("psubdiffcont", "VSS"), ("nsubdiffcont", "VDD")):
        rs = [tuple(v / U for v in r) for r in PL.get(typ, [])]
        for c in components(rs):
            p = Pin(f"ring_{net}_{len(pins)}", 0, c, "via1")
            p.net = net
            pins.append(p)
            for r in c:
                obst.append((0, r, p))
    rings = [p for p in pins if p.name.startswith("ring_")]
    for r in PL.get("metal1", []):
        rr = tuple(v / U for v in r)
        own = next((p for p in rings if any(q[0] < rr[2] and rr[0] < q[2] and q[1] < rr[3] and rr[1] < q[3] for q in p.rects)), None)
        obst.append((0, rr, own))

    # decide the free choices: put each option's nets next to the rest of their nets
    def centre(rs):
        b = bbox(rs)
        return ((b[0] + b[2]) / 2, (b[1] + b[3]) / 2)
    fixed = {}
    for p in pins:
        if p.net:
            fixed.setdefault(p.net, []).append(centre(p.rects))
    for net, y in [(n, (RAIL[n][0] + RAIL[n][1]) / 2) for n in RAIL] + [(n, y) for n, y in TRACK.items()]:
        fixed.setdefault(net, []).append((W / 2, y))
    for plist, opts in choice:
        def cost(o):
            c = 0.0
            for p, n in zip(plist, o):
                pts = fixed.get(n, [])
                if pts:
                    x, y = centre(p.rects)
                    c += min(abs(x - a) + abs(y - b) for a, b in pts)
            return c
        best = min(opts, key=cost)
        for p, n in zip(plist, best):
            p.net = n
            fixed.setdefault(n, []).append(centre(p.rects))
    return dict(cell=cell, W=W, pins=pins, obst=obst, ports=ports, rep=rep, devs=devs, viakeep=viakeep, kind=kind)


# ------------------------------------------------------------------------------------------------ raster
def q(x):
    """coordinates of the wiring on a 0.01 um grid"""
    return round(round(x / R) * R, 3)


class Grid:
    """occupancy raster per layer: which net (or job of a net) owns every 0.01 um cell"""
    def __init__(self, x0, y0, x1, y1):
        self.x0, self.y0 = x0, y0
        self.nx, self.ny = int(math.ceil((x1 - x0) / R)), int(math.ceil((y1 - y0) / R))
        self.occ = [np.zeros((self.ny, self.nx), np.int16) for _ in range(4)]   # every shape: id (-1 anonymous)
        self.fix = [np.zeros((self.ny, self.nx), np.int16) for _ in range(4)]   # the placement only (never ripped up)
        self.vias = {1: [], 2: [], 3: []}                                       # (x, y, id)
        self.netof = np.zeros(4096, np.int16)      # id -> net id (a power net is wired as several jobs, each with an id)
        self.netof[-1] = -1

    def win(self, r, grow=0.0):
        i1 = max(0, int(math.floor((r[0] - grow - self.x0) / R + 1e-6)))
        j1 = max(0, int(math.floor((r[1] - grow - self.y0) / R + 1e-6)))
        i2 = min(self.nx, int(math.ceil((r[2] + grow - self.x0) / R - 1e-6)))
        j2 = min(self.ny, int(math.ceil((r[3] + grow - self.y0) / R - 1e-6)))
        return i1, j1, i2, j2

    def paint(self, lay, r, nid, fixed=False):
        i1, j1, i2, j2 = self.win(r)
        for arr in ([self.occ[lay], self.fix[lay]] if fixed else [self.occ[lay]]):
            a = arr[j1:j2, i1:i2]
            if nid == -1:
                a[:] = -1
            else:
                a[a == 0] = nid

    def nets_near(self, lay, r):
        i1, j1, i2, j2 = self.win(r, SP[lay] - 0.005)
        return set(np.unique(self.occ[lay][j1:j2, i1:i2]).tolist())

    def cum(self, arr, nid):
        """2-D prefix sum of the cells that belong to another net"""
        f = (arr != 0) & (self.netof[arr] != nid)
        c = np.zeros((arr.shape[0] + 1, arr.shape[1] + 1), np.int32)
        np.cumsum(f, axis=0, dtype=np.int32, out=c[1:, 1:])
        np.cumsum(c[1:, 1:], axis=1, out=c[1:, 1:])
        return c

    @staticmethod
    def legal_nodes(c, lay, half, ir, jr):
        """bool [len(jr), len(ir)]: a square of half size `half` centred on node (ir, jr) keeps the spacing"""
        ny, nx = c.shape[0] - 1, c.shape[1] - 1
        k = int(math.ceil((half + SP[lay]) / R - 1e-6))
        j1 = np.clip(jr - k, 0, ny); j2 = np.clip(jr + k, 0, ny)
        i1 = np.clip(ir - k, 0, nx); i2 = np.clip(ir + k, 0, nx)
        s = c[np.ix_(j2, i2)] - c[np.ix_(j1, i2)] - c[np.ix_(j2, i1)] + c[np.ix_(j1, i1)]
        return s == 0


_CORE = None


def core():
    """the search core (astar_core.c), compiled on first use into _chk/"""
    global _CORE
    if _CORE is None:
        src = os.path.join(HERE, "astar_core.c")
        d = os.path.join(HERE, "_chk")
        os.makedirs(d, exist_ok=True)
        so = os.path.join(d, "astar_core.so")
        if not os.path.exists(so) or os.path.getmtime(so) < os.path.getmtime(src):
            subprocess.run([os.environ.get("CC", "cc"), "-O2", "-shared", "-fPIC", "-o", so, src], check=True)
        lib = ctypes.CDLL(so)
        A = np.ctypeslib.ndpointer
        lib.astar.restype = ctypes.c_int
        lib.astar.argtypes = [ctypes.c_int, ctypes.c_int, A(np.uint8), A(np.uint8), A(np.float32), A(np.float32),
                              A(np.float64), A(np.float64), A(np.float64), A(np.float64),
                              ctypes.c_int, A(np.int32), A(np.float64), A(np.uint8),
                              ctypes.c_double, ctypes.c_double, ctypes.c_double, ctypes.c_int, A(np.int32), ctypes.c_int]
        _CORE = lib
    return _CORE


# ------------------------------------------------------------------------------------------------ router
COST_PAD2 = 2.0   # metal2 step that would make another net's reserved pin pad unusable
COST_PAD3 = 3.0   # metal3 step above another net's reserved pin pad (its way out through a stacked via)
SOFTPEN = 1.0     # trial routes: per step through another net's wiring
MARGIN = 8.0      # um above and below a job's pins that are searched first; the whole column when that fails
# Keep-apart. During an exposure the frame control wires swing rail to rail while the event path is watching for
# millivolts on high-impedance nodes. Post-layout simulation of pixel A showed false events from about 1 fF between
# the control wires and the amplifier. A step of a wire of one group within KEEP_SAME um of metal of the other group on
# the same layer, or within KEEP_OVER um of it on the layer above or below, costs extra, so the router goes round
# wherever there is room. `--search N` tries N seeds in parallel and keeps the complete wiring with the best score.
# Still open: the integration node vs should be on the aggressor side too (0.9 fF to VDIFF and 0.7 fF to the amplifier
# input remain in pixel A); with vs and vint as aggressors no seed settled within the exchange budget.
AGGRESSORS = ("TX_B", "RST_B", "SEL") if os.environ.get("KEEP", "1") == "1" else ()   # KEEP=0: no keep-apart rule                                                   # frame control
VICTIMS = ("PD", "VLOG", "VSF", "VDIFF", "vfb", "vint", "vs", ".X", "on_a", "off_a")    # ".X": the amplifier input
KEEP_SAME, KEEP_OVER = 1.2, 0.3
# Pixel C has more nodes that hold a charge or wait for millivolts, and more lines that switch while they do: the
# auto-zero lines (AZ and its three inverter outputs) switch after the reset switch has opened, so every femtofarad
# from them to the amplifier input X stays there as charge (10 % of the first wiring, about 0.1 fF net, was the limit
# in simulation); the photoreceptor nodes PD and VLOG answer a kick with a glitch that the amplifier multiplies by 50;
# the comparator inputs gon / goff float after the auto-zero. KEEP_PAIRS: kind -> list of (nets, the nets they must
# keep away from). With all of them (KEEPC=2) no seed settled; KEEPC=1 keeps the pairs that decide.
_DIG_C = ("AZ", "AZB", "AZi", "AZB2", "EVEN", "EVB", "ON", "OFF", "onx", "offx", "on_b", "tbon", "tboff", "RST",
          "RST_B", "TX_B", "SEL")
_AZ_C = ("AZ", "AZB", "AZi", "AZB2")
KEEPC = os.environ.get("KEEPC", "5")     # 5: the set the committed wiring of C was made with; 1, 3, 4: smaller sets that were tried; 2: every line; 0: none
KEEP_PAIRS = {"0": {},
              "1": {"C": [(("X", "PD"), _AZ_C), (("VLOG",), _AZ_C + ("ON", "onx", "OFF"))]},
              "3": {"C": [(("X", "PD", "VLOG"), _AZ_C + ("ON", "OFF", "onx", "offx", "on_b", "EVB", "EVEN"))]},
              "4": {"C": [(("X", "PD", "VLOG"), _AZ_C + ("ON", "OFF", "onx", "offx", "on_b", "EVB", "EVEN")),
                          (("X",), ("gon", "goff")), (("PD", "VLOG"), ("tbon", "tboff"))]},
              "5": {"C": [(("X", "PD", "VLOG"), _AZ_C + ("ON", "OFF", "onx", "offx", "on_b", "EVB", "EVEN", "tbon", "tboff", "RST")),
                          (("gon",), _AZ_C + ("EVB", "EVEN", "ON", "OFF", "offx", "on_b", "tboff", "RST", "SEL", "RST_B", "TX_B")),
                          (("goff",), _AZ_C + ("EVB", "EVEN", "ON", "OFF", "onx", "on_b", "tbon", "RST", "SEL", "RST_B", "TX_B")),
                          (("X",), ("gon", "goff"))]},
              "2": {"C": [(("PD", "VLOG", "vfb", "X"), _DIG_C),
                          (("gon",), tuple(n for n in _DIG_C if n not in ("tbon", "RST"))),
                          (("goff",), tuple(n for n in _DIG_C if n not in ("tboff", "RST")))]}}[KEEPC]
COST_KEEP_SAME, COST_KEEP_OVER = float(os.environ.get("COST_KEEP", 2.5)), 1.2        # per step of 0.1 um
POLISH = int(os.environ.get("POLISH", 0))      # rounds of the polishing pass (see polish()); 0 = none
POLISH_MULT = float(os.environ.get("POLISH_MULT", 6.0))
RETRY = int(os.environ.get("RETRY", 2))        # further rounds for jobs that were given up in the first one
BUDGET = int(os.environ.get("BUDGET", 60))       # exchanges (a blocked job displacing others) before an attempt is dropped
SEEDS = {"A": 6, "B": 0, "C": 0}   # kind -> seed that is known to settle for the committed placement (found by a run without it)
FEW = 4           # contact strips with at most this many via positions along them get one reserved position


class Router:
    def __init__(self, P):
        self.P = P
        W = self.W = P["W"]
        ys = [r[1] for _, r, _ in P["obst"]] + [r[3] for _, r, _ in P["obst"]]
        self.y0, self.y1 = math.floor(min(ys)) - 1.0, math.ceil(max(ys)) + 1.0
        if "yr" in P:                    # block mode (route_block.py): tap rows and rails outside the block
            self.y0, self.y1 = math.floor(min(self.y0, P["yr"][0])), math.ceil(max(self.y1, P["yr"][1]))
        g = self.g = Grid(-1.0, self.y0, W + 1.0, self.y1)
        nets = sorted({p.net for p in P["pins"]} | set(TRACK) | set(RAIL))
        self.nid = {n: i + 1 for i, n in enumerate(nets)}
        self.name = {i: n for n, i in self.nid.items()}
        self.jobnet = {n: n for n in nets}         # job -> net
        for i in self.nid.values():
            g.netof[i] = i
        for lay, r, p in P["obst"]:
            g.paint(lay, r, -1 if p is None else self.nid[p.net], fixed=True)
        for lay in (1, 2):         # keep the pixel's metal inside its outline
            g.paint(lay, (-1.0, self.y0, -SP[lay], self.y1), -1, fixed=True)
            g.paint(lay, (W + SP[lay], self.y0, W + 1.0, self.y1), -1, fixed=True)
        self.wires, self.viasout, self.spines, self.jobs = {}, {}, {}, {}
        self.softcache = {}
        is_v = lambda n: any(n == v or (v.startswith(".") and n.endswith(v)) for v in VICTIMS)
        agg = [n for n in nets if n in AGGRESSORS]
        vic = [n for n in nets if is_v(n)]
        self.enemy = {}                    # net -> lookup table over net ids: True for the nets it must keep away from
        foes = {}
        for mine, others in ((agg, vic), (vic, agg)):
            for n in mine:
                foes.setdefault(n, set()).update(others)
        for mine, others in KEEP_PAIRS.get(P.get("kind"), []):
            for a in mine:
                for b in others:
                    if a in self.nid and b in self.nid:
                        foes.setdefault(a, set()).add(b)
                        foes.setdefault(b, set()).add(a)
        self.foes = foes
        for n, others in foes.items():
            if others:
                lut = np.zeros(4096, bool)
                lut[[self.nid[o] for o in others]] = True
                self.enemy[n] = lut
        self.keep_sum = 0.0
        self.keep_mult = 1.0
        self.coords()
        self.hist = np.zeros(2 * self.NN, np.float32)
        self.pathbuf = np.zeros(2 * self.NN, np.int32)
        d = VIA_DRAWN[2] / 2 + VIA_SP[2] + 0.02
        self.vb_fixed = np.zeros((self.NY, self.NX), bool)
        for r in P.get("viakeep", []):
            ii = np.nonzero((self.xa > r[0] - d) & (self.xa < r[2] + d))[0]
            jj = np.nonzero((self.ya > r[1] - d) & (self.ya < r[3] + d))[0]
            if len(ii) and len(jj):
                self.vb_fixed[np.ix_(jj, ii)] = True
        self.plan_access()
        self.build_zone()

    # -------------------------------------------------------------------- grid and access points
    def coords(self):
        W = self.W
        gx = [round(0.2 + i * STEP, 2) for i in range(int(round((W - 0.4) / STEP)) + 1)]
        gy = [round(math.ceil(self.y0 + 0.5) + i * STEP, 2) for i in range(int((self.y1 - self.y0 - 1.0) / STEP))]
        xs, ys = set(gx), set(gy)

        def along(a, b, base, short=False):
            pts = [v for v in base if a - 1e-9 <= v <= b + 1e-9]
            pts = pts if pts else [q((a + b) / 2)]
            if short:   # contact strip: the pad may also stick out a little beyond either end. On a 1 um strip this
                # is what lets a strap between the two outer strips of a device pass the pad of the middle strip
                pts = pts + [q(a - 0.06), q(a - 0.12), q(b + 0.06), q(b + 0.12)]
            return pts

        def across(a, b):
            if b - a >= 2 * VP - 1e-9:
                return [q((a + b) / 2)]
            # narrow pad: centred, flush with either edge, or sticking out further on either side (the via cut stays
            # enclosed by the 0.38 pad, the pad still overlaps the pin)
            return list(dict.fromkeys([q((a + b) / 2), q(a + VP), q(b - VP), q(a + VP + 0.06), q(b - VP - 0.06),
                                       q(a + VP + 0.12), q(b - VP - 0.12)]))
        self.acc = {}
        for p in self.P["pins"]:
            pts = []
            for rs in [p.rects] + p.alts:
                for r in rs:
                    w, h = r[2] - r[0], r[3] - r[1]
                    if p.access == "via1":
                        sd = p.role == "sd"
                        if h >= w:
                            for y in along(r[1] + VP, r[3] - VP, gy, sd):
                                for x in across(r[0], r[2]):
                                    pts.append((x, y, 1, "v1"))
                        else:
                            for x in along(r[0] + VP, r[2] - VP, gx, sd):
                                for y in across(r[1], r[3]):
                                    pts.append((x, y, 1, "v1"))
                    else:                   # touch on M2/M3 where the shape lies on the outline of its capacitor
                        ob = p.outline
                        for lay in (1, 2):
                            for xx in along(r[0] + HW, r[2] - HW, gx):
                                if abs(r[1] - ob[1]) < 1e-6: pts.append((xx, q(r[1]), lay, "t"))
                                if abs(r[3] - ob[3]) < 1e-6: pts.append((xx, q(r[3]), lay, "t"))
                            for yy in along(r[1] + HW, r[3] - HW, gy):
                                if abs(r[0] - ob[0]) < 1e-6: pts.append((q(r[0]), yy, lay, "t"))
                                if abs(r[2] - ob[2]) < 1e-6: pts.append((q(r[2]), yy, lay, "t"))
            pts = list(dict.fromkeys(pts))
            self.acc[p] = pts
            for x, y, _, _ in pts:
                xs.add(x); ys.add(y)
        self.tapy = {n: ([round(v, 3) for v in y] if isinstance(y, (list, tuple)) else [round(y, 3)]) for n, y in TRACK.items()}
        for n, (a, b) in RAIL.items():
            self.tapy[n] = [q(a + 0.3), q((a + b) / 2), q(b - 0.3)]
        for l in self.tapy.values():
            ys.update(l)
        ys.update(round(y, 3) for y in EVENT_Y)
        self.xs = sorted(x for x in xs if HW - 1e-9 <= x <= W - HW + 1e-9)
        self.ys = sorted(y for y in ys if self.y0 + 0.3 <= y <= self.y1 - 0.3)
        self.xi = {x: i for i, x in enumerate(self.xs)}
        self.yi = {y: i for i, y in enumerate(self.ys)}
        self.NX, self.NY = len(self.xs), len(self.ys)
        self.NN = self.NX * self.NY
        self.xa, self.ya = np.array(self.xs), np.array(self.ys)
        self.dxs = np.append(np.diff(self.xa), 0.0)
        self.dys = np.append(np.diff(self.ya), 0.0)
        self.ir = np.array([int(round((x - self.g.x0) / R)) for x in self.xs])
        self.jr = np.array([int(round((y - self.g.y0) / R)) for y in self.ys])

    def job_id(self, job, net):
        if job not in self.nid:
            i = max(self.nid.values()) + 1
            self.nid[job], self.name[i], self.jobnet[job] = i, job, net
            self.g.netof[i] = self.nid[net]
        return self.nid[job]

    def node(self, lay, x, y):
        return ((lay - 1) * self.NY + self.yi[y]) * self.NX + self.xi[x]

    def unnode(self, n):
        i = n % self.NX
        j = (n // self.NX) % self.NY
        return n // self.NN + 1, self.xs[i], self.ys[j]

    # -------------------------------------------------------------------- via positions on the pins
    def plan_access(self):
        """Via positions on the Metal1 pins. Pads with little choice (gate pads, short contact strips) get one
        reserved position each, chosen so that the pads of neighbouring pins of other nets can all be used at the
        same time (fewest choices first, gate pads pushed away from the device). The Metal1 pad of a reserved position
        counts from the start, for a contact strip its Metal2 pad as well (a gate has two pads and uses one).
        Long strips, guard rings and the diode keep every position that is compatible with the reserved ones; the
        router picks one."""
        self.res, self.cand = {}, {}
        todo, free = [], []
        for p in self.P["pins"]:
            if p.access != "via1":
                continue
            m = self.maps(p.net, soft=True)

            def legal(pts):
                return [(x, y) for x, y in pts if x in self.xi and y in self.yi
                        and m[("v", 0)][self.yi[y], self.xi[x]] and m[("v", 1)][self.yi[y], self.xi[x]]]
            pts = list(dict.fromkeys((x, y) for x, y, lay, kind in self.acc[p] if kind == "v1"))
            if p.role in ("sd", "gate"):
                for rs in [p.rects] + p.alts:
                    r = rs[0]
                    cand = legal([(x, y) for x, y in pts if r[0] - 0.4 <= x <= r[2] + 0.4 and r[1] - 0.4 <= y <= r[3] + 0.4])
                    if p.role == "gate" or max(r[2] - r[0], r[3] - r[1]) - 2 * VP < FEW * STEP - 1e-6:
                        todo.append((p, r, cand))
                    else:
                        free.append((p, cand))
            else:
                free.append((p, legal(pts)))
        todo.sort(key=lambda t: len(t[2]))
        lim = 2 * VP + SP[1] - 1e-6        # two Metal2 pads of different nets (also covers Metal1 and the cuts)
        placed = []                        # (x, y, net)

        def clash(x, y, net):
            return any(n != net and abs(a - x) < lim and abs(b - y) < lim for a, b, n in placed)
        for p, r, cand in todo:
            cx, cy = (r[0] + r[2]) / 2, (r[1] + r[3]) / 2
            vert = r[3] - r[1] >= r[2] - r[0]
            dc = getattr(p, "centre", (cx, cy))

            def score(c):
                x, y = c
                if p.role == "gate":      # across the pad: as far from the device as possible; along it: the middle
                    return (-abs((y - dc[1]) if not vert else (x - dc[0])), abs((x - cx) if not vert else (y - cy)))
                return (abs((x - cx) if vert else (y - cy)), abs((y - cy) if vert else (x - cx)))
            ok = next(((x, y) for x, y in sorted(cand, key=score) if not clash(x, y, p.net)), None)
            if ok is None:
                continue
            placed.append((ok[0], ok[1], p.net))
            self.res.setdefault(p, []).append(ok)
            pad = (ok[0] - VP, ok[1] - VP, ok[0] + VP, ok[1] + VP)
            self.g.paint(0, pad, self.nid[p.net], fixed=True)
            if p.role == "sd":             # the only position of this pin: its Metal2 pad is certain, keep others away
                self.g.paint(1, pad, self.nid[p.net], fixed=True)
        for p, cand in free:
            self.cand.setdefault(p, []).extend((x, y) for x, y in cand if not clash(x, y, p.net))
        self.softcache.clear()
        bad = [p.name for p in self.P["pins"] if p.access == "via1" and not self.res.get(p) and not self.cand.get(p)]
        if bad:
            print("  no via position for:", bad)

    def build_zone(self):
        """extra cost for the other nets near a reserved pad: Metal3 above it is its way out through a stacked via,
        Metal2 around it would make the pad unusable"""
        NN, NX = self.NN, self.NX
        reach = VP + SP[1] + HW - 1e-6
        self.zone = np.zeros(2 * NN, np.float32)
        own = {}
        for p, pos in self.res.items():
            share = 1.0 / len(pos)
            for x, y in pos:
                ii = np.nonzero(np.abs(self.xa - x) < reach)[0]
                jj = np.nonzero(np.abs(self.ya - y) < reach)[0]
                k = (jj[:, None] * NX + ii[None, :]).ravel()
                o = own.setdefault(p.net, {})
                for lay0, c in ((0, COST_PAD2 * share), (1, COST_PAD3 * share)):
                    self.zone[lay0 * NN + k] += c
                    for t in (lay0 * NN + k).tolist():
                        o[t] = o.get(t, 0.0) + c
        self.zone_own = {n: (np.fromiter(o.keys(), np.int64, len(o)), np.fromiter(o.values(), np.float32, len(o)))
                         for n, o in own.items()}

    def keep_cost(self, net, rows):
        """extra cost per routing node for coming close to metal of the nets this net must keep away from"""
        lut = self.enemy.get(net)
        if lut is None:
            return None
        g = self.g
        K = int(KEEP_SAME / R) + 2
        lo, hi = (0, g.ny) if rows is None else rows
        ja, jb = max(0, lo - K), min(g.ny, hi + K)
        sel = np.nonzero((self.jr >= lo) & (self.jr < hi))[0]
        cum = {}
        for lay in range(4):
            f = lut[g.netof[g.occ[lay][ja:jb]]]
            if f.any():
                c = np.zeros((f.shape[0] + 1, f.shape[1] + 1), np.int32)
                np.cumsum(f, axis=0, dtype=np.int32, out=c[1:, 1:])
                np.cumsum(c[1:, 1:], axis=1, out=c[1:, 1:])
                cum[lay] = c

        def near(c, dist):
            k = int(round(dist / R))
            ny, nx = c.shape[0] - 1, c.shape[1] - 1
            jr = self.jr[sel] - ja
            j1 = np.clip(jr - k, 0, ny); j2 = np.clip(jr + k, 0, ny)
            i1 = np.clip(self.ir - k, 0, nx); i2 = np.clip(self.ir + k, 0, nx)
            return (c[np.ix_(j2, i2)] - c[np.ix_(j1, i2)] - c[np.ix_(j2, i1)] + c[np.ix_(j1, i1)]) > 0
        out = np.zeros((2, self.NY, self.NX), np.float32)
        for lay in (1, 2):
            if lay in cum:
                out[lay - 1][sel] += COST_KEEP_SAME * near(cum[lay], KEEP_SAME + HW)
            for other in (lay - 1, lay + 1):
                if other in cum:
                    out[lay - 1][sel] += COST_KEEP_OVER * near(cum[other], KEEP_OVER + HW)
        return out.ravel()

    def keep_score(self):
        """how much metal of nets that must keep apart lies close to each other in the present wiring (um^2 of Metal2/3
        of a net within KEEP_SAME um of metal of one of its opposite nets on the same layer, plus the area directly
        above or below it; every pair counted from both sides, halved). 0 = fully apart. Used to compare wirings."""
        g = self.g
        if not self.enemy:
            return 0.0
        k = int(round(KEEP_SAME / R))
        score = 0.0
        ids = {lay: g.netof[g.occ[lay]] for lay in range(4)}
        for n, lut in self.enemy.items():
            i = self.nid[n]
            for lay in (1, 2):
                a = ids[lay] == i
                if not a.any():
                    continue
                jj, ii = np.nonzero(a.any(1))[0], np.nonzero(a.any(0))[0]
                j0, j1 = max(0, jj[0] - k), min(a.shape[0], jj[-1] + k + 1)      # only the part of the raster the net is in
                i0, i1 = max(0, ii[0] - k), min(a.shape[1], ii[-1] + k + 1)
                a = a[j0:j1, i0:i1]
                f = lut[ids[lay][j0:j1, i0:i1]]
                if f.any():
                    score += float((a & (wsum(f, -k, k + 1) > 0)).sum()) * R * R
                for other in (lay - 1, lay + 1):
                    f = lut[ids[other][j0:j1, i0:i1]]
                    if f.any():
                        score += float((a & f).sum()) * R * R
        return round(score / 2, 3)

    def cost_for(self, net):
        c = self.hist + self.zone
        if net in self.zone_own:
            idx, val = self.zone_own[net]
            c[idx] -= val
            np.maximum(c, 0.0, out=c)
        return c

    # -------------------------------------------------------------------- legality of a net, at the nodes
    def _legal(self, src, nid, rows):
        g = self.g
        K = 60
        lo, hi = (0, g.ny) if rows is None else rows
        ja, jb = max(0, lo - K), min(g.ny, hi + K)
        sel = np.nonzero((self.jr >= lo) & (self.jr < hi))[0]
        m = {}
        for lay in (0, 1, 2):
            c = g.cum(src[lay][ja:jb], nid)
            for kind, half in ((("v", VP), ("w", HW)) if lay else (("v", VP),)):
                a = np.zeros((self.NY, self.NX), bool)
                a[sel] = g.legal_nodes(c, lay, half, self.ir, self.jr[sel] - ja)
                m[(kind, lay)] = a
        return m

    def maps(self, net, soft=False, rows=None):
        """where a wire ('w') or a via pad ('v') of this net may sit, per layer, at the routing nodes.
        soft: against the placement only (other nets' wiring ignored); rows: raster rows to evaluate (else all)"""
        nid = self.nid[net]
        if soft:
            if net not in self.softcache:
                self.softcache[net] = self._legal(self.g.fix, nid, None)
            m = dict(self.softcache[net])
        else:
            m = self._legal(self.g.occ, nid, rows)
        m["vb"] = self.vb_fixed.copy() if hasattr(self, "vb_fixed") else np.zeros((self.NY, self.NX), bool)
        m["soft"] = soft
        if not soft:
            for (x, y, n) in self.g.vias[2]:
                self.block_via(m["vb"], x, y, self.g.netof[n] == nid)
        return m

    def block_via(self, vb, x, y, own):
        d = VIA_DRAWN[2] + VIA_SP[2] - 1e-6
        ii = np.nonzero(np.abs(self.xa - x) < d)[0]
        jj = np.nonzero(np.abs(self.ya - y) < d)[0]
        if len(ii) and len(jj):
            vb[np.ix_(jj, ii)] = True
            if own and x in self.xi and y in self.yi:
                vb[self.yi[y], self.xi[x]] = False

    def via_ok(self, v, x, y, nid, soft=False):
        d = VIA_DRAWN[v] + VIA_SP[v]
        if v == 3:                         # Metal4 pads of one net must touch or keep the spacing (no notch)
            d = max(d, 2 * VP + SP[3])
        for (a, b, n) in self.g.vias[v]:
            n = self.g.netof[n]
            if soft and n != nid:
                continue
            if abs(a - x) < d - 1e-6 and abs(b - y) < d - 1e-6:
                if not (n == nid and abs(a - x) < 1e-6 and abs(b - y) < 1e-6):
                    return False
        return True

    # -------------------------------------------------------------------- pins -> graph nodes
    def pin_nodes(self, p, m):
        """{node: (cost, shapes, vias)} for the access points of pin p that are legal now"""
        out = {}
        nid = self.nid[p.net]
        soft = m["soft"]
        if p.access == "via1":
            for x, y in self.res.get(p, []) + self.cand.get(p, []):
                j, i = self.yi[y], self.xi[x]
                if m[("v", 0)][j, i] and m[("v", 1)][j, i] and self.via_ok(1, x, y, nid, soft):
                    pad = (x - VP, y - VP, x + VP, y + VP)
                    out[self.node(1, x, y)] = (0.3, [(0, pad), (1, pad)], [(1, x, y)])
        else:
            for x, y, lay, kind in self.acc[p]:
                if x in self.xi and y in self.yi and m[("w", lay)][self.yi[y], self.xi[x]]:
                    out[self.node(lay, x, y)] = (0.0, [], [])
        return out

    def tap_nodes(self, net, m, cost):
        """Metal3 nodes where a via3 up to the row bus of `net` can sit; spots above other nets' pads cost extra"""
        out = {}
        nid = self.nid[net]
        pitch = self.P.get("tap_pitch")           # blocks: tap pads only on this pitch, room between them for the tile
        for y in self.tapy.get(net, []):
            j = self.yi[y]
            for i, x in enumerate(self.xs):
                if pitch and abs(x / pitch - round(x / pitch)) > 1e-3:
                    continue
                if VP <= x <= self.W - VP and m[("v", 2)][j, i] and self.via_ok(3, x, y, nid, m["soft"]):
                    n = self.node(2, x, y)
                    pad = (x - VP, y - VP, x + VP, y + VP)
                    out[n] = (4.0 * float(cost[n]), [(2, pad), (3, pad)], [(3, x, y)])
        return out

    # -------------------------------------------------------------------- jobs
    def add_job(self, job, net, pins, drop=None, spine=None):
        """drop: None = connect all pins (and the bus tap or spine); 'taps' = connect the pin to its rail;
        list of ring pins = connect the pin to the rail or to one of these rings"""
        self.job_id(job, net)
        ys = [v for p in pins for rs in [p.rects] + p.alts for r in rs for v in (r[1], r[3])]
        lo, hi = min(ys), max(ys)
        if drop is None:
            ty = list(self.tapy.get(net, []))
            if len(ty) > 3:                # block with tap rows inside (route_block.py): search near the pins first
                near = [y for y in ty if lo - 3.0 <= y <= hi + 3.0]
                ty = near or [min(ty, key=lambda y: min(abs(y - lo), abs(y - hi)))]
            if spine is not None:
                ty += [EVENT_Y[0], EVENT_Y[-1]]
            lo, hi = min([lo] + ty), max([hi] + ty)
        else:
            tgt = [(y, y) for y in self.tapy.get(net, [])]
            if drop != "taps":
                tgt += [(r[1], r[3]) for rp in drop for r in rp.rects]
            c, d = min(tgt, key=lambda t: max(0.0, t[0] - hi, lo - t[1]))
            lo, hi = min(lo, max(c, min(d, lo))), max(hi, min(d, max(c, hi)))
        g = self.g
        rows = (max(0, int((lo - MARGIN - g.y0) / R)), min(g.ny, int((hi + MARGIN - g.y0) / R)))
        self.jobs[job] = dict(net=net, pins=pins, drop=drop, spine=spine, rows=rows)

    def search(self, w, vok, cost, vcost, srcs, tree):
        NX, NY = self.NX, self.NY
        src = np.fromiter(srcs.keys(), np.int32, len(srcs))
        sc = np.fromiter(srcs.values(), np.float64, len(srcs))
        t = np.fromiter(tree, np.int64, len(tree))
        target = np.zeros(2 * self.NN, np.uint8)
        target[t] = 1
        tx, ty = self.xa[t % NX], self.ya[(t // NX) % NY]
        hx = np.maximum(0.0, np.maximum(tx.min() - self.xa, self.xa - tx.max()))
        hy = np.maximum(0.0, np.maximum(ty.min() - self.ya, self.ya - ty.max()))
        n = core().astar(NX, NY, w, vok, cost, vcost, self.dxs, self.dys, hx, hy, len(src), src, sc, target,
                         COST_WRONG, COST_BEND, COST_VIA, 6000000, self.pathbuf, len(self.pathbuf))
        return self.pathbuf[:n].tolist() if n else None

    def close_vias(self, path):
        """two via2 of one path closer than the cut spacing: returns the grid indices around the first of them (every
        spot closer than the spacing to it, without the spot itself), else None"""
        d = VIA_DRAWN[2] + VIA_SP[2] - 1e-6
        seen = []
        for a, b in zip(path, path[1:]):
            if a // self.NN != b // self.NN:
                k = a % self.NN
                x, y = self.xs[k % self.NX], self.ys[k // self.NX]
                for u, v, ku in seen:
                    if abs(x - u) < d and abs(y - v) < d:
                        ii = np.nonzero(np.abs(self.xa - u) < d)[0]
                        jj = np.nonzero(np.abs(self.ya - v) < d)[0]
                        kk = (jj[:, None] * self.NX + ii[None, :]).ravel()
                        return kk[kk != ku]
                seen.append((x, y, k))
        return None

    def route_job(self, job, soft=False, full=False):
        """returns (ok, shapes, vias, failed group). Real routes paint as they go; trial routes (soft) ignore the
        other nets' wiring at a price and only return the shapes."""
        d = self.jobs[job]
        net, pins, drop = d["net"], d["pins"], d["drop"]
        jid = self.nid[job]
        rows = None if full else d["rows"]
        NN, NX, NY = self.NN, self.NX, self.NY
        hard = self.maps(net, rows=rows)
        if soft:
            m = self.maps(net, soft=True)
            if rows is not None:
                inside = ((self.jr >= rows[0]) & (self.jr < rows[1]))[:, None]
                for k in [k for k in m if isinstance(k, tuple)]:
                    m[k] = m[k] & inside
        else:
            m = hard
        w = np.concatenate([m[("w", 1)].ravel(), m[("w", 2)].ravel()]).astype(np.uint8)
        cost = self.cost_for(net)
        kc = self.keep_cost(net, rows)
        if kc is not None:
            if self.keep_mult != 1.0:
                kc = kc * self.keep_mult
            cost += kc
        vcost = np.zeros(NN, np.float32)
        self.contested = []
        if soft:
            hw = np.concatenate([hard[("w", 1)].ravel(), hard[("w", 2)].ravel()])
            cost[~hw] += SOFTPEN
            vcost[~(hard[("v", 1)] & hard[("v", 2)] & ~hard["vb"]).ravel()] += 2.0
        shapes, vias = [], []
        groups = [(p.name, self.pin_nodes(p, m)) for p in pins]
        if drop is not None:
            tg = self.tap_nodes(net, m, cost)
            if drop != "taps":
                for rp in drop:
                    tg.update(self.pin_nodes(rp, m))
            groups.append(("rail", tg))
        elif net in self.tapy:
            groups.append(("tap", self.tap_nodes(net, m, cost)))
        if d["spine"] is not None:
            groups.append(("spine", d["spine"]))
        empty = [gname for gname, gn in groups if not gn]
        if empty:
            return False, shapes, vias, empty[0]
        if len(groups) < 2:
            return True, shapes, vias, None
        start = groups.pop() if drop is not None else groups.pop(0)
        startn = dict(start[1])
        tree = set(startn)
        committed = set()
        keep_all = drop is not None
        px = lambda n: self.xs[n % NX]
        py = lambda n: self.ys[(n // NX) % NY]
        while groups:
            tl = list(tree)
            samp = tl[:: max(1, len(tl) // 80)]

            def dist(gr):
                ks = list(gr[1].keys())
                return min(abs(px(a) - px(t)) + abs(py(a) - py(t)) for a in ks[:: max(1, len(ks) // 30)] for t in samp)
            groups.sort(key=dist)
            gname, gnodes = groups.pop(0)
            srcs = {n: v[0] for n, v in gnodes.items()}
            hit = tree & set(srcs)
            if hit:                              # pin already touched by the tree (same node)
                path = [min(hit)]
            else:
                vok = (m[("v", 1)] & m[("v", 2)] & ~m["vb"]).ravel().astype(np.uint8)
                for _ in range(30):              # two via2 of one path closer than the cut spacing: keep the first,
                    path = self.search(w, vok, cost, vcost, srcs, tree)      # forbid every spot too close to it
                    kk = self.close_vias(path) if path else None
                    if kk is None:
                        break
                    vok[kk] = 0
                else:
                    path = None
            if path is None:
                return False, shapes, vias, gname
            sn, en = path[0], path[-1]
            if kc is not None and not soft:
                self.keep_sum += float(kc[path].sum())
            if soft:
                self.contested += [nd for nd in path if not hw[nd]]
                for nd in (sn, en):              # a pad or tap that is blocked now: weighs more
                    k = nd % NN
                    if not hard[("v", nd // NN + 1)][k // NX, k % NX]:
                        self.contested += [nd] * 4
            new_sh, new_v = list(gnodes[sn][1]), list(gnodes[sn][2])
            if en in startn and en not in committed:
                new_sh += startn[en][1]; new_v += startn[en][2]
                committed.add(en)
                if not keep_all:
                    tree = {en}
            for a, b in zip(path, path[1:]):
                la, xa, ya = self.unnode(a)
                lb, xb, yb = self.unnode(b)
                if la != lb:
                    new_v.append((2, xa, ya))
                    new_sh += [(1, (xa - VP, ya - VP, xa + VP, ya + VP)), (2, (xa - VP, ya - VP, xa + VP, ya + VP))]
                else:
                    new_sh.append((la, (min(xa, xb) - HW, min(ya, yb) - HW, max(xa, xb) + HW, max(ya, yb) + HW)))
            tree |= set(path)
            for v, x, y in new_v:
                if v == 2:
                    self.block_via(m["vb"], x, y, True)
                if not soft and (x, y, jid) not in self.g.vias[v]:
                    self.g.vias[v].append((x, y, jid))
            if not soft:
                for lay, r in new_sh:
                    self.g.paint(lay, r, jid)
            shapes += new_sh; vias += new_v
        return True, shapes, vias, None

    def route(self, job, soft=False):
        r = self.route_job(job, soft)
        if not r[0] and self.jobs[job]["rows"] is not None:
            if not soft:
                self.unroute(job)
            r = self.route_job(job, soft, full=True)
        return r

    def commit(self, job, shapes, vias):
        jid = self.nid[job]
        for lay, r in shapes:
            self.g.paint(lay, r, jid)
        for v, x, y in vias:
            if (x, y, jid) not in self.g.vias[v]:
                self.g.vias[v].append((x, y, jid))
        self.wires[job], self.viasout[job] = merge_segments(shapes), list(dict.fromkeys(vias))

    def victims(self, job, shapes, vias):
        nid = self.nid[self.jobnet[job]]
        out = set()
        for lay, r in shapes:
            out |= self.g.nets_near(lay, r)
        for v, x, y in vias:
            d = VIA_DRAWN[v] + VIA_SP[v]
            for (a, b, n) in self.g.vias[v]:
                if abs(a - x) < d - 1e-6 and abs(b - y) < d - 1e-6:
                    out.add(n)
        return {self.name[i] for i in out if i > 0 and self.g.netof[i] != nid and self.name[i] in self.wires}

    def unroute(self, job):
        jid = self.nid[job]
        for lay in range(4):
            a, fx = self.g.occ[lay], self.g.fix[lay]
            a[(a == jid) & (fx != jid)] = 0
        for v in self.g.vias:
            self.g.vias[v] = [t for t in self.g.vias[v] if t[2] != jid]
        for lay, r in self.spines.get(job, []):
            self.g.paint(lay, r, jid)
        self.wires.pop(job, None)
        self.viasout.pop(job, None)
        # another job of the same net may lie on the same metal: what it shares with the removed one must stay
        net = self.jobnet[job]
        for other, sh in self.wires.items():
            if other != job and self.jobnet[other] == net:
                oid = self.nid[other]
                for lay, r in sh:
                    self.g.paint(lay, r, oid)

    def jobs_around(self, nodes, reach=2.5):
        """routed jobs with wiring within `reach` um of the box around these grid nodes"""
        if not nodes:
            return set()
        k = np.array(nodes) % self.NN
        x, y = self.xa[k % self.NX], self.ya[k // self.NX]
        g = self.g
        i1, j1, i2, j2 = g.win((x.min() - reach, y.min() - reach, x.max() + reach, y.max() + reach))
        ids = set()
        for lay in (1, 2):
            ids |= set(np.unique(g.occ[lay][j1:j2, i1:i2]).tolist())
        return {self.name[i] for i in ids if i > 0 and self.name[i] in self.wires}

    def bump(self, nodes, step=0.15, top=4.0):
        """contested spots get more expensive for everybody, a little more each time"""
        h = self.hist.reshape(2, self.NY, self.NX)
        for nd in nodes:
            lay0, k = nd // self.NN, nd % self.NN
            i0, j0 = k % self.NX, k // self.NX
            v = h[lay0, max(0, j0 - 4):j0 + 5, max(0, i0 - 4):i0 + 5]
            np.minimum(v + step, top, out=v)


def merge_segments(shapes):
    """join collinear wire pieces of the same layer into long rectangles"""
    out, rest = [], {}
    for lay, r in shapes:
        w, h = round(r[2] - r[0], 3), round(r[3] - r[1], 3)
        if abs(h - 2 * HW) < 1e-6 and w > h + 1e-6:
            rest.setdefault((lay, "h", round(r[1], 3)), []).append((r[0], r[2]))
        elif abs(w - 2 * HW) < 1e-6 and h > w + 1e-6:
            rest.setdefault((lay, "v", round(r[0], 3)), []).append((r[1], r[3]))
        else:
            out.append((lay, tuple(round(v, 3) for v in r)))
    for (lay, d, c), segs in rest.items():
        segs.sort()
        a, b = segs[0]
        for s, e in segs[1:]:
            if s <= b + 1e-6:
                b = max(b, e)
            else:
                out.append((lay, (a, c, b, c + 2 * HW) if d == "h" else (c, a, c + 2 * HW, b)))
                a, b = s, e
        out.append((lay, (a, c, b, c + 2 * HW) if d == "h" else (c, a, c + 2 * HW, b)))
    return list(dict.fromkeys((lay, tuple(round(v, 3) for v in r)) for lay, r in out))


# Settings a kind was routed with, where they differ from the defaults (the environment still wins). Pixel C: the
# first pass only has to get through (low keep-apart cost), the polishing pass then pulls the pairs apart.
KIND_SET = {"C": dict(COST_KEEP=1.0, POLISH=4, POLISH_MULT=10.0, BUDGET=150)} if KEEPC == "5" else {}


def kind_settings(kind):
    global COST_KEEP_SAME, POLISH, POLISH_MULT, BUDGET
    for k, v in KIND_SET.get(kind, {}).items():
        if k in os.environ:
            continue
        if k == "COST_KEEP":
            COST_KEEP_SAME = v
        elif k == "POLISH":
            POLISH = v
        elif k == "POLISH_MULT":
            POLISH_MULT = v
        elif k == "BUDGET":
            BUDGET = v


def run(kind, log=print, first=None, attempts=None):
    """routes one pixel kind. first: seed to start with (default: SEED from the environment, else SEEDS[kind]);
    attempts: how many seeds in a row to try"""
    t0 = time.time()
    kind_settings(kind)
    P = build(kind)
    rt = Router(P)
    bynet = {}
    for p in P["pins"]:
        bynet.setdefault(p.net, []).append(p)

    def hpwl(n):
        b = bbox([r for p in bynet[n] for r in p.rects])
        return (b[2] - b[0]) + (b[3] - b[1])
    need = [n for n in bynet if n not in RAIL and (len(bynet[n]) > 1 or n in rt.tapy or n in EVENTS)]
    # jobs: a signal net is one job; a power net is one job per ring (ring -> rail) and one per other pin
    # (pin -> rail or ring), so a power connection can be redone alone
    queue = []
    for n in RAIL:
        rings = [p for p in bynet.get(n, []) if p.name.startswith("ring_")]
        for p in rings:
            rt.add_job(f"{n}#{p.name}", n, [p], drop="taps")
            queue.append(f"{n}#{p.name}")
    # event spines on metal3 near the right edge of the column, across all 18 event tracks
    sx = {"ON": rt.xs[-3], "OFF": rt.xs[-10]}
    if kind == "C":                       # by distance, not by grid index (C's grid put the two spines 0.5 um apart)
        on = min(rt.xs, key=lambda x: abs(x - (rt.W - 0.4)))
        sx = {"ON": on, "OFF": min(rt.xs, key=lambda x: abs(x - (on - 0.8)))}
    for n in sorted(need, key=hpwl):
        spine = None
        if n in EVENTS:
            r = (sx[n] - VP, EVENT_Y[0] - VP, sx[n] + VP, EVENT_Y[-1] + VP)
            rt.g.paint(2, r, rt.nid[n])
            rt.spines[n] = [(2, r)]
            spine = {rt.node(2, sx[n], y): (0.0, [], []) for y in rt.ys if EVENT_Y[0] <= y <= EVENT_Y[-1]}
        rt.add_job(n, n, bynet[n], spine=spine)
        queue.append(n)
    for n in RAIL:
        rings = [p for p in bynet.get(n, []) if p.name.startswith("ring_")]
        for p in bynet.get(n, []):
            if p not in rings:
                rt.add_job(f"{n}#{p.name}", n, [p], drop=rings)
                queue.append(f"{n}#{p.name}")
    total = len(queue)
    log(f"{kind}: {len(P['pins'])} pins, {total} jobs, grid {rt.NX} x {rt.NY}, set-up {time.time() - t0:.0f} s")
    # Attempts. An attempt routes the jobs one after the other; a blocked job is routed on trial through the wiring
    # in its way, exactly those jobs are taken out and routed again, and the contested spots get more expensive.
    # Which of several displaced jobs goes back in first is drawn from a seeded random generator. Whether such a
    # sequence settles depends on that order, so an attempt that uses up its budget of exchanges is dropped and the
    # next seed starts from an empty pixel. The seed that worked is stored (SEEDS below, wiring_<kind>.json), so a
    # later run repeats the same wiring exactly.
    order = list(queue)
    nrip, dead = 0, []
    if first is None:
        first = int(os.environ.get("SEED", SEEDS.get(kind, 0)))
    attempts = int(os.environ.get("ATTEMPTS", 20)) if attempts is None else attempts
    for pas in range(attempts):
        seed = first + pas
        rng = random.Random(seed)
        for j in list(rt.wires):
            rt.unroute(j)
        rt.hist[:] = 0
        trouble = {j: 0 for j in order}
        queue = sorted(order, key=lambda j: -trouble[j])
        rips, dead, seen = {}, [], {}
        budget, used = BUDGET, 0
        for rnd in range(RETRY + 1):       # jobs that were given up get another go once the rest has settled
            while queue and used <= budget:
                n = queue.pop(0)
                ok, sh, vi, why = rt.route(n)
                if ok:
                    rt.commit(n, sh, vi)
                    continue
                rt.unroute(n)
                ok, sh, vi, why2 = rt.route(n, soft=True)
                if not ok:
                    dead.append(n)
                    trouble[n] += 8
                    log(f"  {n}: cannot be routed ({why}; trial: {why2})")
                    continue
                vic = rt.victims(n, sh, vi)
                key = (n, tuple(sorted(vic)))
                seen[key] = seen.get(key, 0) + 1
                rt.bump(rt.contested)
                if seen[key] > 6 or not vic:           # the same nets keep throwing each other out
                    dead.append(n)
                    trouble[n] += 8
                    for v in vic:
                        trouble[v] += 4
                    log(f"  {n}: gives up at {why} (in the way: {sorted(vic)})")
                    continue
                for v in vic:
                    rt.unroute(v)
                    rips[v] = rips.get(v, 0) + 1
                    trouble[v] += 1
                trouble[n] += 2
                nrip += 1
                used += 1
                ok2, sh2, vi2, why3 = rt.route(n)
                if ok2:
                    rt.commit(n, sh2, vi2)
                else:
                    rt.unroute(n)
                    dead.append(n)
                log(f"  {n}: blocked at {why}; took out {sorted(vic)}" + ("" if ok2 else f"; still blocked at {why3}"))
                queue = sorted(sorted(vic), key=lambda v: (-rips[v], rng.random())) + queue
            left = [j for j in order if j not in rt.wires]
            if not left or used > budget:
                break
            if rnd < RETRY:
                log(f"  round {rnd + 2}: {len(left)} left, trying them again")
                queue, seen, dead = list(left), {}, []
        left = [j for j in order if j not in rt.wires]
        log(f"  seed {seed}: {len(order) - len(left)} of {len(order)} jobs routed, {used} exchanges" + (f", {len(left)} left" if left else ""))
        dead = left
        if not left:
            polish(rt, order, log)
            break
    log(f"{kind}: {total - len(dead)} of {total} jobs routed with seed {seed} ({used} exchanges), {time.time() - t0:.0f} s in all, failed: {dead}")
    rt.stats = dict(jobs=total, seed=seed, rip_ups=used, grid=[rt.NX, rt.NY], keep_score=rt.keep_score())
    return P, rt, dead


def polish(rt, order, log=print):
    """after a complete wiring: every job of a net with keep-apart partners is taken out and routed again with the
    keep-apart cost multiplied (POLISH_MULT), everything else staying where it is; POLISH rounds. A job that finds no
    way like that goes back exactly as it was. The first pass has to trade distance against getting through at all;
    this one only moves what can move."""
    if not POLISH or not rt.enemy:
        return
    jobs = [j for j in order if rt.jobnet[j] in rt.enemy and j in rt.wires]
    log(f"  polish: {len(jobs)} jobs, keep-apart score {rt.keep_score():.2f}")
    for it in range(POLISH):
        moved = 0
        for j in jobs:
            old = (list(rt.wires[j]), list(rt.viasout.get(j, [])))
            rt.unroute(j)
            rt.keep_mult = POLISH_MULT
            ok, sh, vi, why = rt.route(j)
            rt.keep_mult = 1.0
            if ok:
                rt.commit(j, sh, vi)
                moved += (rt.wires[j], rt.viasout[j]) != old
            else:
                rt.unroute(j)
                rt.commit(j, old[0], old[1])
        log(f"  polish round {it + 1}: {moved} jobs changed, keep-apart score {rt.keep_score():.2f}")
        if not moved:
            break


def attempt(args):
    """one seed, for the parallel search: (seed, routed completely?, exchanges, keep-apart score, wire length)"""
    kind, seed = args
    P, rt, dead = run(kind, log=lambda s: None, first=seed, attempts=1)
    length = sum(max(r[2] - r[0], r[3] - r[1]) for sh in rt.wires.values() for _, r in sh)
    return seed, not dead, rt.stats["rip_ups"], rt.stats["keep_score"], round(length, 1)


def search(kind, n, log=print):
    """tries n seeds in parallel (JOBS processes) and returns the complete one with the lowest keep-apart score"""
    from concurrent.futures import ProcessPoolExecutor
    first = int(os.environ.get("SEED", 0))
    jobs = int(os.environ.get("JOBS", os.cpu_count() or 1))
    core()                                   # compile the search core once, before the workers start
    with ProcessPoolExecutor(jobs) as ex:
        res = list(ex.map(attempt, [(kind, first + i) for i in range(n)]))
    for seed, ok, used, score, length in res:
        log(f"  seed {seed}: {'complete' if ok else 'incomplete'}, {used} exchanges, keep-apart score {score:.2f}, wire {length} um")
    good = sorted((score, length, seed) for seed, ok, used, score, length in res if ok)
    if not good:
        return None
    log(f"  best: seed {good[0][2]}")
    return good[0][2]


# ------------------------------------------------------------------------------------------------ output
def rects_of(mask, x0, y0):
    """bool raster -> rectangles (um): runs per row merged over identical runs of the following rows"""
    out, open_ = [], {}
    ny = mask.shape[0]
    for j in range(ny + 1):
        runs = set()
        if j < ny:
            row = mask[j]
            if row.any():
                d = np.diff(np.concatenate(([0], row.view(np.int8), [0])))
                runs = set(zip(np.nonzero(d == 1)[0].tolist(), np.nonzero(d == -1)[0].tolist()))
        for run in list(open_):
            if run not in runs:
                out.append((x0 + run[0] * R, y0 + open_.pop(run) * R, x0 + run[1] * R, y0 + j * R))
        for run in runs:
            open_.setdefault(run, j)
    return [tuple(round(v, 3) for v in r) for r in out]


def wsum(a, lo, hi):
    """for every cell the number of set cells in the window [j+lo, j+hi) x [i+lo, i+hi) (clipped at the border)"""
    c = np.pad(a.astype(np.int32), ((1, 0), (1, 0))).cumsum(0).cumsum(1)
    ny, nx = a.shape
    J = np.arange(ny); I = np.arange(nx)
    a1, a2 = np.clip(J + lo, 0, ny), np.clip(J + hi, 0, ny)
    b1, b2 = np.clip(I + lo, 0, nx), np.clip(I + hi, 0, nx)
    return c[np.ix_(a2, b2)] - c[np.ix_(a1, b2)] - c[np.ix_(a2, b1)] + c[np.ix_(a1, b1)]


MINW = {0: 0.23, 1: 0.28, 2: 0.28}     # minimum width Metal1..3


def cells_of(mask):
    """bool raster -> rectangles in cells (j1, i1, j2, i2): runs per row merged over identical runs of the next rows"""
    out, open_ = [], {}
    ny = mask.shape[0]
    for j in range(ny + 1):
        runs = set()
        if j < ny:
            row = mask[j]
            if row.any():
                d = np.diff(np.concatenate(([0], row.view(np.int8), [0])))
                runs = set(zip(np.nonzero(d == 1)[0].tolist(), np.nonzero(d == -1)[0].tolist()))
        for run in list(open_):
            if run not in runs:
                out.append((open_.pop(run), run[0], j, run[1]))
        for run in runs:
            open_.setdefault(run, j)
    return out


def close_notches(rt, net):
    """Metal of one net must not come closer to itself than the spacing without touching (notch), and what is added
    to close such a gap must not be thinner than the minimum width. Raster morphology per layer: close the gaps
    (grow by half the spacing, shrink again), then thicken every part that no minimum-width square fits into; repeat
    until nothing changes. Added metal always keeps the spacing to the other nets. Shapes of the placement can sit
    half a raster cell off (0.005 um); a filling piece is therefore stretched by 0.005 um towards own metal, so that
    it really touches it."""
    g, nid = rt.g, rt.nid[net]
    add = []
    for lay in (0, 1, 2):
        own_all = g.netof[g.occ[lay]] == nid
        if not own_all.any():
            continue
        jj, ii = np.nonzero(own_all)
        k = int(round(SP[lay] / R)) // 2                 # gaps below the spacing get closed
        wmin = int(round(MINW[lay] / R))
        mrg = 3 * wmin
        j1, j2, i1, i2 = max(0, jj.min() - mrg), min(g.ny, jj.max() + mrg + 1), max(0, ii.min() - mrg), min(g.nx, ii.max() + mrg + 1)
        own = own_all[j1:j2, i1:i2]
        foreign = (g.occ[lay][j1:j2, i1:i2] != 0) & ~own
        ks = int(math.ceil(SP[lay] / R - 1e-6))
        free = wsum(foreign, -ks, ks + 1) == 0          # cells that keep the spacing to every other net
        G = own.copy()
        for _ in range(6):
            grown = wsum(G, -k, k + 1) > 0
            closed = wsum(~grown, -k, k + 1) == 0       # erosion of the grown shape
            G2 = G | (closed & free)
            fits = wsum(~G2, 0, wmin) == 0              # lower-left corners of the minimum-width squares inside the metal
            narrow = G2 & ~(wsum(fits, -wmin + 1, 1) > 0) & ~own
            if narrow.any():
                G2 |= (wsum(narrow, -k, k + 1) > 0) & free
            if (G2 == G).all():
                break
            G = G2
        fill = G & ~own
        if not fill.any():
            continue
        ny, nx = own.shape
        for a1, b1, a2, b2 in cells_of(fill):
            e = 0.005
            x1, y1, x2, y2 = g.x0 + (i1 + b1) * R, g.y0 + (j1 + a1) * R, g.x0 + (i1 + b2) * R, g.y0 + (j1 + a2) * R
            if b1 > 0 and own[a1:a2, b1 - 1].any(): x1 -= e
            if b2 < nx and own[a1:a2, b2].any(): x2 += e
            if a1 > 0 and own[a1 - 1, b1:b2].any(): y1 -= e
            if a2 < ny and own[a2, b1:b2].any(): y2 += e
            r = (round(x1, 3), round(y1, 3), round(x2, 3), round(y2, 3))
            add.append((lay, r))
        for lay_, r in add:
            if lay_ == lay:
                g.paint(lay, r, nid)
    return add


LNAME = {0: "metal1", 1: "metal2", 2: "metal3", 3: "metal4"}
# Same-net corner gaps that close_notches() does not see (diagonal), found by check_pixel.py: kind -> [(layer, rect, net)]
# For the wiring of C made with KEEPC=5 (seed 0): two Metal2 steps of VSS between a via pad and a notch fill (one block over both), and the balancing stub: a
# finger of AZi beside the amplifier input X. The auto-zero lines switch after the reset switch has opened, so what
# they couple into X stays there as charge; AZB (rising) had 0.39 fF to X against 0.23 fF from AZ and AZi (falling),
# and the pixel fired at every enable. The stub adds about 0.25 fF on the falling side (0.1 fF per um of its length).
PATCH = {"5": {"C": [(1, (0.91, 38.11, 1.57, 39.1), "VSS"),
                     (1, (17.65, 38.97, 20.23, 39.25), "AZi"), (1, (18.88, 39.25, 19.16, 39.96), "AZi")]},
         "0": {"C": [(1, (9.91, 24.52, 10.81, 25.29), "VDB")]}}.get(KEEPC, {})     # "0": first wiring of C, two VDB pads 0.14 um apart on the diagonal


def write_wiring(P, rt, kind, dead=()):
    cell = P["cell"]
    name = "W_" + cell
    layers = {k: [] for k in ("metal1", "metal2", "metal3", "metal4", "via1", "via2", "via3")}
    lab = []
    nfill = 0
    bynet_w, bynet_v = {}, {}
    for job, sh in rt.wires.items():
        bynet_w.setdefault(rt.jobnet[job], []).extend(sh)
        bynet_v.setdefault(rt.jobnet[job], []).extend(rt.viasout.get(job, []))
    shapes_out = {}
    for net in sorted(set(bynet_w) | set(rt.spines)):
        sh = list(bynet_w.get(net, [])) + rt.spines.get(net, [])
        fill = close_notches(rt, net)
        nfill += len(fill)
        sh += [(lay_, r_) for lay_, r_, n_ in PATCH.get(kind, []) if n_ == net]
        if net in RAIL:                     # the power rail of the row bus, so the pixel is complete by itself
            sh.append((3, (0.0, RAIL[net][0], P["W"], RAIL[net][1])))
        shapes_out[net] = [[lay] + [round(v, 3) for v in r] for lay, r in sh + fill]
        for lay, r in sh + fill:
            layers[LNAME[lay]].append(tuple(mag(v) for v in r))
        for v, x, y in sorted(set(bynet_v.get(net, []))):
            d = VIA_DRAWN[v] / 2
            layers[f"via{v}"].append(tuple(mag(t) for t in (x - d, y - d, x + d, y + d)))
        # one label per net: on a metal4 tap if it has one, else on its first wire
        taps = sorted({(x, y) for v, x, y in bynet_v.get(net, []) if v == 3})
        lname = net.replace(".", "_")
        if taps:
            x, y = taps[0]
            lab.append(f"flabel metal4 s {mag(x - VP)} {mag(y - VP)} {mag(x + VP)} {mag(y + VP)} 0 FreeSans 40 0 0 0 {lname}")
        elif sh:
            lay, r = next(((l, r) for l, r in sh if l in (1, 2)), sh[0])
            lab.append(f"flabel {LNAME[lay]} s {mag(r[0])} {mag(r[1])} {mag(r[2])} {mag(r[3])} 0 FreeSans 40 0 0 0 {lname}")
    body = []
    for k, rs in layers.items():
        if rs:
            body.append(f"<< {k} >>")
            body += [f"rect {a} {b} {c} {d}" for a, b, c, d in sorted(set(rs))]
    if lab:
        body.append("<< labels >>")
        body += lab
    body.append("<< end >>")
    stamp = 1700000000 + zlib.crc32("\n".join(body).encode()) % 90000000
    open(os.path.join(HERE, name + ".mag"), "w").write("\n".join(["magic", "tech gf180mcuD", "magscale 1 10", f"timestamp {stamp}"] + body) + "\n")
    taps = {net: sorted({(x, y) for v, x, y in vs if v == 3}) for net, vs in bynet_v.items()}
    # where every pin is, for the checks: one point inside each pin shape (cap plates, diode, transistor pads)
    pins = {p.name: dict(net=p.net, at=[round((p.rects[0][0] + p.rects[0][2]) / 2, 3), round((p.rects[0][1] + p.rects[0][3]) / 2, 3)],
                         layer="metal2" if p.access == "touch" else "metal1") for p in P["pins"]}
    info = dict(cell=cell, wiring=name, placement_stamp=G.stamp_of(cell), width=P["W"], taps={n: t for n, t in taps.items() if t},
                spines={n: [list(r) for _, r in s] for n, s in rt.spines.items()},
                nets=sorted(bynet_w), failed=list(dead), notch_fills=nfill, stats=getattr(rt, "stats", {}),
                wire_um={n: round(sum(max(r[2] - r[0], r[3] - r[1]) for _, r in sh), 2) for n, sh in bynet_w.items()},
                vias={n: len(set(v)) for n, v in bynet_v.items()}, pins=pins, shapes=shapes_out,
                via_list={n: [list(t) for t in sorted(set(v))] for n, v in bynet_v.items()})
    json.dump(info, open(os.path.join(HERE, f"wiring_{kind}.json"), "w"), indent=1)
    return name


if __name__ == "__main__":
    # python3 route_pixel.py A              route with the stored seed (and the following ones if it does not settle)
    # python3 route_pixel.py A --search 10  try 10 seeds in parallel, keep the complete one with the best keep-apart score
    kind = sys.argv[1] if len(sys.argv) > 1 else "A"
    if "--search" in sys.argv:
        best = search(kind, int(sys.argv[sys.argv.index("--search") + 1]))
        if best is None:
            sys.exit("no seed gave a complete wiring")
        P, rt, dead = run(kind, first=best, attempts=1)
    else:
        P, rt, dead = run(kind)
    write_wiring(P, rt, kind, dead)
    sys.exit(1 if dead else 0)
