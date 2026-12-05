#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Vorctis Digital. Research and educational use; not a product.
"""
gen_tile.py -- placement-only Magic layout of the DAVIS Tiny Tapeout tile (GF180, gf180mcuD).

    make gen        (= python3 gen_tile.py, in the mag/ folder, PDK_ROOT and PDK set: sak-pdk gf180mcuD)

Floorplan revision 4 (compact pixels): three interleaved 3x3 lattices (A standard DAVIS, B classic DVS,
C high-sensitivity DAVIS). Vertical pitch 82.32 um = the period of the Tiny Tapeout Metal5 power grid; sideways the
pixels follow each other 3 um apart, which gives a 69.9 um pitch (SQUARE=1 restores 82.32 um both ways).
Every pixel is a vertical column, only as wide as its transistors and capacitors need:

        amplifier capacitors          (MOM, Metal1-4)
        transistors                   (NMOS group and PMOS group side by side in the middle; under the Metal5 stripes)
        photoreceptor capacitors
        photodiode                    (centred in the open window between the Metal5 stripes)

Transistors of the same size that have a source or drain net in common are drawn as one multi-gate device with
shared source/drain regions (SHARE=0 draws them separately). Environment switches, all optional:
SHARE, ROTATE, COMPACT, SPREAD, SQUARE (see their definitions below).

Nothing is connected: this stage only places every element of the schematic inside the tile.

What the script does
  1. reads the device list from the schematic netlist (../ver/lib/cells_xschem.spice) -- nothing is typed in here
  2. draws every unique transistor once with the PDK device generator (cells D_n_* / D_p_*)
  3. writes the photodiode (D_pd_8x8) and the MOM finger capacitors (D_mom_*) directly
  4. writes one column cell per pixel type (PIX_A_davis, PIX_B_dvs, PIX_C_hs) and the periphery blocks (B_*)
  5. writes the tile tt_um_singulardroid_davis.mag = Tiny Tapeout template (pins, boundary, power stripes)
     + 27 pixel columns + periphery blocks + comment-layer markers (Metal5 stripes, reserved areas)
  6. writes placement.json (every placed rectangle, in um) for check_tile.py and for drawings

Units: all .mag files written here use magscale 1 10 (1 file unit = 0.005 um = the GF180 manufacturing grid).
"""
import json, math, os, random, re, subprocess, sys, zlib
from collections import Counter

TOP = "tt_um_singulardroid_davis"
TEMPLATE_CELL = "T_template"
TEMPLATE_DEF = "tt_analog_1x2.def"
NETLIST = os.environ.get("NETLIST", "../ver/lib/cells_xschem.spice")
U = 200          # file units per um
MAGIC = os.environ.get("MAGIC", "magic")
PDK_ROOT = os.environ.get("PDK_ROOT", "/foss/pdks")
PDK = os.environ.get("PDK", "gf180mcuD")
RC = f"{PDK_ROOT}/{PDK}/libs.tech/magic/{PDK}.magicrc"
PORTS = {}

# ---------------------------------------------------------------------------- floorplan (um, tile coordinates, y up)
TILE_W, TILE_H = 346.64, 325.36                 # tt_analog_1x2.def DIEAREA
PITCH = 82.32                                   # Metal5 grid period = lattice pitch
# Tiny Tapeout Metal5 power grid (tt-multiplexer, branch dev-gf180mcuD, ol2/tt_top/build.py + pdn.tcl):
# three horizontal stripes per period (vdpwr, vgnd, vapwr), 14.50 wide, 1.10 apart; middle stripe centred at
# y = 39.20 + k * 82.32 in tile coordinates. Not part of this layout -- drawn on the comment layer only.
M5_W, M5_S, M5_C0 = 14.50, 1.10, 39.20
BAND_C = [M5_C0 + k * PITCH for k in range(4)]
BAND_H = 1.5 * M5_W + M5_S                      # half height of a three-stripe band: 22.85
BANDS = [(c - BAND_H, c + BAND_H) for c in BAND_C]
STRIPES = [(c + d - M5_W / 2, c + d + M5_W / 2, net) for c in BAND_C
           for d, net in ((-(M5_W + M5_S), "vdpwr"), (0.0, "vgnd"), (M5_W + M5_S, "vapwr"))]
WC = [(BANDS[i][1] + BANDS[i + 1][0]) / 2 for i in range(3)]        # window centres: 80.36, 162.68, 245.00
HW = PITCH / 2 - BAND_H                         # half window: 18.31

X0 = 8.0                                        # first cell, right of the TT Metal4 power stripes (x 1..6)
COLGAP = 1.4                                    # between columns (n-well of one to the p+ ring of the next)
COLX = {"A": 0.0, "B": 24.0, "C": 48.0}         # column origin inside the 82.32 um cell
COLW = {"A": 24.0 - COLGAP, "B": 24.0 - COLGAP, "C": PITCH - 48.0 - COLGAP}     # 22.6, 22.6, 32.92
PIXEL = {"A": ("davis_pixel_v2", "PIX_A_davis", "xa"), "B": ("dvs_pixel", "PIX_B_dvs", "xb"),
         "C": ("hs_pixel", "PIX_C_hs", "xc")}   # schematic subcircuit, layout cell, instance prefix
SINK = "emu_sink"                               # per-pixel emulator sink (top-level xe* in the schematic) lives in the column
PD_W = 8.0                                      # photodiode n-well 8 x 8 um
CG = 0.6                                        # capacitor to capacitor
SMALL_H = 3.4                                   # lowest sensible height of a small finger capacitor
MIN_CAP_H = 2.0                                 # four fingers across (1.96 um): the smallest capacitor drawn
PRC = ("Cg", "Cc")                              # photoreceptor capacitors: between the diode and the transistors
MOS_CAPS = {"Cs": ("n", 2.0, 2.0)}              # 16 fF storage capacitor drawn as an NMOS 2/2 (gate capacitor)
Y_TR = HW + 0.29                                # transistors start just under the stripe edge: +18.60 from the window centre
H_TR = 28.0                                     # height reserved for the transistors (= Metal4 row-bus band, added when routing)
Y_AMP = Y_TR + H_TR + 1.5                       # amplifier capacitors start: +48.10
WELL_SP = 1.4                                   # NMOS p+ ring to PMOS n-well
COMPACT = os.environ.get("COMPACT", "1") == "1" # 1: each column only as wide as its transistors and capacitors need
GROUP_SP = WELL_SP                              # compact columns: space between the NMOS and the PMOS group
SPREAD = os.environ.get("SPREAD", "0") == "1"   # compact columns: 1 shares the free width of the cell equally between the pixels
PIX_GAP = 3.0                                   # compact columns: space between neighbouring pixels (rules need 1.4)
SQUARE = os.environ.get("SQUARE", "0") == "1"   # 1: sideways pitch = the 82.32 um vertical pitch (square lattices; the rest of the
                                                # cell width stays free after pixel C). 0: cells follow each other PIX_GAP apart,
                                                # so the sideways pitch is shorter than the vertical one
PITCH_X = PITCH                                 # sideways pitch; recomputed in main() when SQUARE is off
CAP_PD_GAP = 3.0                                # compact columns: amplifier capacitors stay this far below the next row's diode

# periphery: (schematic subcircuit, layout cell, top instance, x, y, arrangement, limit in um)
#   stack = NMOS cluster below the PMOS cluster, at most `limit` wide;  side = NMOS left of PMOS, at most `limit` tall
PERIPH = [
    ("amux32",     "B_amux32",     "xmux",    8.0,   8.0, "stack", 190.0),   # split into parts: 2 rows
    ("biasgen",    "B_biasgen",    "xbias", 205.0,   4.0, "side",  27.4),
    ("obuf",       "B_obuf",       "xbuf",  262.0,   4.0, "side",  17.4),
    ("emu_mirror", "B_emu_mirror", "xemu",  303.0,   4.0, "side",  12.0),
    ("osel8",      "B_osel8",      "xsel",  244.0, 271.0, "stack", 52.0),   # x follows the trunk (main)
]
SEL_LANE = 24.0    # free lane between the trunk and the output selector: the 54 event lines run down / up in it
TIELO = ("tielo", "B_tielo", 322.3)             # 16 tie-low cells under the uio_out / uio_oe pins; top edge at y = 322.3
RESERVED = [                                    # empty areas kept for later blocks (comment layer only)
    ("FREE_AREA", 273.0, 62.0, 344.6, 268.0),
    ("C_DIVIDERS_RESERVED", 180.0, 4.0, 200.0, 16.0),
    ("TRUNK_M3", 224.0, 30.0, 242.0, 312.0),
    ("EVENT_LANES_M3", 244.0, 110.0, 270.4, 271.0),
]

# ---------------------------------------------------------------------------- cluster geometry (um)
RING_T = 0.44      # tap ring width
RING_GAP = 0.6     # devices to ring
WELL_MARGIN = 0.6  # n-well beyond the PMOS ring
DGAP = 0.52        # device to device in a row: keeps the N+ implants of neighbours 0.44 um apart (0.4 needed, rule NP.2),
                   # so Magic does not bridge them with slivers narrower than NP.1 allows
RGAP = 0.5         # row to row
MAX_NF = 10        # more parallel devices than this are split into several multi-finger devices


def f(x):
    return ("%g" % x).replace(".", "p")


def um(x):
    return int(round(x * U))


def grid(x):
    return round(x / 0.005) * 0.005


def devname(kind, w, l, nf):
    """cell name of a transistor of nf gates; the cell is drawn on first use"""
    name = f"D_{kind}_{f(w)}_{f(l)}_m{nf}_g0"
    mkdev(name, kind, w, l, nf)
    return name


