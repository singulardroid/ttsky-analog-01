#!/usr/bin/env python3
"""Checks of one routed pixel column (run after route_pixel.py):   python3 check_pixel.py A

 1. Magic DRC, style drc(full): pixel + wiring with their hierarchy, and a flattened copy
 2. Connections: a probe label is put on every pin (transistor pads, guard rings, capacitor plates, photodiode);
    Magic extracts the flattened pixel; pins of one schematic net must end up on one extracted node, pins of
    different nets on different nodes (finds opens and shorts, capacitors and diode included)
 3. Transistors: netgen compares the extracted transistors (type, W, L, the nets on drain/gate/source/body) with the
    schematic (pixel + emulator sink; the capacitors and the photodiode are not devices for Magic and are covered by 2;
    Cs is the NMOS 2/2)
Results: check_pixel_<kind>.txt, working files in _chk/.
"""
import json
import os
import re
import subprocess
import sys
from collections import Counter, defaultdict

import gen_tile as g
import route_pixel as rp

CHK = "_chk"
U = 200
out_lines = []
fails = []


def say(s=""):
    print(s)
    out_lines.append(s)


def check(ok, text):
    say(("   ok    " if ok else "   FAIL  ") + text)
    if not ok:
        fails.append(text)
    return ok


def magic(tcl_text, name, *args):
    os.makedirs(CHK, exist_ok=True)
    path = f"{CHK}/{name}.tcl"
    open(path, "w").write(tcl_text)
    log = g.magic_run(path, *args)
    open(f"{CHK}/{name}.log", "w").write(log)
    return log


DRC_TCL = """set project [lindex $argv $argc-1]
load $project.mag
select top cell
expand
%s
drc euclidean on
drc style drc(full)
drc check
drc catchup
set n 0
foreach {why boxes} [drc listall why] { puts "RULE: $why"; foreach b $boxes { puts "  $b"; incr n } }
puts "DRC errors: $n"
quit -noprompt
"""


def drc(cell):
    say("1. Magic DRC, style drc(full)")
    res = {}
    for name, extra in (("hierarchical", ""), ("flattened", "flatten flat_drc\nload flat_drc\nselect top cell")):
        log = magic(DRC_TCL % extra, "pxdrc_" + name, cell)
        m = re.search(r"DRC errors: (\d+)", log)
        n = int(m.group(1)) if m else -1
        rules, boxes, cur = Counter(), defaultdict(list), None
        for s in log.split("\n"):
            if s.startswith("RULE: "):
                cur = s[6:]
            elif cur and re.match(r"\s+-?\d+ -?\d+ -?\d+ -?\d+$", s):
                rules[cur] += 1
                boxes[cur].append([int(v) / U for v in s.split()])
        check(n == 0, f"{name}: {n} errors" + "".join(f"\n            {c:5d}  {r}   e.g. at {boxes[r][0]}" for r, c in rules.most_common(15)))
        res[name] = dict(errors=n, rules={r: boxes[r] for r in rules})
    return res


def probes(kind, info):
    """check cell X_<cell> = pixel + wiring + one probe label per pin; returns the probe -> (pin, schematic net) map"""
    cell, wir = info["cell"], info["wiring"]
    src = open(cell + ".mag").read().rstrip().split("\n")
    assert src[-1] == "<< end >>" and "<< labels >>" not in src
    use = [f"use {wir}  wiring", f"timestamp {g.stamp_of(wir)}", "transform 1 0 0 0 1 0", "box %d %d %d %d" % tuple(g.bbox_of(wir))]
    want, lab = {}, []
    for n, (pname, d) in enumerate(sorted(info["pins"].items())):
        x, y = int(round(d["at"][0] * U)), int(round(d["at"][1] * U))
        tag = "P%03d" % n
        want[tag] = (pname, d["net"])
        lab.append(f"flabel {d['layer']} s {x} {y} {x + 1} {y + 1} 0 FreeSans 20 0 0 0 {tag}")
    open(f"X_{cell}.mag", "w").write("\n".join(src[:-1] + use + ["<< labels >>"] + lab + ["<< end >>"]) + "\n")
    return want


EXT_TCL = """set project [lindex $argv $argc-1]
load $project.mag
select top cell
expand
flatten -dotoplabels flat_x
load flat_x
select top cell
extract do local
extract all
ext2spice hierarchy off
ext2spice format ngspice
ext2spice scale off
ext2spice cthresh infinite
ext2spice rthresh infinite
ext2spice subcircuit top on
ext2spice -o %s/%s_layout.spice
quit -noprompt
"""


