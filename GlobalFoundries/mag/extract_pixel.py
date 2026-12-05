#!/usr/bin/env python3
"""Parasitic extraction of one routed pixel column:   python3 extract_pixel.py A

 1. builds L_<cell> = pixel + wiring + one label per schematic net (kept: it is also the cell to open in Magic to look
    at a wired pixel, `make view-A`), flattens it and lets Magic extract it with all capacitances (to substrate and
    between nets); wire resistance is NOT extracted
 2. writes ../ver/lib/layout_<kind>.spice: the pixel as it is drawn (transistors with their drawn source/drain areas,
    every wiring and capacitor capacitance), with the same pins as the schematic pixel. The photodiode is added from
    the schematic (Magic does not extract it as a device); the emulator sink that lives in the column is tied off.
    A second subcircuit <sub>_sch wraps the schematic pixel with the same tied-off emulator sink, for comparison.
 3. writes parasitics_<kind>.json and prints the tables: capacitors against their schematic value, and for every net
    the capacitance to ground and to its strongest neighbours
"""
import json
import os
import re
import sys
from collections import defaultdict

import gen_tile as g
import route_pixel as rp
import capfix

CHK = "_chk"
U = 200

EXT_TCL = """set project [lindex $argv $argc-1]
load $project.mag
select top cell
expand
flatten -dotoplabels flat_par
load flat_par
select top cell
extract do local
extract all
ext2spice hierarchy off
ext2spice format ngspice
ext2spice scale off
ext2spice cthresh 0
ext2spice rthresh infinite
ext2spice subcircuit top off
ext2spice -o %s
quit -noprompt
"""


def san(net):
    return net.replace(".", "_")


def val(x):
    return g.spice_val(x)


