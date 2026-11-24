#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Vorctis Digital. Research and educational use; not a product.
"""
gen_tile.py -- placement-only Magic layout of the DAVIS Tiny Tapeout tile (GF180, gf180mcuD).

    make gen        (= python3 gen_tile.py, in the mag/ folder, PDK_ROOT and PDK set: sak-pdk gf180mcuD)

Floorplan revision 3: three interleaved 3x3 lattices (A standard DAVIS, B classic DVS, C high-sensitivity DAVIS),
82.32 um pitch both ways = the pitch of the Tiny Tapeout Metal5 power grid. Every pixel is a vertical column:

        amplifier capacitors          (MOM, Metal1-4)
        transistors                   (NMOS cluster left, PMOS cluster right; under the Metal5 stripes)
        photoreceptor capacitors
        photodiode                    (centred in the open window between the Metal5 stripes)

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
import json, os, re, subprocess, sys, zlib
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
CAP_DENS = 0.55                                 # fF/um2 used to reserve capacitor area (Magic extracts 0.66-0.75)
CG = 0.6                                        # capacitor to capacitor
SMALL_H = 3.4                                   # lowest sensible height of a small finger capacitor
MIN_CAP_H = 2.0                                 # four fingers across (1.96 um): the smallest capacitor drawn
PRC = ("Cg", "Cc")                              # photoreceptor capacitors: between the diode and the transistors
MOS_CAPS = {"Cs": ("n", 2.0, 2.0)}              # 16 fF storage capacitor drawn as an NMOS 2/2 (gate capacitor)
Y_TR = HW + 0.29                                # transistors start just under the stripe edge: +18.60 from the window centre
H_TR = 28.0                                     # height reserved for the transistors (= Metal4 row-bus band, added when routing)
Y_AMP = Y_TR + H_TR + 1.5                       # amplifier capacitors start: +48.10
WELL_SP = 1.4                                   # NMOS p+ ring to PMOS n-well

# periphery: (schematic subcircuit, layout cell, top instance, x, y, arrangement, limit in um)
#   stack = NMOS cluster below the PMOS cluster, at most `limit` wide;  side = NMOS left of PMOS, at most `limit` tall
PERIPH = [
    ("amux32",     "B_amux32",     "xmux",  104.0,   4.0, "stack", 72.0),
    ("biasgen",    "B_biasgen",    "xbias", 205.0,   4.0, "side",  27.4),
    ("obuf",       "B_obuf",       "xbuf",  262.0,   4.0, "side",  17.4),
    ("emu_mirror", "B_emu_mirror", "xemu",  303.0,   4.0, "side",  12.0),
    ("osel8",      "B_osel8",      "xsel",  266.0, 271.0, "stack", 78.6),
]
TIELO = ("tielo", "B_tielo", 322.3)             # 16 tie-low cells under the uio_out / uio_oe pins; top edge at y = 322.3
RESERVED = [                                    # empty areas kept for later blocks (comment layer only)
    ("AER_READOUT_SLOT", 266.0, 74.0, 344.6, 268.0),
    ("C_DIVIDERS_RESERVED", 180.0, 4.0, 200.0, 16.0),
    ("BIAS_CONTROL_TRUNK_M3", 255.5, 62.0, 265.0, 312.0),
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
    return f"D_{kind}_{f(w)}_{f(l)}_m{nf}_g0"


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


def stamp_of(cell):
    for s in open(cell + ".mag"):
        if s.startswith("timestamp"):
            return int(s.split()[1])
    return 0


def write_mag(name, layers=None, uses=None, labels=None, props=None):
    """uses: (cell, inst, x, y) in file units = position of the child's origin. The timestamp is derived from the
    content, so regenerating an unchanged cell rewrites an identical file."""
    body = []
    for lay, rects in (layers or {}).items():
        if not rects:
            continue
        body.append(f"<< {lay} >>")
        for r in rects:
            body.append("rect %d %d %d %d" % tuple(r))
    for (cell, inst, x, y) in (uses or []):
        body.append(f"use {cell}  {inst}")
        body.append(f"timestamp {stamp_of(cell)}")
        body.append(f"transform 1 0 {x} 0 1 {y}")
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
    lands on them. Widen every such pad to M1_MIN_AREA: gate pads symmetrically, source/drain pads away from the gate.
    Returns the number of pads widened."""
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
    add = []
    for g in groups.values():
        x1, y1 = min(r[0] for r, _ in g), min(r[1] for r, _ in g)
        x2, y2 = max(r[2] for r, _ in g), max(r[3] for r, _ in g)
        if (x2 - x1) * (y2 - y1) >= M1_MIN_AREA * U * U:
            continue
        need = -(-int(M1_MIN_AREA * U * U) // (y2 - y1))            # width in file units
        if any(lay == "polycontact" for _, lay in g):
            half = -(-need // 2)
            cx = (x1 + x2) // 2
            add += [(cx - half, y1, x1, y2), (x2, y1, cx + half, y2)]
        elif x1 + x2 < 0:
            add.append((x2 - need, y1, x1, y2))
        else:
            add.append((x2, y1, x1 + need, y2))
    if add:
        lines = open(name + ".mag").read().split("\n")
        i = lines.index("<< metal1 >>") + 1
        lines[i:i] = ["rect %d %d %d %d" % r for r in add]
        open(name + ".mag", "w").write("\n".join(lines))
        _BB.pop(name, None)
    return len(groups) - sum(1 for g in groups.values()
                             if (max(r[2] for r, _ in g) - min(r[0] for r, _ in g)) * (max(r[3] for r, _ in g) - min(r[1] for r, _ in g)) >= M1_MIN_AREA * U * U)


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


def mkmom(cap_f, w, h):
    """MOM finger capacitor on metal1..4 filling at most w x h um. Fingers run along the longer side; plate A's
    bus bar closes one end of the fingers, plate B's the other (bars ACROSS the finger ends), via stacks on the
    bars. Returns (cell name, actual w, actual h, fingers). The cell origin is its lower-left corner."""
    fw = fs = 0.28      # finger width / spacing (metal2..4 minimum)
    bb = 0.40           # bus bar
    horiz = w > h       # fingers along x
    a, b = (h, w) if horiz else (w, h)                  # a = across the fingers, b = along them
    a = int(a / 0.005 + 1e-6) * 0.005; b = int(b / 0.005 + 1e-6) * 0.005
    nf = int(round((a + fs) / (fw + fs), 6))
    A = nf * (fw + fs) - fs
    if nf < 4 or b < 2 * bb + 2 * fs + 0.5:
        sys.exit(f"capacitor {cap_f} fF: footprint {w:.2f} x {h:.2f} um too small")
    name = f"D_mom_{f(cap_f)}f_{um(w)}x{um(h)}"
    rects = {m: [] for m in ("metal1", "metal2", "metal3", "metal4")}
    for m in rects:
        L = rects[m]
        L.append((0, 0, A, bb))                         # bar A
        L.append((0, b - bb, A, b))                     # bar B
        for i in range(nf):
            x = i * (fw + fs)
            L.append((x, 0, x + fw, b - bb - fs) if i % 2 == 0 else (x, bb + fs, x + fw, b))
    for v in ("via1", "via2", "via3"):
        rects[v] = [(0.5, 0.05, A - 0.5, bb - 0.05), (0.5, b - bb + 0.05, A - 0.5, b - 0.05)]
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


def pack_to_height(devs, hmax):
    """narrowest arrangement not taller than hmax: rows or columns, in schematic order or sorted by size.
    Schematic order in rows is kept whenever it costs no width."""
    def rows(lst):
        w = max(d[2] for d in lst)
        while True:
            r = fill_rows(lst, w)
            if r[2] <= hmax + 1e-9:
                return r
            w += 0.05
    if max(d[3] for d in devs) > hmax + 1e-9:
        sys.exit(f"a device is taller than the {hmax:.2f} um available")
    by_h = sorted(devs, key=lambda d: (-d[3], -d[2], d[0]))
    by_w = sorted(devs, key=lambda d: (-d[2], -d[3], d[0]))
    cands = [rows(devs), rows(by_h), fill_cols(devs, hmax), fill_cols(by_w, hmax)]
    best = min(c[1] for c in cands)
    return next(c for c in cands if c[1] <= best + 1e-9)


def cluster(kind, devs, x0, y0, layers, uses, wmax=None, hmax=None, rep=None):
    """Places the transistors of one kind and draws one tap ring round them (p+ for NMOS; n+ inside a shared n-well
    for PMOS). (x0, y0) = lower-left corner of everything drawn (n-well for PMOS, ring diffusion for NMOS).
    Returns (w, h) of that outline."""
    e, em = 0.07, 0.06                                  # diffusion / metal1 surround of the ring contacts
    wm = WELL_MARGIN if kind == "p" else e              # outline to the ring contact
    extra = 2 * (RING_T + RING_GAP + wm)
    lst = [(inst, cell) + size_of(cell) for inst, cell in devs]
    if hmax is not None:
        place, gw, gh = pack_to_height(lst, hmax - extra)
    else:
        place, gw, gh = fill_rows(lst, wmax - extra)
    ox1, oy1 = x0 + wm, y0 + wm                         # ring contact outline
    xs, ys = ox1 + RING_T + RING_GAP, oy1 + RING_T + RING_GAP
    for inst, cell, dx, dy in place:
        bb = bbox_of(cell)
        uses.append((cell, inst, um(xs + dx) - bb[0], um(ys + dy) - bb[1]))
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
        rep.append((f"{'NMOS' if kind == 'n' else 'PMOS'} x{len(lst)}", kind, x0, y0, w, h))
    return w, h


def cluster_size(kind, devs, hmax):
    """outline (w, h) the cluster would take, without drawing it"""
    return cluster(kind, devs, 0.0, 0.0, {}, [], hmax=hmax)


# ---------------------------------------------------------------------------- pixel columns
def cap_area(c):
    return c / CAP_DENS * (1.25 if c <= 20 else 1.0)    # small capacitors lose more of their area to the bus bars


def mkcolumn(k, subs, report):
    """one pixel as a vertical column; cell origin = (left edge of the column, centre of the Metal5 window)"""
    sub, cell, pre = PIXEL[k]
    W = COLW[k]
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
    nl = [(i, devname(kd, w, l, nf)) for i, kd, w, l, nf in alld if kd == "n"]
    pl = [(i, devname(kd, w, l, nf)) for i, kd, w, l, nf in alld if kd == "p"]
    layers, uses, rep, capinfo = {}, [], [], []
    # photodiode, centred
    pdb = bbox_of("D_pd_8x8")
    pw_, ph_ = size_of("D_pd_8x8")
    uses.append(("D_pd_8x8", dio[0], um((W - pw_) / 2) - pdb[0], um(-ph_ / 2) - pdb[1]))
    rep.append(("PD", "pd", (W - pw_) / 2, -ph_ / 2, pw_, ph_))
    y_prc = ph_ / 2 + 1.5

    def cap(name, x, y, w, h, align="l"):
        c = mom[name]
        cname, aw, ah, nf = mkmom(c, w, h)
        xx = grid(x if align == "l" else x + w - aw)
        y = grid(y)
        uses.append((cname, name, um(xx), um(y)))
        rep.append((name, "cap", xx, y, aw, ah))
        capinfo.append((name, c, cname, aw, ah, nf))
    # photoreceptor capacitors in one row above the diode; a 2 um slot between them is left for the diode wire
    pr = [(n, cap_area(mom[n])) for n in PRC]
    h = max(SMALL_H if k != "C" else 2.4, sum(a for _, a in pr) / (W - 2.0 - CG * (len(pr) - 1)))
    cap(pr[0][0], 0.0, y_prc, pr[0][1] / h, h)
    cap(pr[1][0], W - pr[1][1] / h, y_prc, pr[1][1] / h, h, "r")
    assert y_prc + h <= Y_TR - 1.0, (k, y_prc + h)
    # transistors: NMOS cluster at the left edge, PMOS cluster at the right edge
    nw, nh = cluster("n", nl, 0.0, Y_TR, layers, uses, hmax=H_TR, rep=rep)
    pw, ph = cluster_size("p", pl, H_TR)
    if nw + pw + WELL_SP > W + 1e-6:
        sys.exit(f"pixel {k}: transistor clusters {nw:.2f} + {pw:.2f} + {WELL_SP} um do not fit the {W} um column")
    cluster("p", pl, W - pw, Y_TR, layers, uses, hmax=H_TR, rep=rep)
    # amplifier capacitors
    rest = sorted([(n, cap_area(c)) for n, c in mom.items() if n not in PRC and n != "C1"], key=lambda t: (-t[1], t[0]))
    a1 = cap_area(mom["C1"])
    if len(rest) == 1:                                  # C1 and C2 side by side in one row
        h1 = (a1 + rest[0][1]) / (W - CG)
        cap("C1", 0.0, Y_AMP, a1 / h1, h1)
        cap(rest[0][0], W - rest[0][1] / h1, Y_AMP, rest[0][1] / h1, h1, "r")
    else:                                               # C1 full width; above it the large ones side by side and the
        h1 = a1 / W                                     # small ones (10 fF and less) stacked in one column at the right
        cap("C1", 0.0, Y_AMP, W, h1)
        y = Y_AMP + h1 + CG
        big = [(n, a) for n, a in rest if mom[n] > 10]
        small = [(n, a) for n, a in rest if mom[n] <= 10]
        ns = len(small)
        hr = max(SMALL_H, ns * MIN_CAP_H + (ns - 1) * CG)
        while True:
            hs = (hr - (ns - 1) * CG) / ns if ns else 0.0
            ws = max(a for _, a in small) / hs if ns else 0.0
            if sum(a / hr for _, a in big) + CG * len(big) + ws <= W + 1e-9:
                break
            hr += 0.05
        x = 0.0
        for n, a in big:
            cap(n, x, y, a / hr, hr)
            x += a / hr + CG
        for i, (n, a) in enumerate(small):
            cap(n, W - ws, y + i * (hs + CG), a / hs, hs, "r")
    write_mag(cell, layers, uses)
    top = max(b[3] + b[5] for b in rep)
    print(f"  column {cell:14s} {W:5.2f} um wide, -{ph_ / 2:.2f} .. +{top:.2f} um about the window centre; "
          f"NMOS {len(nl)} in {nw:.2f} x {nh:.2f}, PMOS {len(pl)} in {pw:.2f} x {ph:.2f}, {len(mom)} MOM caps")
    report["cells"][cell] = dict(kind=k, subckt=sub, width=W, blocks=rep, caps=capinfo, devices=[list(d) for d in alld],
                                 nmos=[i for i, _ in nl], pmos=[i for i, _ in pl])
    return alld


# ---------------------------------------------------------------------------- periphery blocks
def mkblock(sub, cell, arrangement, limit, subs, report):
    devs = split_fingers(flatten(subs, sub)[0])
    nl = [(i, devname(kd, w, l, nf)) for i, kd, w, l, nf in devs if kd == "n"]
    pl = [(i, devname(kd, w, l, nf)) for i, kd, w, l, nf in devs if kd == "p"]
    layers, uses, rep = {}, [], []
    kw = dict(wmax=limit) if arrangement == "stack" else dict(hmax=limit)
    nw, nh = cluster("n", nl, 0.0, 0.0, layers, uses, rep=rep, **kw)
    if pl:
        if arrangement == "stack":
            cluster("p", pl, 0.0, nh + WELL_SP, layers, uses, rep=rep, **kw)
        else:
            cluster("p", pl, nw + WELL_SP, 0.0, layers, uses, rep=rep, **kw)
    write_mag(cell, layers, uses)
    w, h = size_of(cell)
    print(f"  block  {cell:14s} {w:6.2f} x {h:6.2f} um  (NMOS {len(nl)}, PMOS {len(pl)})")
    report["cells"][cell] = dict(subckt=sub, blocks=rep, devices=[list(d) for d in devs])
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
    for need in (NETLIST, TEMPLATE_DEF, "tcl/tt-analog-draw.tcl", RC):
        if not os.path.exists(need):
            sys.exit(f"{need} not found")
    subs = read_netlist(NETLIST)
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
    needed = {devname(kd, w, l, nf): (kd, w, l, nf) for inst, kd, w, l, nf in top_devs}
    needed.update({devname(*v, 1): (*v, 1) for v in MOS_CAPS.values()})
    for name, (kd, w, l, nf) in sorted(needed.items()):
        mkdev(name, kd, w, l, nf)
    mkpd("D_pd_8x8", PD_W, PD_W)

    print("pixel columns")
    placed = Counter()
    per_cell = {}
    for k in "ABC":
        per_cell[PIXEL[k][1]] = mkcolumn(k, subs, report)
    print("periphery blocks")
    for sub, cell, inst, x, y, arr, limit in PERIPH:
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
                put(cell, f"{pre}{3 * r + c}", X0 + c * PITCH + COLX[k], WC[r], "pixels", kind=k, row=r, col=c)
    for sub, cell, inst, x, y, arr, limit in PERIPH:
        b = bbox_of(cell)
        put(cell, inst, x - b[0] / U, y - b[1] / U, "periphery")
    tw, th = size_of(TIELO[1])
    tb = bbox_of(TIELO[1])
    for bus in ("uio_out", "uio_oe"):
        for i in range(8):
            px = pin_x(tlabels, f"{bus}[{i}]")
            x = round((px - tw / 2) / 0.005) * 0.005
            put(TIELO[1], f"xt_{bus}{i}", x - tb[0] / U, TIELO[2] - th - tb[1] / U, "periphery")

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
          f"{ncap} MOM capacitors, 27 photodiodes; nothing connected")


if __name__ == "__main__":
    main()