def connections(kind, info, want):
    say("2. connections: every pin on the right net (Magic extraction of the flattened pixel)")
    cell = info["cell"]
    log = magic(EXT_TCL % (CHK, cell), "pxext", "X_" + cell)
    ext = "flat_x.ext"
    if not os.path.exists(ext):
        check(False, "extraction produced no flat_x.ext\n" + log[-1500:])
        return
    par = {}

    def find(a):
        while par.setdefault(a, a) != a:
            par[a] = par[par[a]]
            a = par[a]
        return a
    names = set()
    for s in open(ext):
        t = s.split()
        if t and t[0] in ("node", "substrate"):
            names.add(t[1].strip('"'))
            find(t[1].strip('"'))
        elif t and t[0] == "equiv":
            a, b = t[1].strip('"'), t[2].strip('"')
            names.update((a, b))
            par[find(a)] = find(b)
    for fn in ("flat_x.ext", "flat_x.mag", "flat_drc.mag"):
        if os.path.exists(fn):
            os.replace(fn, f"{CHK}/{fn}")
    missing = [f"{want[t][0]} ({want[t][1]})" for t in want if t not in names]
    check(not missing, f"{len(want) - len(missing)} of {len(want)} probes found on a node" + (": missing " + ", ".join(missing[:12]) if missing else ""))
    node_nets, net_nodes = defaultdict(set), defaultdict(set)
    for t, (pname, net) in want.items():
        if t in names:
            node_nets[find(t)].add(net)
            net_nodes[net].add(find(t))
    opens = {n: v for n, v in net_nodes.items() if len(v) > 1}
    shorts = [sorted(v) for v in node_nets.values() if len(v) > 1]
    detail = ""
    for n, v in sorted(opens.items()):
        parts = [sorted(want[t][0] for t in want if want[t][1] == n and t in names and find(t) == nd) for nd in v]
        detail += f"\n            {n}: " + "  |  ".join(", ".join(p[:6]) + (" ..." if len(p) > 6 else "") for p in parts)
    check(not opens, f"opens: {len(opens)} of {len(net_nodes)} nets are in more than one piece" + detail)
    check(not shorts, f"shorts: {len(shorts)}" + "".join(f"\n            {' + '.join(s)}" for s in shorts))
    return dict(opens=sorted(opens), shorts=shorts, missing=missing)


def transistors(kind, info):
    say("3. transistors: netgen, extracted layout against the schematic")
    cell = info["cell"]
    subs = g.read_netlist(g.NETLIST)
    import route_block as rb
    if kind in rb.BLOCKS:                     # periphery block (route_block.py): its own subcircuit, no emulator sink
        parts = (("", rb.BLOCKS[kind].get("parent", kind)),)
        devs, ports = rb.block_devices(kind)
    else:
        parts = (("", g.PIXEL[kind][0]), ("xe_", g.SINK))
        devs, caps, dio, ports = rp.pixel_devices(kind)
    size = {}
    for pre, name in parts:
        for inst, kd, w, l, nf in g.flatten(subs, name, pre)[0]:
            size[inst] = (w, l, nf)
    lines = [f".subckt {cell}_ref"]
    for inst, d in sorted(devs.items()):
        w, l, nf = size.get(inst, (g.MOS_CAPS["Cs"][1], g.MOS_CAPS["Cs"][2], 1) if inst in g.MOS_CAPS else None)
        nets = [d[k].replace(".", "_") for k in ("d", "g", "s", "b")]
        for k in range(nf):
            lines.append(f"X{inst}_{k} {' '.join(nets)} {'nfet_03v3' if d['kind'] == 'n' else 'pfet_03v3'} w={w}u l={l}u")
    lines.append(".ends")
    ref = f"{CHK}/{cell}_ref.spice"
    open(ref, "w").write("\n".join(lines) + "\n")
    lay = f"{CHK}/{cell}_layout.spice"
    if not os.path.exists(lay):
        check(False, "no extracted netlist")
        return
    n_lay = sum(1 for s in open(lay) if s[:1] == "X")
    n_ref = len(lines) - 2
    check(n_lay == n_ref, f"transistor fingers: layout {n_lay}, schematic {n_ref}")
    setup = f"{g.PDK_ROOT}/{g.PDK}/libs.tech/netgen/{g.PDK}_setup.tcl"
    rep = f"{CHK}/{cell}_lvs.txt"
    r = subprocess.run(["netgen", "-batch", "lvs", f"{lay} flat_x", f"{ref} {cell}_ref", setup, rep],
                       stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=600)
    txt = open(rep).read() if os.path.exists(rep) else r.stdout + r.stderr
    # identical parallel structures (e.g. three equal inverters) match "with symmetries": also a match
    ok = "Circuits match uniquely" in txt or "Netlists match uniquely" in txt or re.search(r"Netlists match with \d+ symmetr", txt) is not None
    prop = "Property errors were found" in txt or "property errors" in txt.lower() and "no property errors" not in txt.lower()
    tail = [s for s in txt.split("\n") if s.strip()][-6:]
    check(ok and not prop, "netgen: " + ("circuits match" if ok else "NO MATCH") + (" but with property errors" if ok and prop else "")
          + ("" if ok and not prop else "\n            " + "\n            ".join(tail)))
    return dict(match=ok, property_errors=prop, layout=n_lay, schematic=n_ref)


def main():
    kind = sys.argv[1] if len(sys.argv) > 1 else "A"
    info = json.load(open(f"wiring_{kind}.json"))
    cell = info["cell"]
    say(f"Checks of the routed pixel {kind} ({cell} + {info['wiring']})")
    check(not info.get("failed"), f"router: {len(info['nets'])} nets wired, failed: {info.get('failed') or 'none'}")
    res = dict(kind=kind, cell=cell)
    check(info.get("placement_stamp") == g.stamp_of(cell), "the wiring belongs to the present placement of the pixel")
    want = probes(kind, info)
    res["drc"] = drc("X_" + cell)
    res["connections"] = connections(kind, info, want)
    res["transistors"] = transistors(kind, info)
    for fn in os.listdir("."):
        if fn.endswith(".ext") or fn.startswith("flat_") or fn.startswith("X_"):
            os.replace(fn, f"{CHK}/{fn}")
    say()
    say(f"RESULT pixel {kind}: " + ("all checks pass" if not fails else f"{len(fails)} check(s) FAILED"))
    open(f"check_pixel_{kind}.txt", "w").write("\n".join(out_lines) + "\n")
    json.dump(res, open(f"{CHK}/check_pixel_{kind}.json", "w"), indent=1)
    sys.exit(1 if fails else 0)


if __name__ == "__main__":
    main()