def main(kind):
    info = json.load(open(f"wiring_{kind}.json"))
    cell, wir = info["cell"], info["wiring"]
    sub = g.PIXEL[kind][0]
    if info.get("failed") or info.get("placement_stamp") != g.stamp_of(cell):
        sys.exit("the wiring is incomplete or does not belong to the present placement")
    # ---- 1. labelled copy, flatten, extract
    src = open(cell + ".mag").read().rstrip().split("\n")
    use = [f"use {wir}  wiring", f"timestamp {g.stamp_of(wir)}", "transform 1 0 0 0 1 0", "box %d %d %d %d" % tuple(g.bbox_of(wir))]
    lab, done = [], set()
    for pname, d in sorted(info["pins"].items(), key=lambda t: (t[1]["layer"] != "metal1", t[0])):
        if d["net"] in done:
            continue
        done.add(d["net"])
        x, y = int(round(d["at"][0] * U)), int(round(d["at"][1] * U))
        lab.append(f"flabel {d['layer']} s {x} {y} {x + 1} {y + 1} 0 FreeSans 20 0 0 0 {san(d['net'])}")
    open(f"L_{cell}.mag", "w").write("\n".join(src[:-1] + use + ["<< labels >>"] + lab + ["<< end >>"]) + "\n")
    os.makedirs(CHK, exist_ok=True)
    raw = f"{CHK}/{cell}_par.spice"
    # corrected capacitance rules (Magic 8.3.679-8.3.692 sidewall bug, open_pdks 1.0.622 values); CAPFIX=0 = off
    tech, capinfo = capfix.tech_file(g.PDK_ROOT, g.PDK, CHK, g.MAGIC)
    pre = f"tech load {os.path.abspath(tech)} -noprompt\n" if tech else ""
    open(f"{CHK}/pxpar.tcl", "w").write(pre + EXT_TCL % raw)
    log = g.magic_run(f"{CHK}/pxpar.tcl", "L_" + cell)
    open(f"{CHK}/pxpar.log", "w").write(log)
    for fn in os.listdir("."):
        if fn.endswith(".ext") or fn.startswith("flat_par"):
            os.replace(fn, f"{CHK}/{fn}")
    if not os.path.exists(raw):
        sys.exit("extraction failed:\n" + log[-1500:])
    # ---- 2. parse
    lines, cur = [], ""
    for s in open(raw):
        s = s.rstrip("\n")
        if s.startswith("+"):
            cur += " " + s[1:].strip()
        else:
            if cur:
                lines.append(cur)
            cur = s
    if cur:
        lines.append(cur)
    devs = [s for s in lines if s[:1] in "Xx"]
    caps = [s.split() for s in lines if s[:1] in "Cc"]
    nets = {san(n) for n in info["nets"]} | {"VDD", "VSS"}
    nodes = set()
    for s in devs:
        nodes.update(s.split()[1:5])
    for c in caps:
        nodes.update(c[1:3])
    gnd = {"VSS", "VSUBS", "0"}
    stray = sorted(n for n in nodes if n not in nets and n not in gnd)
    # ---- capacitances per net
    to_gnd, pair = defaultdict(float), defaultdict(float)
    for c in caps:
        a, b, v = c[1], c[2], val(c[3]) * 1e15
        a, b = ("VSS" if a in gnd else a), ("VSS" if b in gnd else b)
        if a == b:
            continue
        if "VSS" in (a, b):
            to_gnd[b if a == "VSS" else a] += v
        else:
            pair[tuple(sorted((a, b)))] += v
    # designed capacitors: plate nets from the schematic
    devs_s, caps_s, dio, ports = rp.pixel_devices(kind)
    subs = g.read_netlist(g.NETLIST)
    cval = {n.split("_")[-1]: c for n, c in g.flatten(subs, sub)[1]}
    design = []
    for name, (n1, n2) in sorted(caps_s.items()):
        a, b = san(n1), san(n2)
        got = to_gnd[b if a == "VSS" else a] if "VSS" in (a, b) else pair[tuple(sorted((a, b)))]
        design.append(dict(name=name, nets=[a, b], schematic_fF=cval.get(name), layout_fF=round(got, 2),
                           note="to ground: includes the wiring of the net" if "VSS" in (a, b) else ""))
    designed_pairs = {tuple(sorted(d["nets"])) for d in design}
    per_net = {}
    for n in sorted(nets - {"VSS"}):
        nb = sorted(((v, (p[0] if p[1] == n else p[1])) for p, v in pair.items() if n in p), reverse=True)
        per_net[n] = dict(to_ground_fF=round(to_gnd.get(n, 0.0), 2), to_other_nets_fF=round(sum(v for v, _ in nb), 2),
                          strongest=[[o, round(v, 2)] for v, o in nb[:4]],
                          wiring_only_other_fF=round(sum(v for v, o in nb if tuple(sorted((n, o))) not in designed_pairs), 2))
    # ---- 3. netlist for the simulator
    emu = [p for p in ("EMU_SRC", "EMU_EN", "STEP") if p in nets]
    out = [f"* Pixel {kind} as drawn: Magic extraction of {cell} + {wir} (transistors, all capacitances; no wire resistance)",
           f"* {len(devs)} transistor fingers, {len(caps)} capacitances. Photodiode from the schematic. Emulator sink tied off.",
           f".subckt {sub}_lay {' '.join(ports)}"]
    out += devs
    out += [" ".join(["C%d" % i, c[1] if c[1] not in gnd else "VSS", c[2] if c[2] not in gnd else "VSS", c[3]]) for i, c in enumerate(caps)]
    out.append(f"D1 {san(dio[0])} {san(dio[1])} diode_nw2ps_03v3 area='8u * 8u ' pj='2*8u + 2*8u ' m=1")
    out += [f"Vtie_{p} {p} VSS 0" for p in emu]
    out.append(".ends")
    eports = subs_ports(g.SINK)
    out += ["", "* the schematic pixel (same elements as the schematic subcircuit) with the same tied-off emulator sink,",
            "* for a like-for-like comparison", f".subckt {sub}_sch {' '.join(ports)}"]
    out += list(subs[sub])
    out.append(f"xe {' '.join(eports)} {g.SINK}")
    out += [f"Vtie_{p} {p} VSS 0" for p in eports if p not in ports]
    out.append(".ends")
    os.makedirs("../ver/lib", exist_ok=True)
    open(f"../ver/lib/layout_{kind}.spice", "w").write("\n".join(out) + "\n")
    res = dict(kind=kind, cell=cell, subckt=sub, magic=capinfo["magic"], capfix=capinfo, transistors=len(devs), capacitances=len(caps), unnamed_nodes=stray,
               designed_capacitors=design, nets=per_net,
               xnode=next((n for n in sorted(nets) if n.endswith("_X") or n == "X"), None))
    json.dump(res, open(f"parasitics_{kind}.json", "w"), indent=1)
    # ---- report
    print(f"Pixel {kind}: {len(devs)} transistor fingers, {len(caps)} capacitances extracted; unnamed nodes: {stray or 'none'}")
    print("  capacitor   between           schematic   layout    ratio")
    for d in design:
        r = d["layout_fF"] / d["schematic_fF"] if d["schematic_fF"] else float("nan")
        print(f"  {d['name']:10s}  {d['nets'][0] + ' / ' + d['nets'][1]:16s}  {d['schematic_fF']:7.1f} fF  {d['layout_fF']:7.1f} fF  {r:5.2f}  {d['note']}")
    print("  net          to ground   to other nets (without its own capacitors)   strongest neighbours")
    for n, d in sorted(per_net.items(), key=lambda t: -(t[1]["to_ground_fF"] + t[1]["wiring_only_other_fF"])):
        print(f"  {n:10s}  {d['to_ground_fF']:8.2f} fF  {d['wiring_only_other_fF']:8.2f} fF   " + ", ".join(f"{o} {v:.1f}" for o, v in d["strongest"]))
    print(f"wrote ../ver/lib/layout_{kind}.spice and parasitics_{kind}.json")


def subs_ports(name):
    return g.read_ports(g.NETLIST)[name]


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "A")
