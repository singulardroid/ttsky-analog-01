#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Vorctis Digital. Research and educational use; not a product. Third-party patents: see ../../PATENTS.md (repo root of ~/work/davis).
"""
Minimal writer for xschem .sch / .sym files (GF180MCU-D symbols).

Every device terminal gets a short wire stub ending in a lab_pin with the net
name, so nets connect by name (xschem joins equal lab_pin labels). Cell pins
are ipin/opin/iopin symbols with the same label.  This keeps the generated
schematics readable and makes them easy to diff.

Used by build_schematics.py.  You never have to run it to use the
schematics: the .sch/.sym files are committed next to it.
"""

HEADER = "v {xschem version=3.4.4 file_version=1.2}\n"

NFET = "symbols/nfet_03v3.sym"
PFET = "symbols/pfet_03v3.sym"

# pin offsets (rot=0, flip=0) of the symbols we use
PINS = {
    NFET: {"D": (20, -30), "G": (-20, 0), "S": (20, 30), "B": (20, 0)},
    PFET: {"S": (20, -30), "G": (-20, 0), "D": (20, 30), "B": (20, 0)},
    "symbols/diode_nw2ps_03v3.sym": {"p": (0, -30), "m": (0, 30)},
    "symbols/cap_nmos_03v3.sym": {"G": (0, -30), "B": (0, 30)},
    "vsource.sym": {"p": (0, -30), "m": (0, 30)},
    "isource.sym": {"p": (0, -30), "m": (0, 30)},
    "ammeter.sym": {"plus": (0, -30), "minus": (0, 30)},
    "res.sym": {"P": (0, -30), "M": (0, 30)},
    "capa.sym": {"p": (0, -30), "m": (0, 30)},
}


def fet_props(name, model, W, L, m=1):
    return (f"name={name}\nL={L}u\nW={W}u\nnf=1\nm={m}\n"
            "ad=\"'int((nf+1)/2) * W/nf * 0.18u'\"\n"
            "pd=\"'2*int((nf+1)/2) * (W/nf + 0.18u)'\"\n"
            "as=\"'int((nf+2)/2) * W/nf * 0.18u'\"\n"
            "ps=\"'2*int((nf+2)/2) * (W/nf + 0.18u)'\"\n"
            "nrd=\"'0.18u / W'\" nrs=\"'0.18u / W'\"\n"
            f"sa=0 sb=0 sd=0\nmodel={model}\nspiceprefix=X")