# ---------------------------------------------------------------------------- schematic netlist
def read_netlist(path):
    """returns {subckt: [element lines]} with continuation lines joined"""
    lines = []
    for raw in open(path):
        s = raw.rstrip("\n")
        if s.startswith("+") and lines:
            lines[-1] += " " + s[1:]
        else:
            lines.append(s)
    subs, cur = {}, None
    for s in lines:
        t = s.split()
        if not t or s.startswith("*"):
            continue
        if t[0].lower() == ".subckt":
            cur = t[1]
            subs[cur] = []
        elif t[0].lower().startswith(".ends"):
            cur = None
        elif cur is not None:
            subs[cur].append(s)
    return subs


def spice_val(x):
    m = re.match(r"([0-9.eE+-]+?)([a-zA-Z]*)$", x)
    return float(m.group(1)) * {"": 1, "u": 1e-6, "f": 1e-15, "p": 1e-12, "n": 1e-9, "m": 1e-3}[m.group(2).lower()]


def flatten(subs, name, pre=""):
    """flat element lists of a subcircuit: transistors (inst, kind, W um, L um, fingers), caps (inst, fF), diodes (inst)"""
    devs, caps, dio = [], [], []
    for s in subs[name]:
        t = s.split()
        c = t[0][0].upper()
        if c == "X":
            i = next((j for j, x in enumerate(t) if "=" in x), len(t))
            model = t[i - 1]
            if model in ("nfet_03v3", "pfet_03v3"):
                par = dict(x.split("=", 1) for x in t[i:] if "=" in x)
                par = {k.lower(): v for k, v in par.items()}
                devs.append((pre + t[0][1:], model[0], round(spice_val(par["w"]) * 1e6, 3), round(spice_val(par["l"]) * 1e6, 3),
                             int(par.get("m", 1)) * int(par.get("nf", 1))))
            elif model in subs:
                d, c2, di = flatten(subs, model, pre + t[0] + "_")
                devs += d; caps += c2; dio += di
            else:
                sys.exit(f"unknown model {model} in {name}: {s}")
        elif c == "C":
            caps.append((pre + t[0], round(spice_val(t[3]) * 1e15, 3)))
        elif c == "D":
            dio.append(pre + t[0])
        else:
            sys.exit(f"unhandled element in {name}: {s}")
    return devs, caps, dio


def read_ports(path):
    """{subckt: [port names]} (continuation lines joined)"""
    ports, last = {}, None
    for raw in open(path):
        t = raw.split()
        if t and t[0].lower() == ".subckt":
            last = t[1]; ports[last] = t[2:]
        elif t and t[0] == "+" and last:
            ports[last] += t[1:]
        elif raw.startswith("+") and last:
            ports[last] += raw[1:].split()
        else:
            last = None
    return ports


def flatten_nets(subs, ports, name, pre="", path="", netmap=None, leaf=None):
    """{instance name as in flatten(): (drain net, source net, parent path, subcircuit the device is drawn in)}"""
    netmap = netmap or {}
    out = {}
    for s in subs[name]:
        t = s.split()
        if t[0][0].upper() != "X":
            continue
        i = next((j for j, x in enumerate(t) if "=" in x), len(t))
        model, nets = t[i - 1], [netmap.get(n, path + n) for n in t[1:i - 1]]
        if model in ("nfet_03v3", "pfet_03v3"):
            out[pre + t[0][1:]] = (nets[0], nets[2], path, name)
        else:
            out.update(flatten_nets(subs, ports, model, pre + t[0] + "_", path + t[0] + ".", dict(zip(ports[model], nets)), model))
    return out


# ---------------------------------------------------------------------------- shared source / drain
SHARE = os.environ.get("SHARE", "1") == "1"     # SHARE=0 draws every transistor on its own, as in the first placement
LOGIC_CELLS = ("inv", "nor2", "tgate")          # their transistors may be chained across instances
NO_SHARE = ("Mdp", "Mdn", "Mr", "Mac", "Mrst", "Mtx", "Msfa", "Msel", "Mcol")   # amplifier and frame-readout transistors of the pixels


def euler_trails(edges):
    """edges: [(net a, net b, label)] -> fewest trails [(label, from, to), ...] that use every edge once"""
    deg = Counter()
    for a, b, _ in edges:
        deg[a] += 1; deg[b] += 1
    odd = sorted(v for v, d in deg.items() if d % 2)
    alle = list(edges) + [(odd[i], odd[i + 1], None) for i in range(0, len(odd), 2)]
    adj = {}
    for i, (a, b, _) in enumerate(alle):
        adj.setdefault(a, []).append((i, b)); adj.setdefault(b, []).append((i, a))
    used, trails = [False] * len(alle), []
    for start in sorted(adj):
        if all(used[i] for i, _ in adj[start]):
            continue
        stack, path = [(start, None)], []
        while stack:
            v, e = stack[-1]
            while adj[v] and used[adj[v][-1][0]]:
                adj[v].pop()
            if adj[v]:
                i, w = adj[v].pop(); used[i] = True
                stack.append((w, (i, v, w)))
            else:
                stack.pop()
                if e is not None:
                    path.append(e)
        path.reverse()
        k = next((j for j, (i, a, b) in enumerate(path) if alle[i][2] is None), None)
        if k is not None:
            path = path[k + 1:] + path[:k + 1]
        cur = []
        for i, a, b in path:
            if alle[i][2] is None:
                if cur:
                    trails.append(cur)
                cur = []
            else:
                cur.append((alle[i][2], a, b))
        if cur:
            trails.append(cur)
    for tr in trails:
        assert all(tr[j][2] == tr[j + 1][1] for j in range(len(tr) - 1)), "broken chain"
    return trails


def share_diffusion(devs, nets, whole_block=False):
    """Chains transistors of the same type, width and length that have a source/drain net in common, so that they
    are drawn as one multi-gate device with shared source/drain regions. Inside a pixel only transistors of the same
    function are chained (same parent block, or logic cells); a periphery block is chained as a whole.
    devs: (inst, kind, w, l, fingers). Returns the same list with chains replacing their members, and
    {chain inst: [(transistor, left net, right net), ...]}."""
    if not SHARE:
        return devs, {}
    pools, keep = {}, []
    for d in devs:
        inst, kind, w, l, nf = d
        if nf != 1 or inst not in nets or (not whole_block and inst.split("_")[-1] in NO_SHARE):
            keep.append(d); continue
        dn, sn, parent, leaf = nets[inst]
        pool = "*" if whole_block or leaf in LOGIC_CELLS else parent
        pools.setdefault((pool, kind, w, l), []).append((dn, sn, inst))
    out, chains = list(keep), {}
    for (pool, kind, w, l), edges in pools.items():
        for tr in euler_trails(edges):
            for c in range(0, len(tr), MAX_NF):
                part = tr[c:c + MAX_NF]
                if len(part) == 1:
                    out.append((part[0][0], kind, w, l, 1)); continue
                name = "__".join(p[0] for p in part) if len(part) <= 3 else f"{part[0][0]}__to__{part[-1][0]}"
                out.append((name, kind, w, l, len(part)))
                chains[name] = [list(p) for p in part]
    order = {d[0]: i for i, d in enumerate(devs)}
    out.sort(key=lambda d: order.get(d[0], order.get(chains[d[0]][0][0], 0) if d[0] in chains else 0))
    return out, chains


def split_fingers(devs):
    """(inst, kind, w, l, fingers) -> same, with devices of more than MAX_NF fingers split into equal parts"""
    out = []
    for inst, kind, w, l, nf in devs:
        parts = -(-nf // MAX_NF)
        if parts == 1:
            out.append((inst, kind, w, l, nf))
            continue
        base, extra = divmod(nf, parts)
        for i in range(parts):
            out.append((f"{inst}_{chr(97 + i)}", kind, w, l, base + (1 if i < extra else 0)))
    return out


# ---------------------------------------------------------------------------- .mag I/O
def read_mag(path):
    """returns (scale_num, scale_den, layers{name: [rects]}, uses[(cell, inst, transform, box)], labels, props)"""
    layers, uses, labels, props = {}, [], [], []
    sn, sd, cur = 1, 1, None
    lines = open(path).read().split("\n")
    i = 0
    while i < len(lines):
        s = lines[i].strip()
        if s.startswith("magscale"):
            sn, sd = int(s.split()[1]), int(s.split()[2])
        elif s.startswith("<<"):
            cur = s.strip("<> ").strip()
        elif s.startswith("rect") and cur not in ("labels", "properties", "end"):
            layers.setdefault(cur, []).append(tuple(map(int, s.split()[1:5])))
        elif s.startswith("use "):
            p = s.split()
            tr = box = None
            j = i + 1
            while j < len(lines) and not lines[j].startswith("use ") and not lines[j].startswith("<<"):
                t = lines[j].strip()
                if t.startswith("transform"):
                    tr = list(map(int, t.split()[1:7]))
                if t.startswith("box"):
                    box = list(map(int, t.split()[1:5]))
                j += 1
            uses.append((p[1], p[2], tr, box))
            i = j
            continue
        elif cur == "labels" and s:
            labels.append(s)
        elif cur == "properties" and s:
            props.append(s)
        i += 1
    return sn, sd, layers, uses, labels, props


_BB = {}


def bbox_of(cell):
    """bbox of a cell in our file units (own rects and placed uses), excluding error/check layers"""
    if cell in _BB:
        return _BB[cell]
    sn, sd, layers, uses, labels, props = read_mag(cell + ".mag")
    xs, ys = [], []
    for lay, rects in layers.items():
        if lay in ("checkpaint", "error_p", "error_s", "error_ps", "comment"):
            continue
        for (x1, y1, x2, y2) in rects:
            xs += [x1, x2]; ys += [y1, y2]
    for (c, inst, tr, box) in uses:
        if box and tr:
            a, b, c0, d, e, g = tr
            for x in (box[0], box[2]):
                for y in (box[1], box[3]):
                    xs.append(a * x + b * y + c0); ys.append(d * x + e * y + g)
    k = U / (sd * 20)     # file units are 'sd' per lambda (lambda = 0.05 um) -> U per um
    _BB[cell] = tuple(int(round(v * k)) for v in (min(xs), min(ys), max(xs), max(ys))) if xs else (0, 0, 0, 0)
    return _BB[cell]


def size_of(cell):
    b = bbox_of(cell)
    return (b[2] - b[0]) / U, (b[3] - b[1]) / U


_PB = {}
PBOX_PAD = 0.12    # um round a transistor's own shapes; its private well is ignored because the group shares one well


def pbox(cell):
    """placement box of a transistor cell in file units: everything except the well layers, plus PBOX_PAD"""
    if cell not in _PB:
        sn, sd, layers, uses, labels, props = read_mag(cell + ".mag")
        assert (sn, sd) == (1, 10)
        xs, ys = [], []
        for lay, rects in layers.items():
            if lay in ("checkpaint", "nwell", "pwell", "error_p", "error_s", "error_ps"):
                continue
            for r in rects:
                xs += [r[0], r[2]]; ys += [r[1], r[3]]
        p = um(PBOX_PAD)
        _PB[cell] = (min(xs) - p, min(ys) - p, max(xs) + p, max(ys) + p)
    return _PB[cell]


def stamp_of(cell):
    for s in open(cell + ".mag"):
        if s.startswith("timestamp"):
            return int(s.split()[1])
    return 0


def write_mag(name, layers=None, uses=None, labels=None, props=None):
    """uses: (cell, inst, x, y[, turned]) in file units = position of the child's origin. The timestamp is derived from the
    content, so regenerating an unchanged cell rewrites an identical file."""
    body = []
    for lay, rects in (layers or {}).items():
        if not rects:
            continue
        body.append(f"<< {lay} >>")
        for r in rects:
            body.append("rect %d %d %d %d" % tuple(r))
    for u in (uses or []):
        cell, inst, x, y = u[:4]
        body.append(f"use {cell}  {inst}")
        body.append(f"timestamp {stamp_of(cell)}")
        body.append(f"transform 0 -1 {x} 1 0 {y}" if len(u) > 4 and u[4] else f"transform 1 0 {x} 0 1 {y}")   # u[4]: turned 90 degrees
        body.append("box %d %d %d %d" % bbox_of(cell))
    if labels:
        body.append("<< labels >>")
        body += labels
    if props:
        body.append("<< properties >>")
        body += props
    body.append("<< end >>")
    stamp = 1700000000 + zlib.crc32("\n".join(body).encode()) % 90000000
    open(name + ".mag", "w").write("\n".join(["magic", f"tech {PDK}", "magscale 1 10", f"timestamp {stamp}"] + body) + "\n")
    _BB.pop(name, None)


def label(layer, x1, y1, x2, y2, text, size=60):
    return [f"flabel {layer} s {x1} {y1} {x2} {y2} 0 FreeSans {size} 0 0 0 {text}"]


# ---------------------------------------------------------------------------- Magic batch runs
def magic_run(tcl, *args):
    r = subprocess.run([MAGIC, "-dnull", "-noconsole", "-rcfile", RC, tcl, *args], stdin=subprocess.DEVNULL,
                       capture_output=True, text=True, timeout=600)
    return r.stdout + r.stderr


def mkdev(name, kind, w, l, nf):
    """one transistor (nf fingers of width w), without its own guard ring, from the PDK device generator.
    Gate contacts are placed 0.34 um from the gate (PDK default 0.28) so that short-L devices pass M1.2a."""
    if os.path.exists(name + ".mag"):
        return
    draw = {"n": "nfet_03v3", "p": "pfet_03v3"}[kind]
    tcl = f"""load {name} -silent
openwindow {name}
tool box
box 0 0 0 0
set p [gf180mcu::{draw}_defaults]
dict set p w {w:g}
dict set p l {l:g}
dict set p nf {nf}
dict set p m 1
dict set p gate_to_polycont 0.34
dict set p guard 0
gf180mcu::{draw}_draw $p
save {name}
quit -noprompt
"""
    open("_mkdev.tcl", "w").write(tcl)
    log = magic_run("_mkdev.tcl")
    os.remove("_mkdev.tcl")
    if not os.path.exists(name + ".mag"):
        print(log)
        sys.exit(f"device generation failed: {name}")
    npad = landing_pads(name)
    print("  device %-24s %6.2f x %6.2f um%s" % ((name,) + size_of(name) + (f"  (+{npad} Metal1 landing pads)" if npad else "",)))


M1_MIN_AREA = 0.15      # um2; rule M1.3 asks for 0.1444


def landing_pads(name):
    """The contact pads of short or narrow transistors are smaller than the Metal1 minimum area (M1.3) until a wire
    lands on them. Enlarge every such pad to M1_MIN_AREA. Single transistors: gate pads are widened symmetrically,
    source/drain pads away from the gate. Multi-gate devices: gate pads are widened as far as the neighbouring gate
    allows and then lengthened away from the device; source/drain pads are widened symmetrically.
    Returns the number of pads enlarged."""
    sn, sd, layers, uses, labels, props = read_mag(name + ".mag")
    assert (sn, sd) == (1, 10), "device cell not at magscale 1 10"
    rects = [(r, lay) for lay in ("metal1", "polycontact", "ndiffc", "pdiffc") for r in layers.get(lay, [])]
    comp = list(range(len(rects)))

    def find(i):
        while comp[i] != i:
            i = comp[i]
        return i
    for i, (a, _) in enumerate(rects):
        for j in range(i):
            b = rects[j][0]
            if a[0] <= b[2] and b[0] <= a[2] and a[1] <= b[3] and b[1] <= a[3]:
                comp[find(i)] = find(j)
    groups = {}
    for i in range(len(rects)):
        groups.setdefault(find(i), []).append(rects[i])
    pads = []
    for g in groups.values():
        pads.append((min(r[0] for r, _ in g), min(r[1] for r, _ in g), max(r[2] for r, _ in g), max(r[3] for r, _ in g),
                     any(lay == "polycontact" for _, lay in g)))
    need_area = int(M1_MIN_AREA * U * U)
    sp = int(round(0.24 * U))                           # Metal1 spacing kept between pads (rule: 0.23)
    multi = sum(1 for p in pads if p[4] and p[1] > 0) > 1
    add, n = [], 0
    for (x1, y1, x2, y2, gate) in pads:
        if (x2 - x1) * (y2 - y1) >= need_area:
            continue
        n += 1
        cx = (x1 + x2) // 2
        need = -(-need_area // (y2 - y1))               # width that reaches the area at the present height
        if not multi:
            if gate:
                half = -(-need // 2)
                add += [(cx - half, y1, x1, y2), (x2, y1, cx + half, y2)]
            elif x1 + x2 < 0:
                add.append((x2 - need, y1, x1, y2))
            else:
                add.append((x2, y1, x1 + need, y2))
            continue
        same = [abs((p[0] + p[2]) // 2 - cx) for p in pads if p[4] == gate and p[1] < y2 and y1 < p[3] and (p[0], p[1]) != (x1, y1)]
        room = (min(same) - sp) if same else need       # widest pad the neighbour allows
        half = min(-(-need // 2), room // 2)
        nx1, nx2 = min(cx - half, x1), max(cx + half, x2)
        add += [(nx1, y1, x1, y2), (x2, y1, nx2, y2)]
        h = -(-need_area // (nx2 - nx1))
        if h > y2 - y1:                                 # still too small: lengthen away from the device
            if not gate:
                sys.exit(f"{name}: source/drain pad cannot reach the Metal1 minimum area")
            add.append((nx1, y2, nx2, y1 + h) if y1 > 0 else (nx1, y2 - h, nx2, y1))
    add = [r for r in add if r[2] > r[0] and r[3] > r[1]]
    if add:
        lines = open(name + ".mag").read().split("\n")
        i = lines.index("<< metal1 >>") + 1
        lines[i:i] = ["rect %d %d %d %d" % r for r in add]
        open(name + ".mag", "w").write("\n".join(lines))
        _BB.pop(name, None)
        _PB.pop(name, None)
    return n


def mktemplate():
    """Tiny Tapeout template cell (pins, boundary, Metal4 power stripes) from the DEF, via tcl/tt-analog-draw.tcl"""
    if os.path.exists(TEMPLATE_CELL + ".mag"):
        os.remove(TEMPLATE_CELL + ".mag")
    log = magic_run("tcl/tt-analog-draw.tcl", TEMPLATE_DEF, TEMPLATE_CELL)
    if not os.path.exists(TEMPLATE_CELL + ".mag"):
        print(log)
        sys.exit("template generation failed")


# ---------------------------------------------------------------------------- hand-drawn cells
def mkpd(name, w, h):
    """n-well / p-substrate photodiode: n-well w x h um, n+ contact strip inside along the top (K),
    p+ substrate ring outside (A). Contacts carry 0.07 um diffusion and 0.06 um metal1 surround."""
    r, t, e, em = 1.0, 0.5, 0.07, 0.06
    kx1, ky1, kx2, ky2 = 0.6, h - 1.0, w - 0.6, h - 0.5
    layers = {
        "nwell": [(0, 0, um(w), um(h))],
        "nsubdiff": [(um(kx1 - e), um(ky1 - e), um(kx2 + e), um(ky2 + e))],
        "nsubdiffcont": [(um(kx1), um(ky1), um(kx2), um(ky2))],
        "metal1": [(um(kx1 - em), um(ky1 - em), um(kx2 + em), um(ky2 + em))],
        "psubdiff": [], "psubdiffcont": [],
    }
    o = r + t
    for (x1, y1, x2, y2) in [(-o, -o, w + o, -r), (-o, h + r, w + o, h + o), (-o, -r, -r, h + r), (w + r, -r, w + o, h + r)]:
        layers["psubdiffcont"].append((um(x1), um(y1), um(x2), um(y2)))
    for (x1, y1, x2, y2) in [(-o - e, -o - e, w + o + e, -r + e), (-o - e, h + r - e, w + o + e, h + o + e),
                             (-o - e, -r, -r + e, h + r), (w + r - e, -r, w + o + e, h + r)]:
        layers["psubdiff"].append((um(x1), um(y1), um(x2), um(y2)))
    for (x1, y1, x2, y2) in [(-o - em, -o - em, w + o + em, -r + em), (-o - em, h + r - em, w + o + em, h + o + em),
                             (-o - em, -r, -r + em, h + r), (w + r - em, -r, w + o + em, h + r)]:
        layers["metal1"].append((um(x1), um(y1), um(x2), um(y2)))
    labels = label("metal1", um(kx1), um(ky1), um(kx2), um(ky2), "K") + label("metal1", um(-o), um(-o), um(-r), um(-r), "A")
    write_mag(name, layers, labels=labels)
    print("  diode  %-24s %6.2f x %6.2f um" % ((name,) + size_of(name)))


ANT_NETS = ("RST", "RST_B", "TX_B", "SEL")       # trunk lines that reach only gates: Metal4 row buses on 18 to 36 small gates
ANT_CELL = "D_ant_diodes"
ANT_Y = 38.0                                      # centre of the first diode: just above the lower end of the trunk (y = 34)
ANT_PITCH = 1.3                                   # diode to diode: keeps the N+ implants 0.48 um apart
ANT_W, ANT_H = 2.6, 0.5                           # one diode: 1.3 um2 of n+ diffusion (antenna rules count twice the diode area)
ANTENNA = os.environ.get("ANTENNA", "1") == "1"   # 0: no antenna diodes


def mkant(name, xs, rail):
    """Antenna diodes for the trunk lines listed in ANT_NETS. One n+ diffusion in the substrate per net (a reverse-biased
    junction to VSS, no gate: it is not a device of the netlist), stacked in y under the trunk; each one carries a
    via1 / via2 stack exactly under its own Metal3 trunk line. A p+ substrate tap beside them lies under the VSS rail of
    the trunk and is tied to it the same way. xs: trunk line centres relative to the cell origin, rail: centre of the
    VSS rail relative to the origin. Origin = middle of the lines, centre of the first diode."""
    e, em, vp = 0.07, 0.06, 0.19
    v1, v2 = 0.13, 0.14                          # half size of via1 and via2 as Magic draws them
    hw, hh = ANT_W / 2, ANT_H / 2
    layers = {k: [] for k in ("pwell", "ndiff", "ndiffc", "psubdiff", "psubdiffcont", "metal1", "via1", "metal2", "via2", "metal3")}

    def r(lay, x1, y1, x2, y2):
        layers[lay].append((um(x1), um(y1), um(x2), um(y2)))

    def stack(x, y):
        r("via1", x - v1, y - v1, x + v1, y + v1)
        r("metal2", x - vp, y - vp, x + vp, y + vp)
        r("via2", x - v2, y - v2, x + v2, y + v2)
        r("metal3", x - vp, y - vp, x + vp, y + vp)

    ytop = (len(xs) - 1) * ANT_PITCH
    r("pwell", -hw - 0.12, -hh - 0.12, hw + 0.12, ytop + hh + 0.12)
    for i, x in enumerate(xs):
        y = i * ANT_PITCH
        r("ndiff", -hw, y - hh, hw, y + hh)
        r("ndiffc", -hw + e, y - hh + e, hw - e, y + hh - e)
        r("metal1", -hw + e - em, y - hh + e - em, hw - e + em, y + hh - e + em)
        stack(x, y)
    t1, t2 = rail - 0.22, rail + 0.22            # tap: contact strip 0.44 um wide over the whole height
    r("psubdiff", t1 - e, -hh - e, t2 + e, ytop + hh + e)
    r("psubdiffcont", t1, -hh, t2, ytop + hh)
    r("metal1", t1 - em, -hh - em, t2 + em, ytop + hh + em)
    for y in (0.0, ytop):
        stack(rail, y)
    write_mag(name, layers)
    print("  diodes %-24s %6.2f x %6.2f um  (%d antenna diodes of %.2f um2, substrate tap)" % ((name,) + size_of(name) + (len(xs), ANT_W * ANT_H)))


RISER = os.environ.get("RISER", "1") == "1"    # 0: amplifier capacitors without the riser finger
WIRING = os.environ.get("WIRING", "1") == "1"  # 0: placement only, even when wiring cells (W_*.mag) exist


def mkmom(cap_f, w, h, riser=False):
    """MOM finger capacitor on metal1..4 filling at most w x h um. The fingers run in the direction that gives the
    most facing length; plate A's bus bar closes one end of the fingers, plate B's the other (bars ACROSS the finger
    ends), via stacks on the bars. Returns (cell name, actual w, actual h, fingers). Origin = lower-left corner.
    riser (vertical fingers only): the last finger of plate B runs down to the bottom edge and bar A stops one finger
    pitch short of it, so both plates can be reached from below (the transistor side)."""
    fw, fs, bb = CAP_FW, CAP_FS, CAP_BB
    w = int(w / 0.005 + 1e-6) * 0.005; h = int(h / 0.005 + 1e-6) * 0.005

    def facing(across, along):
        n = cap_fingers(across)
        return (n - 1) * (along - CAP_END) if n >= CAP_MIN_NF and along - CAP_END >= 0.5 else -1.0
    horiz = facing(h, w) > facing(w, h)                 # fingers along x
    if riser == "force" and facing(w, h) > 0:           # pixel C: vertical fingers so that the riser exists
        horiz = False
    a, b = (h, w) if horiz else (w, h)                  # a = across the fingers, b = along them
    if facing(a, b) < 0:
        sys.exit(f"capacitor {cap_f} fF: footprint {w:.2f} x {h:.2f} um too small")
    nf = cap_fingers(a)
    riser = riser and not horiz
    if riser and nf % 2:                                # the riser must be a plate-B finger: even finger count
        nf -= 1
    A = nf * (fw + fs) - fs
    name = f"D_mom_{f(cap_f)}f_{um(w)}x{um(h)}" + ("_r" if riser else "")
    rects = {m: [] for m in ("metal1", "metal2", "metal3", "metal4")}
    for m in rects:
        L = rects[m]
        aend = A - fw - fs - 0.06 if riser else A       # bar A stops before the riser finger (0.34 gap)
        L.append((0, 0, aend, bb))                      # bar A
        L.append((0, b - bb, A, b))                     # bar B
        for i in range(nf):
            x = i * (fw + fs)
            if riser and i == nf - 1:
                L.append((x, 0, x + fw, b))             # riser: plate B reaches the bottom edge
            else:
                L.append((x, 0, x + fw, b - bb - fs) if i % 2 == 0 else (x, bb + fs, x + fw, b))
    aend = A - fw - fs - 0.06 if riser else A
    for v in ("via1", "via2", "via3"):
        rects[v] = [(min(0.5, aend / 2 - 0.13), 0.05, max(aend - 0.5, aend / 2 + 0.13), bb - 0.05),
                    (0.5, b - bb + 0.05, A - 0.5, b - 0.05)]
    tr = (lambda r: (um(r[1]), um(r[0]), um(r[3]), um(r[2]))) if horiz else (lambda r: tuple(um(v) for v in r))
    layers = {m: [tr(r) for r in L] for m, L in rects.items()}
    labels = label("metal1", *tr((0, 0, A, bb)), "A") + label("metal1", *tr((0, b - bb, A, b)), "B")
    write_mag(name, layers, labels=labels, props=[f"string MOM_CAP_FF {cap_f:g}"])
    return (name,) + tuple(round(v, 3) for v in ((b, A) if horiz else (A, b))) + (nf,)


# ---------------------------------------------------------------------------- transistor clusters
def fill_rows(devs, w):
    """greedy rows in the given order, each at most w wide, stacked upwards. devs: (inst, cell, dw, dh).
    Returns ([(inst, cell, dx, dy)], width, height)."""
    rows, cur, cw = [], [], 0.0
    for d in devs:
        if cur and cw + DGAP + d[2] > w + 1e-9:
            rows.append(cur); cur, cw = [], 0.0
        cw += (DGAP if cur else 0.0) + d[2]
        cur.append(d)
    if cur:
        rows.append(cur)
    out, y, wmax = [], 0.0, 0.0
    for row in rows:
        x = 0.0
        for inst, cell, dw, dh in row:
            out.append((inst, cell, x, y))
            x += dw + DGAP
        wmax = max(wmax, x - DGAP)
        y += max(d[3] for d in row) + RGAP
    return out, wmax, y - RGAP


def fill_cols(devs, h):
    """greedy columns in the given order, each at most h tall, side by side (same return as fill_rows)"""
    cols, cur, ch = [], [], 0.0
    for d in devs:
        if cur and ch + RGAP + d[3] > h + 1e-9:
            cols.append(cur); cur, ch = [], 0.0
        ch += (RGAP if cur else 0.0) + d[3]
        cur.append(d)
    if cur:
        cols.append(cur)
    out, x, hmax = [], 0.0, 0.0
    for col in cols:
        y = 0.0
        for inst, cell, dw, dh in col:
            out.append((inst, cell, x, y))
            y += dh + RGAP
        hmax = max(hmax, y - RGAP)
        x += max(d[2] for d in col) + DGAP
    return out, x - DGAP, hmax


_PACK = {}
PACK_TRIES = 600       # random orders tried per group, on top of the sorted ones (fixed seed: same result every run)
ROTATE_GAIN = 0.5      # um a group must get narrower before any of its transistors is turned 90 degrees
ROTATE = os.environ.get("ROTATE", "1") == "1"   # 0: no transistor is turned by 90 degrees


def skyline(items, H, turn, order):
    """Packs rectangles into a strip H tall from the left, each as far left as it goes, GAP apart.
    items: (inst, cell, w, h). Returns (width, [(inst, cell, x, y, turned)]) or None."""
    G = DGAP
    sky = [(0.0, H, 0.0)]                               # (y from, y to, x reached)
    out, W = [], 0.0
    for idx in order:
        inst, cell, w, h = items[idx]
        best = None
        for iw, ih, t in ([(w, h, 0), (h, w, 1)] if turn and abs(w - h) > 1e-6 else [(w, h, 0)]):
            if ih > H + 1e-9:
                continue
            cands = set()
            for a, b, x in sky:
                cands.update((a, a + G, max(0.0, b - ih), max(0.0, b - ih - G)))
            for y in cands:
                if y + ih > H + 1e-9:
                    continue
                x = max((sx for a, b, sx in sky if a < y + ih + G - 1e-9 and b > y - G + 1e-9), default=0.0)
                x += G if x > 0 else 0.0
                key = (round(x + iw, 4), t, round(x, 4), round(y, 4))
                if best is None or key < best[0]:
                    best = (key, x, y, iw, ih, t)
        if best is None:
            return None
        _, x, y, iw, ih, t = best
        out.append((inst, cell, x, y, t))
        W = max(W, x + iw)
        new = []
        for a, b, sx in sky:
            if b <= y or a >= y + ih:
                new.append((a, b, sx)); continue
            if a < y:
                new.append((a, y, sx))
            new.append((max(a, y), min(b, y + ih), x + iw))
            if b > y + ih:
                new.append((y + ih, b, sx))
        sky = new
    return W, out


def pack_to_height(devs, hmax, turn=True):
    """narrowest arrangement not taller than hmax. Transistors are turned 90 degrees only when that makes the group
    at least ROTATE_GAIN narrower. Returns ([(inst, cell, x, y, turned)], width, height)."""
    memo = (tuple(devs), round(hmax, 4), turn)
    if memo in _PACK:
        return _PACK[memo]
    n = len(devs)
    rnd = random.Random(len(devs) * 7919 + int(sum(d[2] * d[3] for d in devs) * 100))
    orders = [sorted(range(n), key=lambda i: (-devs[i][3], -devs[i][2])), sorted(range(n), key=lambda i: (-devs[i][2], -devs[i][3])),
              sorted(range(n), key=lambda i: -devs[i][2] * devs[i][3]), sorted(range(n), key=lambda i: -max(devs[i][2], devs[i][3])),
              list(range(n))]
    for _ in range(PACK_TRIES):
        o = list(range(n)); rnd.shuffle(o); orders.append(o)

    def best(turn):
        b = None
        for o in orders:
            r = skyline(devs, hmax, turn, o)
            if r and (b is None or (round(r[0], 4), sum(p[4] for p in r[1])) < (round(b[0], 4), sum(p[4] for p in b[1]))):
                b = r
        return b
    plain = best(False)
    res = plain
    if ROTATE and turn:
        turned = best(True)
        if turned and (plain is None or turned[0] < plain[0] - ROTATE_GAIN):
            res = turned
    if res is None:
        sys.exit("transistor group does not fit the height")
    w, place = res
    size = {d[0]: (d[2], d[3]) for d in devs}
    h = max(p[3] + (size[p[0]][0] if p[4] else size[p[0]][1]) for p in place)
    _PACK[memo] = (place, w, h)
    return place, w, h


def cluster(kind, devs, x0, y0, layers, uses, wmax=None, hmax=None, rep=None, turn=True):
    """Places the transistors of one kind and draws one tap ring round them (p+ for NMOS; n+ inside a shared n-well
    for PMOS). (x0, y0) = lower-left corner of everything drawn (n-well for PMOS, ring diffusion for NMOS).
    Returns (w, h) of that outline."""
    e, em = 0.07, 0.06                                  # diffusion / metal1 surround of the ring contacts
    wm = WELL_MARGIN if kind == "p" else e              # outline to the ring contact
    extra = 2 * (RING_T + RING_GAP + wm)
    pb = {cell: pbox(cell) for inst, cell in devs}
    lst = [(inst, cell, (pb[cell][2] - pb[cell][0]) / U, (pb[cell][3] - pb[cell][1]) / U) for inst, cell in devs]
    if hmax is not None:
        place, gw, gh = pack_to_height(lst, hmax - extra, turn)
    else:
        place, gw, gh = fill_rows(lst, wmax - extra)
        place = [p + (0,) for p in place]
    ox1, oy1 = x0 + wm, y0 + wm                         # ring contact outline
    xs, ys = ox1 + RING_T + RING_GAP, oy1 + RING_T + RING_GAP
    for inst, cell, dx, dy, turned in place:
        b = pb[cell]
        if turned:                                      # 90 degrees: (x, y) -> (-y, x); the box lands on (-y2, x1, -y1, x2)
            uses.append((cell, inst, um(xs + dx) + b[3], um(ys + dy) - b[0], 1))
        else:
            uses.append((cell, inst, um(xs + dx) - b[0], um(ys + dy) - b[1]))
    ix1, iy1, ix2, iy2 = ox1 + RING_T, oy1 + RING_T, xs + gw + RING_GAP, ys + gh + RING_GAP
    ox2, oy2 = ix2 + RING_T, iy2 + RING_T
    cont, diff = ("psubdiffcont", "psubdiff") if kind == "n" else ("nsubdiffcont", "nsubdiff")
    for (x1, y1, x2, y2) in [(ox1, oy1, ox2, iy1), (ox1, iy2, ox2, oy2), (ox1, iy1, ix1, iy2), (ix2, iy1, ox2, iy2)]:
        layers.setdefault(cont, []).append((um(x1), um(y1), um(x2), um(y2)))
    for (x1, y1, x2, y2) in [(ox1 - e, oy1 - e, ox2 + e, iy1 + e), (ox1 - e, iy2 - e, ox2 + e, oy2 + e),
                             (ox1 - e, iy1, ix1 + e, iy2), (ix2 - e, iy1, ox2 + e, iy2)]:
        layers.setdefault(diff, []).append((um(x1), um(y1), um(x2), um(y2)))
    for (x1, y1, x2, y2) in [(ox1 - em, oy1 - em, ox2 + em, iy1 + em), (ox1 - em, iy2 - em, ox2 + em, oy2 + em),
                             (ox1 - em, iy1, ix1 + em, iy2), (ix2 - em, iy1, ox2 + em, iy2)]:
        layers.setdefault("metal1", []).append((um(x1), um(y1), um(x2), um(y2)))
    if kind == "p":
        layers.setdefault("nwell", []).append((um(x0), um(y0), um(ox2 + wm), um(oy2 + wm)))
    w, h = ox2 + wm - x0, oy2 + wm - y0
    if rep is not None:
        rep.append((f"{'NMOS' if kind == 'n' else 'PMOS'} x{len(lst)}", kind, x0, y0, w, h, [p[0] for p in place if p[4]]))
    return w, h


def cluster_size(kind, devs, hmax):
    """outline (w, h) the cluster would take, without drawing it"""
    return cluster(kind, devs, 0.0, 0.0, {}, [], hmax=hmax)


# ---------------------------------------------------------------------------- pixel columns
C_GAP = 0.34       # fF per um of facing finger length on metal1..4, used to size the capacitors (Magic extracts ~0.45)
CAP_FW, CAP_FS, CAP_BB = 0.28, 0.28, 0.40          # finger width, finger spacing, bus bar
CAP_END = 2 * CAP_BB + 2 * CAP_FS                  # length lost at the two ends of a finger
CAP_MIN_NF = 4


def cap_fingers(across):
    return int(round((across + CAP_FS) / (CAP_FW + CAP_FS), 6))


def cap_dim(c, d):
    """smallest second dimension (um) of a finger capacitor of c fF whose first dimension is d, or None"""
    need = c / C_GAP                                    # facing length needed in total
    best = None
    n = cap_fingers(d)                                  # fingers side by side across d
    if n >= CAP_MIN_NF:
        best = need / (n - 1) + CAP_END
    if d - CAP_END >= 0.5:                              # fingers running along d
        gaps = max(CAP_MIN_NF - 1, math.ceil(need / (d - CAP_END) - 1e-9))
        w = (gaps + 1) * (CAP_FW + CAP_FS) - CAP_FS
        best = w if best is None else min(best, w)
    return None if best is None else math.ceil(best / 0.005 - 1e-6) * 0.005


C_ROW_ORDER = ("Caz1", "Cth1", "Cth2", "Caz2", "C2")     # pixel C: small capacitors in one row above the transistors
C_CHAN = 1.4       # pixel C: free channel at the riser end of C1 for its two plates (VSF and X), between the row and C1
CAPS_C = os.environ.get("CAPS_C", "1")   # 1: pixel C capacitor option 1 (row above the transistors, C1 behind); 0: old order


def cap_dim_v(c, w, riser=True):
    """height (um) of a finger capacitor of c fF, w wide, with vertical fingers (even count for a riser), or None"""
    n = cap_fingers(w)
    if riser and n % 2:
        n -= 1
    if n < CAP_MIN_NF:
        return None
    return math.ceil((c / C_GAP / (n - 1) + CAP_END) / 0.005 - 1e-6) * 0.005


C_RATIO = 1.46      # extracted / schematic value of the large pixel capacitors (Magic + corrected rules, 5 Dec)
SMALL4 = (1.443, 0.80)   # 4-finger vertical capacitor with riser: Magic (corrected rules) gives 1.443 fF per um above 0.80 um


def small4_h(c):
    """height of a 4-finger capacitor whose extracted value is C_RATIO x c (same ratio as the large ones, so that
    ratios such as C1/C2 of pixel C keep their schematic value)"""
    return math.ceil((C_RATIO * c / SMALL4[0] + SMALL4[1]) / 0.005 - 1e-6) * 0.005


def cap_w_v(c, h, riser=True):
    """narrowest width (um) of a vertical-finger capacitor of c fF that is h tall, or None"""
    if h - CAP_END < 0.5:
        return None
    gaps = max(CAP_MIN_NF - 1, math.ceil(c / C_GAP / (h - CAP_END) - 1e-9))
    n = gaps + 1
    if riser and n % 2:
        n += 1
    return round(n * (CAP_FW + CAP_FS) - CAP_FS, 3)


def periph_wired(kind, cell):
    """True when route_block.py wired this block for the present placement of the block cell"""
    jf = f"wiring_{kind}.json"
    if not (os.path.exists("W_" + cell + ".mag") and os.path.exists(jf)):
        return False
    info = json.load(open(jf))
    return info.get("placement_stamp") == stamp_of(cell) and not info.get("failed")


C_SPREAD = dict(DGAP=float(os.environ.get("C_DGAP", 2.0)), RGAP=float(os.environ.get("C_RGAP", 1.6)),
                GROUP_SP=float(os.environ.get("C_GROUP_SP", 6.0)))   # pixel C only: room for its 68 nets (the compact
                                                                      # 27 um column did not route; 35.6 um routes, 5 Dec)


def mkcolumn(k, subs, report):
    """one pixel as a vertical column; cell origin = (left edge of the column, centre of the Metal5 window)"""
    global DGAP, RGAP, GROUP_SP
    saved = (DGAP, RGAP, GROUP_SP)
    if k == "C":
        DGAP, RGAP, GROUP_SP = C_SPREAD["DGAP"], C_SPREAD["RGAP"], C_SPREAD["GROUP_SP"]
    try:
        return _mkcolumn(k, subs, report)
    finally:
        DGAP, RGAP, GROUP_SP = saved


def _mkcolumn(k, subs, report):
    sub, cell, pre = PIXEL[k]
    devs, caps, dio = flatten(subs, sub)
    sink = flatten(subs, SINK, "xe_")[0]
    assert len(dio) == 1, (k, dio)
    short = lambda s: s.split("_")[-1]
    cd = {short(n): c for n, c in caps}
    assert len(cd) == len(caps), "capacitor names collide"
    moscaps = [(n, *MOS_CAPS[n], 1) for n in cd if n in MOS_CAPS]
    mom = {n: c for n, c in cd.items() if n not in MOS_CAPS}
    # emulator sink first (it hangs on the photodiode node), then the pixel in schematic order, storage capacitor last
    alld = split_fingers(sink + devs + moscaps)
    if k == "C" and os.environ.get("C_SHARE", "1") == "0":   # pixel C: separate devices, more contact positions
        chains = {}
    else:
        alld, chains = share_diffusion(alld, flatten_nets(subs, PORTS, sub))
    nl = [(i, devname(kd, w, l, nf)) for i, kd, w, l, nf in alld if kd == "n"]
    pl = [(i, devname(kd, w, l, nf)) for i, kd, w, l, nf in alld if kd == "p"]
    layers, uses, rep, capinfo = {}, [], [], []
    pdb = bbox_of("D_pd_8x8")
    pw_, ph_ = size_of("D_pd_8x8")
    y_prc = ph_ / 2 + 1.5
    # highest point the amplifier capacitors may reach: below the next row's diode, and in the top row below the pin area
    cap_top = min(PITCH - ph_ / 2 - CAP_PD_GAP, TILE_H - 8.5 - WC[-1])
    nw, nh = cluster_size("n", nl, H_TR)
    pw, ph = cluster_size("p", pl, H_TR)
    rest = sorted([(n, c) for n, c in mom.items() if n not in PRC and n != "C1"], key=lambda t: (-t[1], t[0]))

    def lowest(widths, limit, start):
        """smallest row height from `start` up (0.05 steps) for which widths(h) fits `limit`; None above 60 um"""
        h = start
        while h < 60.0:
            ws = widths(h)
            if ws is not None and ws <= limit + 1e-9:
                return h
            h = round(h + 0.05, 2)
        return None

    def plan(W):
        """capacitor rectangles (name, x, y, w, h, align) for a column W wide, or None when they do not fit"""
        out = []
        # photoreceptor capacitors in one row above the diode; a 2 um slot between them is left for the diode wire
        prw = lambda h: None if None in [cap_dim(mom[n], h) for n in PRC] else sum(cap_dim(mom[n], h) for n in PRC)
        h = lowest(prw, W - 2.0 - CG * (len(PRC) - 1), MIN_CAP_H)
        if h is None or y_prc + h > Y_TR - 1.0 + 1e-9:
            return None
        out.append((PRC[0], 0.0, y_prc, cap_dim(mom[PRC[0]], h), h, "l"))
        w1 = cap_dim(mom[PRC[1]], h)
        out.append((PRC[1], W - w1, y_prc, w1, h, "r"))
        # amplifier capacitors
        if len(rest) == 1:                              # C1 and C2 side by side in one row
            two = lambda hh: None if None in (cap_dim(mom["C1"], hh), cap_dim(rest[0][1], hh)) else cap_dim(mom["C1"], hh) + cap_dim(rest[0][1], hh)
            h1 = lowest(two, W - CG, SMALL_H)
            if h1 is not None and (not COMPACT or Y_AMP + h1 <= cap_top + 1e-9):
                w2 = cap_dim(rest[0][1], h1)
                out.append(("C1", 0.0, Y_AMP, cap_dim(mom["C1"], h1), h1, "l"))
                out.append((rest[0][0], W - w2, Y_AMP, w2, h1, "r"))
                return out
        if k == "C" and CAPS_C == "1":                  # option 1: small capacitors in one row on top of the transistors,
            order = [n for n in C_ROW_ORDER if n in mom]   # each with a riser (both plates reachable from below); C1 behind
            assert sorted(order) == sorted(n for n, c in rest), (order, rest)   # them, reached through a channel at its
            roww = lambda hh: None if None in [cap_w_v(mom[n], hh) for n in order] else \
                sum(cap_w_v(mom[n], hh) for n in order) + CG * (len(order) - 1)       # riser end (right edge)
            hr = lowest(roww, W - C_CHAN, SMALL_H)
            h1 = cap_dim_v(mom["C1"], W)
            if hr is None or h1 is None or Y_AMP + hr + CG + h1 > cap_top + 1e-9:
                return None
            x = 0.0
            for n in order:
                w = cap_w_v(mom[n], hr)
                hh = hr
                if w <= CAP_MIN_NF * (CAP_FW + CAP_FS) - CAP_FS + 1e-6:     # smallest (4-finger) capacitor: its own height
                    hh = min(hr, small4_h(mom[n]))
                out.append((n, x, Y_AMP, w, hh, "l"))
                x += w + CG
            out.append(("C1", 0.0, Y_AMP + hr + CG, W, h1, "l"))
            return out
        h1 = cap_dim(mom["C1"], W)                      # C1 full width; above it the large ones side by side and the
        if h1 is None:                                  # small ones (10 fF and less) stacked in one column at the right
            return None
        out.append(("C1", 0.0, Y_AMP, W, h1, "l"))
        y = Y_AMP + h1 + CG
        big = [(n, c) for n, c in rest if c > 10]
        small = [(n, c) for n, c in rest if c <= 10]
        ns = len(small)

        def row(hr):
            hs = (hr - (ns - 1) * CG) / ns if ns else 0.0
            dims = [cap_dim(c, hr) for n, c in big] + [cap_dim(c, hs) for n, c in small]
            if None in dims:
                return None
            return sum(dims[:len(big)]) + CG * len(big) + (max(dims[len(big):]) if ns else -CG)
        hr = lowest(row, W, max(SMALL_H, ns * MIN_CAP_H + (ns - 1) * CG))
        if hr is None or (COMPACT and y + hr > cap_top + 1e-9):
            return None
        hs = (hr - (ns - 1) * CG) / ns if ns else 0.0
        x = 0.0
        for n, c in big:
            out.append((n, x, y, cap_dim(c, hr), hr, "l"))
            x += cap_dim(c, hr) + CG
        ws = max(cap_dim(c, hs) for n, c in small) if ns else 0.0
        for i, (n, c) in enumerate(small):
            out.append((n, W - ws, y + i * (hs + CG), cap_dim(c, hs), hs, "r"))
        return out

    if COMPACT:                                         # the transistors set the width; widen only if the capacitors need it
        W = max(-(-(nw + GROUP_SP + pw) // 0.05) * 0.05, pw_)
        while plan(W) is None:
            W = round(W + 0.05, 2)
        W = round(W, 2)
    else:
        W = COLW[k]
        if nw + pw + WELL_SP > W + 1e-6:
            sys.exit(f"pixel {k}: transistor clusters {nw:.2f} + {pw:.2f} + {WELL_SP} um do not fit the {W} um column")
        if plan(W) is None:
            sys.exit(f"pixel {k}: the capacitors do not fit the {W} um column")
    # photodiode, centred
    uses.append(("D_pd_8x8", dio[0], um((W - pw_) / 2) - pdb[0], um(-ph_ / 2) - pdb[1]))
    rep.append(("PD", "pd", (W - pw_) / 2, -ph_ / 2, pw_, ph_))
    for name, x, y, w, h, align in plan(W):
        c = mom[name]
        rz = RISER and y >= Y_AMP - 1e-9
        if rz and k == "C" and CAPS_C == "1":
            rz = "force"
        cname, aw, ah, nf = mkmom(c, w, h, riser=rz)
        xx = grid(x if align == "l" else x + w - aw)
        y = grid(y)
        uses.append((cname, name, um(xx), um(y)))
        rep.append((name, "cap", xx, y, aw, ah))
        capinfo.append((name, c, cname, aw, ah, nf))
    if COMPACT:                                         # the two groups side by side in the middle of the column
        xn = grid((W - (nw + GROUP_SP + pw)) / 2)
        cluster("n", nl, xn, Y_TR, layers, uses, hmax=H_TR, rep=rep)
        cluster("p", pl, xn + nw + GROUP_SP, Y_TR, layers, uses, hmax=H_TR, rep=rep)
    else:                                               # NMOS group at the left edge, PMOS group at the right edge
        cluster("n", nl, 0.0, Y_TR, layers, uses, hmax=H_TR, rep=rep)
        cluster("p", pl, W - pw, Y_TR, layers, uses, hmax=H_TR, rep=rep)
    write_mag(cell, layers, uses)
    top = max(b[3] + b[5] for b in rep)
    print(f"  column {cell:14s} {W:5.2f} um wide, -{ph_ / 2:.2f} .. +{top:.2f} um about the window centre; "
          f"NMOS {len(nl)} in {nw:.2f} x {nh:.2f}, PMOS {len(pl)} in {pw:.2f} x {ph:.2f}, {len(mom)} MOM caps")
    report["cells"][cell] = dict(kind=k, subckt=sub, width=W, blocks=rep, caps=capinfo, devices=[list(d) for d in alld], chains=chains,
                                 nmos=[i for i, _ in nl], pmos=[i for i, _ in pl])
    return alld


# ---------------------------------------------------------------------------- periphery blocks
BLOCK_SPREAD = json.loads(os.environ.get("BLOCK_SPREAD", '{"osel8": [3.0, 3.0, 0], "amux32": [3.0, 3.0, 0]}'))
# block -> [device gap in a row, row gap, diffusion sharing 1/0]: more room for the router in the dense logic blocks
OSEL_TOP = 316.0   # top edge of the output selector; it grows downwards into the free area when spread


# Large logic blocks are cut into small cells (layout only; the schematic is unchanged): each part is wired by itself
# (route_block.py) and the parts are joined by the tile router (route_top.py). part name, device-name pattern, width limit
SPLIT_ON = os.environ.get("SPLIT", "1") == "1"
SPLIT = {"osel8": [(f"{h}{k}", rf"^x[{r}]{k}_", lim) for k in range(8) for h, r, lim in (("a", "ab", 24.0), ("b", "c-j", 30.0))]
                  + [("dec", r"^xs\d_", 24.0)],
         "amux32": [(f"g{i}", rf"^xg{i}_", 22.0) for i in range(8)] + [("h0", r"^xh0_", 22.0), ("h1", r"^xh1_", 22.0),
                                                                     ("top", r"^(xs4|xo\d)_", 22.0)]}
SPLIT_SPREAD = json.loads(os.environ.get("SPLIT_SPREAD", '{"osel8": [1.0, 1.0, 0], "amux32": [1.0, 1.0, 0]}'))
for _k in range(8):                   # selector b halves (tree + output inverters): more room, so r<k> reaches its inverter
    SPLIT_SPREAD.setdefault(f"osel8:^x[c-j]{_k}_", [1.6, 1.6, 0])
# per split block, for its parts: device gap, row gap, diffusion sharing
SPLIT_GX, SPLIT_GY = 2.0, 14.0     # between parts: sideways; between rows (tap rows + rails strip above each part)


def mkblock(sub, cell, arrangement, limit, subs, report, select=None):
    global DGAP, RGAP
    saved = (DGAP, RGAP)
    sp = SPLIT_SPREAD.get(f"{sub}:{select}", SPLIT_SPREAD.get(sub)) if select else BLOCK_SPREAD.get(sub)
    if sp:
        DGAP, RGAP = sp[0], sp[1]
    try:
        return _mkblock(sub, cell, arrangement, limit, subs, report, share=not sp or bool(sp[2]), select=select)
    finally:
        DGAP, RGAP = saved


def _mkblock(sub, cell, arrangement, limit, subs, report, share=True, select=None):
    devs = split_fingers([d for d in flatten(subs, sub)[0] if select is None or re.match(select, d[0])])
    if share:
        devs, chains = share_diffusion(devs, flatten_nets(subs, PORTS, sub), whole_block=True)
    else:
        chains = {}
    nl = [(i, devname(kd, w, l, nf)) for i, kd, w, l, nf in devs if kd == "n"]
    pl = [(i, devname(kd, w, l, nf)) for i, kd, w, l, nf in devs if kd == "p"]
    layers, uses, rep = {}, [], []
    kw = dict(wmax=limit) if arrangement == "stack" else dict(hmax=limit)
    kw["turn"] = False                                  # periphery holds the current mirrors: every gate keeps one direction
    nw, nh = cluster("n", nl, 0.0, 0.0, layers, uses, rep=rep, **kw)
    if pl:
        if arrangement == "stack":
            cluster("p", pl, 0.0, nh + WELL_SP, layers, uses, rep=rep, **kw)
        else:
            cluster("p", pl, nw + WELL_SP, 0.0, layers, uses, rep=rep, **kw)
    write_mag(cell, layers, uses)
    w, h = size_of(cell)
    print(f"  block  {cell:14s} {w:6.2f} x {h:6.2f} um  (NMOS {len(nl)}, PMOS {len(pl)})")
    report["cells"][cell] = dict(subckt=sub, blocks=rep, devices=[list(d) for d in devs], chains=chains,
                                 **({"select": select} if select else {}))
    return devs


# ---------------------------------------------------------------------------- tile
def template_content():
    """layers, labels and properties of the template cell, rescaled to our units"""
    sn, sd, layers, uses, labels, props = read_mag(TEMPLATE_CELL + ".mag")
    k = U // (sd * 20)
    assert k * sd * 20 == U, "template scale is not a divisor of ours"
    tl = {lay: [tuple(v * k for v in r) for r in rects] for lay, rects in layers.items()
          if lay not in ("checkpaint", "error_p", "error_s", "error_ps")}
    tlabels = []
    for s in labels:
        p = s.split()
        if p[0] == "flabel":
            off = 3 if p[2] in ("s", "S") else 2          # flabel layer [s] x1 y1 x2 y2 pos font size rot dx dy text
            for j in [off, off + 1, off + 2, off + 3, off + 6, off + 8, off + 9]:
                p[j] = str(int(p[j]) * k)
            tlabels.append(" ".join(p))
        elif p[0] == "rlabel":
            sys.exit("unexpected rlabel in the template")
        else:
            tlabels.append(s)                             # 'port ...' lines
    tprops = []
    for s in props:
        p = s.split()
        if len(p) == 6 and p[1] == "FIXED_BBOX":
            p[2:] = [str(int(v) * k) for v in p[2:]]
        tprops.append(" ".join(p))
    assert any("FIXED_BBOX" in s for s in tprops)
    return tl, tlabels, tprops


def pin_x(tlabels, name):
    for s in tlabels:
        p = s.split()
        if p[0] == "flabel" and p[-1] == name:
            return (int(p[3]) + int(p[5])) / 2 / U
    sys.exit(f"pin {name} not in the template")


def main():
    global PERIPH, RESERVED
    for need in (NETLIST, TEMPLATE_DEF, "tcl/tt-analog-draw.tcl", RC):
        if not os.path.exists(need):
            sys.exit(f"{need} not found")
    subs = read_netlist(NETLIST)
    global PORTS
    PORTS = read_ports(NETLIST)
    report = dict(tile=[TILE_W, TILE_H], pitch=PITCH, m5_stripes=STRIPES, m5_bands=BANDS, window_centres=WC,
                  cells={}, pixels=[], periphery=[], reserved=RESERVED, netlist=NETLIST)

    # ---- every transistor of the top-level schematic, flattened: what has to end up in the layout
    top_devs = split_fingers(flatten(subs, TOP)[0])
    top_caps = flatten(subs, TOP)[1]
    expected = Counter()
    for inst, kd, w, l, nf in top_devs:
        expected[(kd, w, l)] += nf
    for name, c in top_caps:
        n = name.split("_")[-1]
        if n in MOS_CAPS:
            expected[MOS_CAPS[n]] += 1
    print("devices")
    mkpd("D_pd_8x8", PD_W, PD_W)

    print("pixel columns")
    placed = Counter()
    per_cell = {}
    for k in "ABC":
        per_cell[PIXEL[k][1]] = mkcolumn(k, subs, report)
    global PITCH_X
    if COMPACT:
        widths = [report["cells"][PIXEL[k][1]]["width"] for k in "ABC"]
        if not SQUARE and not SPREAD:                   # cells follow each other at the pixel spacing
            PITCH_X = round(sum(widths) + 3 * PIX_GAP, 3)
        free = PITCH_X - sum(widths)
        if free < 3 * PIX_GAP - 1e-6:
            sys.exit("the three columns are wider than the lattice pitch")
        gap = grid(free / 3) if SPREAD else PIX_GAP
        x = grid(gap / 2) if SPREAD else 0.0
        for k, w in zip("ABC", widths):
            COLX[k] = round(x, 3)
            x += w + gap
        print(f"  cell: columns at x {COLX['A']:g}, {COLX['B']:g}, {COLX['C']:g}; {gap:.2f} um between neighbouring pixels; "
              f"pitch {PITCH_X:g} um sideways, {PITCH:g} um vertically")
    report["pitch_x"] = PITCH_X
    # trunk, event lanes and output selector follow the right edge of the pixel lattice (pixel C's width can change)
    lat_r = X0 + 2 * PITCH_X + COLX["C"] + report["cells"][PIXEL["C"][1]]["width"]
    an0 = round(lat_r + 3.2, 3)                         # centre of the first trunk line (route_tile.py reads it)
    report["trunk_x0"] = an0
    PERIPH = [(a_, b_, c_, round(an0 + 19.65 + SEL_LANE, 3) if c_ == "xsel" else x_, y_, r_, l_) for a_, b_, c_, x_, y_, r_, l_ in PERIPH]
    RESERVED = [(n_, round(an0 + 48.65, 3), y1_, x2_, y2_) if n_ == "FREE_AREA" else
                (n_, round(an0 - 0.35, 3), y1_, round(an0 + 17.65, 3), y2_) if n_ == "TRUNK_M3" else
                (n_, round(an0 + 19.65, 3), y1_, round(an0 + 46.05, 3), y2_) if n_ == "EVENT_LANES_M3" else
                (n_, x1_, y1_, x2_, y2_) for n_, x1_, y1_, x2_, y2_ in RESERVED]
    report["reserved"] = RESERVED
    print(f"  pixel lattice right edge x {lat_r:.2f}; trunk from x {an0 - 0.19:.2f}; output selector at x {an0 + 19.65:.2f}")
    print("periphery blocks")
    for sub, cell, inst, x, y, arr, limit in PERIPH:
        if SPLIT_ON and sub in SPLIT:
            for part, pat, lim in SPLIT[sub]:
                per_cell[f"{cell}_{part}"] = mkblock(sub, f"{cell}_{part}", "stack", lim, subs, report, select=pat)
        else:
            per_cell[cell] = mkblock(sub, cell, arr, limit, subs, report)
    per_cell[TIELO[1]] = mkblock(TIELO[0], TIELO[1], "side", 10.0, subs, report)

    # ---- tile
    mktemplate()
    tl, tlabels, tprops = template_content()
    os.remove(TEMPLATE_CELL + ".mag")
    tuses = []

    def put(cell, inst, x, y, group, **more):
        """place the cell's origin at (x, y) um"""
        b = bbox_of(cell)
        tuses.append((cell, inst, um(x), um(y)))
        rec = dict(cell=cell, inst=inst, x=x, y=y, bbox=[x + b[0] / U, y + b[1] / U, x + b[2] / U, y + b[3] / U], **more)
        report[group].append(rec)
        for d in per_cell[cell]:
            placed[(d[1], d[2], d[3])] += d[4]

    for r in range(3):
        for c in range(3):
            for k in "ABC":
                sub, cell, pre = PIXEL[k]
                put(cell, f"{pre}{3 * r + c}", X0 + c * PITCH_X + COLX[k], WC[r], "pixels", kind=k, row=r, col=c)
    # ---- wiring cells (route_pixel.py, route_tile.py): placed on top of the pixels when they belong to this placement
    wired = []
    if WIRING:
        for rec in report["pixels"]:
            w = "W_" + rec["cell"]
            jf = f"wiring_{rec['kind']}.json"
            if os.path.exists(w + ".mag") and os.path.exists(jf):
                info = json.load(open(jf))
                if info.get("placement_stamp") == stamp_of(rec["cell"]) and not info.get("failed"):
                    tuses.append((w, "w" + rec["inst"], um(rec["x"]), um(rec["y"])))
                    wired.append(rec["inst"])
        if os.path.exists("W_bus.mag"):              # row buses + trunk (route_tile.py)
            tuses.append(("W_bus", "wbus", 0, 0))
            wired.append("bus")
        if os.path.exists("W_top.mag"):              # tile-level wiring (route_top.py)
            tuses.append(("W_top", "wtop", 0, 0))
            wired.append("top")
    # ---- antenna diodes under the trunk (the trunk positions come from route_tile.py)
    if ANTENNA and "bus" in wired and os.path.exists("bus.json"):
        bus = json.load(open("bus.json"))
        if all(n in bus["trunk"] for n in ANT_NETS) and "VSS" in bus["trunk_rails"]:
            txs = [bus["trunk"][n] for n in ANT_NETS]
            xo = grid((min(txs) + max(txs)) / 2)
            mkant(ANT_CELL, [round(x - xo, 3) for x in txs], round(sum(bus["trunk_rails"]["VSS"]) / 2 - xo, 3))
            b = bbox_of(ANT_CELL)
            tuses.append((ANT_CELL, "xant", um(xo), um(ANT_Y)))
            report["antenna_diodes"] = dict(cell=ANT_CELL, inst="xant", x=xo, y=ANT_Y, nets=list(ANT_NETS), pitch=ANT_PITCH,
                                            diode_um2=round(ANT_W * ANT_H, 3),
                                            bbox=[xo + b[0] / U, ANT_Y + b[1] / U, xo + b[2] / U, ANT_Y + b[3] / U])
    report["wired"] = wired
    for sub, cell, inst, x, y, arr, limit in PERIPH:
        if SPLIT_ON and sub in SPLIT:                   # parts in rows inside the block's region
            rows, cur, cw = [], [], 0.0
            for part, pat, lim in SPLIT[sub]:
                w_, h_ = size_of(f"{cell}_{part}")
                if cur and cw + SPLIT_GX + w_ > limit + 1e-9:
                    rows.append(cur); cur, cw = [], 0.0
                cw += (SPLIT_GX if cur else 0.0) + w_
                cur.append((part, w_, h_))
            rows.append(cur)
            heights = [max(h_ for _, _, h_ in r) for r in rows]
            total = sum(heights) + SPLIT_GY * (len(rows) - 1)
            y0 = round(OSEL_TOP - total, 3) if inst == "xsel" else y
            yy = y0
            for r, hr in zip(rows, heights):
                xx = x
                for part, w_, h_ in r:
                    pc = f"{cell}_{part}"
                    b = bbox_of(pc)
                    put(pc, f"{inst}_{part}", grid(xx) - b[0] / U, grid(yy) - b[1] / U, "periphery")
                    if WIRING and periph_wired(f"{sub}_{part}", pc):
                        tuses.append(("W_" + pc, f"w{inst}_{part}", um(grid(xx) - b[0] / U), um(grid(yy) - b[1] / U)))
                        wired.append(f"{inst}_{part}")
                    xx += w_ + SPLIT_GX
                yy += hr + SPLIT_GY
            print(f"  {sub}: {len(SPLIT[sub])} parts in {len(rows)} rows, x {x:.2f}.., y {y0:.2f}..{y0 + total:.2f}")
            continue
        b = bbox_of(cell)
        if inst == "xsel" and sub in BLOCK_SPREAD:     # spread selector: top edge fixed, grows downwards
            y = round(OSEL_TOP - size_of(cell)[1], 3)
        put(cell, inst, x - b[0] / U, y - b[1] / U, "periphery")
        if WIRING and periph_wired(sub, cell):       # internal wiring of the block (route_block.py)
            tuses.append(("W_" + cell, "w" + inst, um(x - b[0] / U), um(y - b[1] / U)))
            wired.append(inst)
    tw, th = size_of(TIELO[1])
    tb = bbox_of(TIELO[1])
    for bus in ("uio_out", "uio_oe"):
        for i in range(8):
            px = pin_x(tlabels, f"{bus}[{i}]")
            x = round((px - tw / 2) / 0.005) * 0.005
            put(TIELO[1], f"xt_{bus}{i}", x - tb[0] / U, TIELO[2] - th - tb[1] / U, "periphery")
            if WIRING and periph_wired("tielo", TIELO[1]):
                tuses.append(("W_" + TIELO[1], f"wxt_{bus}{i}", um(x - tb[0] / U), um(TIELO[2] - th - tb[1] / U)))

    # ---- markers on the comment layer (not written to GDS): Metal5 stripes of the Tiny Tapeout power grid, reserved areas
    cm = tl.setdefault("comment", [])
    for (y1, y2, net) in STRIPES:
        y1, y2 = max(y1, 0.0), min(y2, TILE_H)
        cm.append((0, um(y1), um(TILE_W), um(y2)))
        tlabels += label("comment", um(2.0), um(y1), um(40.0), um(y2), f"TT_METAL5_{net}", 400)
    for (name, x1, y1, x2, y2) in RESERVED:
        cm.append((um(x1), um(y1), um(x2), um(y2)))
        tlabels += label("comment", um(x1), um(y1), um(x2), um(y2), name, 400)
    write_mag(TOP, tl, tuses, tlabels, tprops)

    # ---- every schematic transistor placed exactly once?
    if placed != expected:
        for key in sorted(set(placed) | set(expected)):
            if placed[key] != expected[key]:
                print("  MISMATCH", key, "schematic", expected[key], "placed", placed[key])
        sys.exit("placed devices differ from the schematic")
    report["expected_fingers"] = [[*k, v] for k, v in sorted(expected.items())]
    report["mom_caps_per_pixel"] = {PIXEL[k][1]: len(report["cells"][PIXEL[k][1]]["caps"]) for k in "ABC"}
    json.dump(report, open("placement.json", "w"), indent=1)
    nfing = sum(expected.values())
    ncap = sum(9 * v for v in report["mom_caps_per_pixel"].values())
    print(f"wrote {TOP}.mag: {len(tuses)} instances; {nfing} transistor fingers = the schematic's, "
          f"{ncap} MOM capacitors, 27 photodiodes; "
          + ("nothing connected" if not wired else f"wiring of {len([w for w in wired if w != 'bus'])} pixel columns"
             + (" + row buses and trunk" if "bus" in wired else "") + " included (periphery blocks not wired)"))


if __name__ == "__main__":
    main()