class Sch:
    def __init__(self, title=""):
        self.lines = []
        self.n_lab = 0
        if title:
            self.text(title, -400, -700, size=0.6, layer=4)

    # ------------------------------------------------------------ primitives
    def wire(self, x1, y1, x2, y2, net):
        self.lines.append(f"N {x1} {y1} {x2} {y2} {{lab={net}}}")

    def text(self, s, x, y, size=0.3, layer=None):
        s = s.replace("{", "\\{").replace("}", "\\}")
        attr = f"layer={layer}" if layer is not None else ""
        self.lines.append(f"T {{{s}}} {x} {y} 0 0 {size} {size} {{{attr}}}")

    def comp(self, sym, x, y, props, rot=0, flip=0):
        self.lines.append(f"C {{{sym}}} {x} {y} {rot} {flip} {{{props}}}")

    def label(self, x, y, net, side):
        """lab_pin at (x,y); side = direction the stub points (text goes there)."""
        self.n_lab += 1
        rot, flip = {"L": (0, 0), "R": (0, 1), "U": (3, 1), "D": (1, 1)}[side]
        self.comp("lab_pin.sym", x, y, f"name=l{self.n_lab} sig_type=std_logic lab={net}", rot, flip)

    # ----------------------------------------------------- device + stubs
    def dev(self, sym, x, y, props, nets, flip=0, stub=40):
        """place a symbol and connect each pin to a named net via stub+label"""
        self.comp(sym, x, y, props, 0, flip)
        for pin, (px, py) in PINS[sym].items():
            if pin not in nets:
                continue
            if flip:
                px = -px
            ax, ay = x + px, y + py
            if abs(px) >= abs(py) and px != 0:
                side = "R" if px > 0 else "L"
            else:
                side = "D" if py > 0 else "U"
            dx, dy = {"R": (stub, 0), "L": (-stub, 0), "U": (0, -stub), "D": (0, stub)}[side]
            self.wire(ax, ay, ax + dx, ay + dy, nets[pin])
            self.label(ax + dx, ay + dy, nets[pin], side)

    def nfet(self, name, x, y, D, G, S, B, W, L, m=1, flip=0):
        self.dev(NFET, x, y, fet_props(name, "nfet_03v3", W, L, m), dict(D=D, G=G, S=S, B=B), flip)

    def pfet(self, name, x, y, D, G, S, B, W, L, m=1, flip=0):
        self.dev(PFET, x, y, fet_props(name, "pfet_03v3", W, L, m), dict(D=D, G=G, S=S, B=B), flip)

    def two(self, sym, name, x, y, top, bot, extra=""):
        pins = list(PINS[sym])
        props = f"name={name}" + (f"\n{extra}" if extra else "")
        self.dev(sym, x, y, props, {pins[0]: top, pins[1]: bot})

    def pin(self, kind, net, x, y):
        """kind: ipin / opin / iopin.  Stub goes right for ipin, left for opin."""
        self.comp(f"{kind}.sym", x, y, f"name=p_{net} lab={net}")
        if kind == "opin" or (kind == "iopin" and x > 0):
            self.wire(x - 30, y, x, y, net)
            self.label(x - 30, y, net, "L")
        else:
            self.wire(x, y, x + 30, y, net)
            self.label(x + 30, y, net, "R")

    def inst(self, sym, name, x, y, pins_left, pins_right, nets, extra=""):
        """instance of a generated cell symbol (see make_sym), pins named"""
        props = f"name={name}" + (f"\n{extra}" if extra else "")
        self.comp(sym, x, y, props)
        for i, p in enumerate(pins_left):
            yy = y - 10 * (len(pins_left) - 1) + 20 * i
            self.wire(x - 150, yy, x - 200, yy, nets[p])
            self.label(x - 200, yy, nets[p], "L")
        for i, p in enumerate(pins_right):
            yy = y - 10 * (len(pins_right) - 1) + 20 * i
            self.wire(x + 150, yy, x + 200, yy, nets[p])
            self.label(x + 200, yy, nets[p], "R")

    def gnd(self, x, y):
        self.comp("gnd.sym", x, y, "name=l0 lab=0")

    def code(self, name, x, y, value, shown=True, tcleval=False):
        sym = "code_shown.sym" if shown else "code.sym"
        fmt = '\nformat="tcleval( @value )"' if tcleval else ""
        value = value.replace('"', '\\"')
        self.comp(sym, x, y, f"name={name} only_toplevel=false{fmt}\nvalue=\"{value}\"")

    def save(self, path):
        with open(path, "w") as f:
            f.write(HEADER + "G {}\nK {}\nV {}\nS {}\nE {}\n")
            f.write("\n".join(self.lines) + "\n")


def make_sym(path, name, pins_left, pins_right, dirs):
    """box symbol, pins_left top->bottom on the left, pins_right on the right.
    Pin spacing 20, matches Sch.inst()."""
    nl, nr = len(pins_left), len(pins_right)
    h = 10 * max(nl, nr) + 10
    out = [HEADER.rstrip(),
           "G {}",
           'K {type=subcircuit\nformat="@name @pinlist @symname"\ntemplate="name=x1"\n}',
           "V {}", "S {}", "E {}",
           f"P 4 5 -130 -{h} 130 -{h} 130 {h} -130 {h} -130 -{h} {{}}",
           f"T {{@symname}} -60 -{h + 25} 0 0 0.3 0.3 {{}}",
           f"T {{@name}} 135 -{h + 20} 0 0 0.2 0.2 {{}}"]
    for i, p in enumerate(pins_left):
        y = -10 * (nl - 1) + 20 * i
        out += [f"B 5 -152.5 {y - 2.5} -147.5 {y + 2.5} {{name={p} dir={dirs.get(p, 'in')}}}",
                f"L 4 -150 {y} -130 {y} {{}}",
                f"T {{{p}}} -125 {y - 4} 0 0 0.2 0.2 {{}}"]
    for i, p in enumerate(pins_right):
        y = -10 * (nr - 1) + 20 * i
        out += [f"B 5 147.5 {y - 2.5} 152.5 {y + 2.5} {{name={p} dir={dirs.get(p, 'out')}}}",
                f"L 4 130 {y} 150 {y} {{}}",
                f"T {{{p}}} 125 {y - 4} 0 1 0.2 0.2 {{}}"]
    with open(path, "w") as f:
        f.write("\n".join(out) + "\n")
