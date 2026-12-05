#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Vorctis Digital. Research and educational use; not a product.
"""
check_tile.py -- checks of the placement written by gen_tile.py. Reads the .mag files themselves (not the
generator's bookkeeping) and asks Magic for DRC and extraction.

    make check      (= python3 check_tile.py, in the mag/ folder, PDK_ROOT and PDK set)

  1. geometry   everything inside the tile and clear of the Tiny Tapeout Metal4 stripes, nothing overlaps,
                27 photodiodes in the open windows of the Metal5 grid on three regular lattices (pitches reported),
                all transistors under the Metal5 stripes
  2. DRC        Magic drc(full) on the tile, hierarchical and on a flattened copy
  3. census     transistors extracted by Magic from the layout = transistors of the schematic netlist
  4. capacitors Magic-extracted value of every MOM capacitor cell against its schematic value
  5. antenna    Magic antennacheck on a flattened copy (gate-only nets against the Metal1..Metal4 side-area limits);
                the long control lines of the trunk carry antenna diodes (gen_tile.py, D_ant_diodes)

Writes check_report.txt; exit code 1 when a check fails.
"""
import os, re, sys
from collections import Counter
import gen_tile as g
import capfix

U = g.U
CHK = "_chk"
results, lines = [], []


def say(s=""):
    print(s)
    lines.append(s)


def check(ok, text):
    results.append(bool(ok))
    say(("PASS  " if ok else "FAIL  ") + text)


def ov(a, b, tol=1e-9):
    return a[0] < b[2] - tol and b[0] < a[2] - tol and a[1] < b[3] - tol and b[1] < a[3] - tol


def gap(a, b):
    dx = max(a[0] - b[2], b[0] - a[2], 0.0)
    dy = max(a[1] - b[3], b[1] - a[3], 0.0)
    return (dx * dx + dy * dy) ** 0.5


def uses_of(cell):
    """[(child cell, instance, box of the instance in the parent's um coordinates, origin)]. For transistors the box
    is the placement box (without the private well: wells of one group overlap on purpose)."""
    sn, sd, layers, uses, labels, props = g.read_mag(cell + ".mag")
    assert (sn, sd) == (1, 10)
    out = []
    for child, inst, tr, box in uses:
        if child.startswith("W_"):          # wiring cells lie on top of the blocks on purpose
            continue
        a, b, c0, d, e, f0 = tr
        assert (a, b, d, e) in ((1, 0, 0, 1), (0, -1, 1, 0)), "unexpected orientation"
        bb = g.pbox(child) if child.startswith(("D_n_", "D_p_")) else g.bbox_of(child)
        xs = [a * x + b * y + c0 for x in (bb[0], bb[2]) for y in (bb[1], bb[3])]
        ys = [d * x + e * y + f0 for x in (bb[0], bb[2]) for y in (bb[1], bb[3])]
        out.append((child, inst, (min(xs) / U, min(ys) / U, max(xs) / U, max(ys) / U), (c0 / U, f0 / U)))
    return out


def magic(tcl_text, name, *args):
    os.makedirs(CHK, exist_ok=True)
    path = f"{CHK}/{name}.tcl"
    open(path, "w").write(tcl_text)
    log = g.magic_run(path, *args)
    open(f"{CHK}/{name}.log", "w").write(log)
    for fn in os.listdir("."):
        if fn.endswith(".ext"):
            os.remove(fn)
    return log


def geometry():
    say("1. geometry")
    sn, sd, layers, uses, labels, props = g.read_mag(g.TOP + ".mag")
    fb = [s for s in props if "FIXED_BBOX" in s][0].split()[2:]
    tile = tuple(int(v) / U for v in fb)
    check(tile == (0.0, 0.0, g.TILE_W, g.TILE_H), f"tile boundary {tile[2]:.2f} x {tile[3]:.2f} um = tt_analog_1x2.def")
    pins = [s.split()[-1] for s in labels if s.startswith("flabel metal4")]
    check(len(pins) == 53 and len(set(pins)) == 53, f"{len(pins)} pins and power stripes kept from the template (43 digital, 8 analog, VDPWR, VGND)")
    top = uses_of(g.TOP)
    pix = [u for u in top if u[0].startswith("PIX_")]
    per = [u for u in top if not u[0].startswith("PIX_")]
    check(len(pix) == 27 and Counter(u[0] for u in pix) == Counter({v[1]: 9 for v in g.PIXEL.values()}),
          f"{len(pix)} pixel columns: 9 of each architecture; {len(per)} periphery instances")
    b = [u[2] for u in top]
    lo_x, lo_y = min(r[0] for r in b), min(r[1] for r in b)
    hi_x, hi_y = max(r[2] for r in b), max(r[3] for r in b)
    check(lo_x >= 7.0 and lo_y >= 2.0 and hi_x <= g.TILE_W - 2.0 and hi_y <= g.TILE_H - 3.0,
          f"all blocks inside the tile: x {lo_x:.2f}..{hi_x:.2f} of {g.TILE_W}, y {lo_y:.2f}..{hi_y:.2f} of {g.TILE_H}; "
          f"{lo_x - 6.0:.2f} um right of the Metal4 power stripes")
    pairs = [(gap(top[i][2], top[j][2]), top[i][1], top[j][1]) for i in range(len(top)) for j in range(i)]
    n_ov = sum(1 for i in range(len(top)) for j in range(i) if ov(top[i][2], top[j][2]))
    d, a1, a2 = min(pairs)
    check(n_ov == 0 and d >= 1.3, f"no two blocks overlap ({len(pairs)} pairs); closest pair {a1} / {a2}: {d:.2f} um")
    # inside every cell: nothing overlaps
    worst = (9e9, "", "", "")
    bad = 0
    for cell in sorted({u[0] for u in top}):
        us = uses_of(cell)
        for i in range(len(us)):
            for j in range(i):
                if ov(us[i][2], us[j][2]):
                    bad += 1
                worst = min(worst, (gap(us[i][2], us[j][2]), cell, us[i][1], us[j][1]))
    check(bad == 0, f"inside the cells no two elements overlap; closest: {worst[2]} / {worst[3]} in {worst[1]}, {worst[0]:.2f} um")
    # photodiodes against the Metal5 grid
    stripes = sorted((y1, y2) for y1, y2, net in g.STRIPES)
    pd, tr_out, ntr, caps = {}, 0, 0, Counter()
    for cell, inst, bb, (ox, oy) in pix:
        k = cell.split("_")[1]
        for child, cinst, cb, (cx, cy) in uses_of(cell):
            yb1, yb2 = oy + cb[1], oy + cb[3]
            if child.startswith("D_pd_"):
                pd.setdefault(k, []).append((ox + cx, oy + cy, ox + cx + g.PD_W, oy + cy + g.PD_W))    # the n-well
            elif child.startswith("D_mom_"):
                caps[k] += 1
            else:
                ntr += 1
                if not any(a <= yb1 and yb2 <= b_ for a, b_ in g.BANDS):
                    tr_out += 1
    allpd = [r for v in pd.values() for r in v]
    margin = min(min(abs(r[1] - s[1]) if s[1] <= r[1] else abs(s[0] - r[3]) for s in stripes if s[1] <= r[1] or s[0] >= r[3]) for r in allpd)
    under = sum(1 for r in allpd for s in stripes if r[1] < s[1] and s[0] < r[3])
    check(len(allpd) == 27 and under == 0 and margin >= 14.0,
          f"{len(allpd)} photodiodes, none under a Metal5 stripe; nearest stripe edge {margin:.2f} um from a diode well")
    ok, txt, px = True, [], set()
    for k in "ABC":
        xs = sorted({round(r[0] + g.PD_W / 2, 3) for r in pd[k]}); ys = sorted({round(r[1] + g.PD_W / 2, 3) for r in pd[k]})
        ok &= len(xs) == 3 and len(ys) == 3 and abs((xs[2] - xs[1]) - (xs[1] - xs[0])) < 1e-6 and all(abs(ys[i + 1] - ys[i] - g.PITCH) < 1e-6 for i in range(2))
        px.add(round(xs[1] - xs[0], 3))
        txt.append(f"{k} x {xs[0]:.2f} y {ys[0]:.2f}")
    ok &= len(px) == 1
    pitch_x = px.pop() if len(px) == 1 else float("nan")
    shape = "square" if abs(pitch_x - g.PITCH) < 1e-6 else "NOT square"
    check(ok, f"each architecture is a regular 3x3 lattice, {pitch_x:g} um sideways and {g.PITCH:g} um vertically ({shape}); "
              f"first diode centres: {'; '.join(txt)}")
    check(tr_out == 0, f"all {ntr} transistor cells of the pixels lie under the Metal5 stripes")
    check(sum(caps.values()) == 144, f"MOM capacitors: A {caps['A']}, B {caps['B']}, C {caps['C']} = {sum(caps.values())}")
    return pix, per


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


def drc():
    say("2. Magic DRC, style drc(full)")
    for name, extra in (("hierarchical", ""), ("flattened", "flatten _flat_check\nload _flat_check\nselect top cell")):
        log = magic(DRC_TCL % extra, "drc_" + name, g.TOP)
        m = re.search(r"DRC errors: (\d+)", log)
        n = int(m.group(1)) if m else -1
        rules = Counter()
        cur = None
        for s in log.split("\n"):
            if s.startswith("RULE: "):
                cur = s[6:]
            elif s.startswith("  ") and cur and re.match(r"\s+-?\d+ -?\d+ -?\d+ -?\d+$", s):
                rules[cur] += 1
        check(n == 0, f"{name}: {n} errors" + "".join(f"\n        {c:5d}  {r}" for r, c in rules.most_common(12)))


def census():
    say("3. device census: Magic extraction of the layout against the schematic netlist")
    magic("""set project [lindex $argv $argc-1]
load $project.mag
select top cell
extract do local
extract all
ext2spice hierarchy off
ext2spice format ngspice
ext2spice scale off
ext2spice cthresh infinite
ext2spice rthresh infinite
ext2spice subcircuit top off
ext2spice -o %s/census.spice
quit -noprompt
""" % CHK, "census", g.TOP)
    got = Counter()
    for s in open(f"{CHK}/census.spice"):
        t = s.split()
        if t and t[0][0] == "X":
            model = next(x for x in t if x in ("nfet_03v3", "pfet_03v3"))
            par = dict(x.split("=") for x in t if "=" in x)
            got[(model[0], round(g.spice_val(par["w"]) * 1e6, 3), round(g.spice_val(par["l"]) * 1e6, 3))] += 1
    subs = g.read_netlist(g.NETLIST)
    devs, caps, dio = g.flatten(subs, g.TOP)
    want = Counter()
    for inst, kd, w, l, nf in devs:
        want[(kd, w, l)] += nf
    nmos_caps = 0
    for name, c in caps:
        n = name.split("_")[-1]
        if n in g.MOS_CAPS:
            want[g.MOS_CAPS[n]] += 1
            nmos_caps += 1
    say("        type  W um   L um   schematic  layout")
    for key in sorted(set(got) | set(want)):
        say("        %-4s %5g  %5g  %9d  %6d%s" % ("NMOS" if key[0] == "n" else "PMOS", key[1], key[2], want[key], got[key],
                                                  "" if want[key] == got[key] else "   <-- differs"))
    check(got == want, f"{sum(got.values())} transistors extracted = {sum(want.values())} in the schematic "
                       f"(parallel devices counted one by one; includes the {nmos_caps} storage capacitors Cs drawn as NMOS 2/2)")
    mom = sum(1 for n, c in caps if n.split("_")[-1] not in g.MOS_CAPS)
    check(mom == 144 and len(dio) == 27, f"schematic: {mom} MOM capacitors and {len(dio)} photodiodes = counted in the layout above")


def capacitors(pix):
    say("4. MOM capacitors: value extracted by Magic (plate to plate) against the schematic value")
    cells = {}
    for cell in sorted({u[0] for u in pix}):
        for child, inst, cb, o in uses_of(cell):
            if child.startswith("D_mom_"):
                cells.setdefault(child, []).append(f"{cell.split('_')[1]}.{inst}")
    tech, capinfo = capfix.tech_file(g.PDK_ROOT, g.PDK, CHK, g.MAGIC)   # Magic 8.3.679-8.3.692 sidewall bug
    if capinfo["capfix"]:
        say(f"        corrected capacitance rules: {capinfo['rules']}, sidewall x{capinfo['sidewall_factor']:g} (Magic {capinfo['magic']})")
    magic(("tech load %s -noprompt\n" % os.path.abspath(tech) if tech else "") + """set cells [lrange $argv [expr {[lsearch $argv --] + 1}] end]
foreach c $cells {
    load $c.mag
    select top cell
    extract all
    ext2spice hierarchy off
    ext2spice format ngspice
    ext2spice scale off
    ext2spice cthresh 0
    ext2spice subcircuit top off
    ext2spice -o %s/$c.spice
}
quit -noprompt
""" % CHK, "caps", "--", *cells)
    say("        cell                      used as              size um        schematic  Magic     ratio   to substrate")
    ratios = []
    for c, where in cells.items():
        target = float(re.search(r"MOM_CAP_FF (\S+)", open(c + ".mag").read()).group(1))
        cab, sub = 0.0, []
        for s in open(f"{CHK}/{c}.spice"):
            t = s.split()
            if t and t[0][0] == "C":
                v = g.spice_val(t[3]) * 1e15
                if {t[1], t[2]} == {"A", "B"}:
                    cab += v
                else:
                    sub.append(v)
        w, h = g.size_of(c)
        ratios.append(cab / target)
        say("        %-25s %-20s %5.2f x %5.2f  %6g fF  %6.1f fF  %5.2f   %s fF" % (c, ", ".join(where), w, h, target, cab, cab / target,
                                                                                 " / ".join("%.1f" % v for v in sub)))
    check(min(ratios) >= 1.15, f"every capacitor is at least 15 % above its schematic value in Magic's extraction (ratio {min(ratios):.2f} .. {max(ratios):.2f}); "
                               "Magic is taken to be optimistic, so the capacitors are sized with a margin and trimmed after routing")


def antenna():
    say("5. antenna: Magic antennacheck on the flattened tile")
    log = magic("""set project [lindex $argv $argc-1]
load $project.mag
select top cell
expand
flatten _flat_ant
load _flat_ant
select top cell
extract do local
extract no all
extract all
antennacheck debug
antennacheck
puts "ANTENNA_DONE"
quit -noprompt
""", "antenna", g.TOP)
    viol = re.findall(r"Antenna violation detected at plane (\S+)\s*\n\s*Effective antenna ratio ([\d.]+) > limit ([\d.]+)", log)
    for plane, ratio, limit in viol[:12]:
        say(f"        {plane}: ratio {float(ratio):.1f} > {float(limit):g}")
    dio = [u for u in uses_of(g.TOP) if u[0] == g.ANT_CELL]
    check("ANTENNA_DONE" in log and not viol,
          f"{len(viol)} antenna violations; antenna diodes on {', '.join(g.ANT_NETS)}: {'placed' if dio else 'NOT placed'}")


def main():
    say(f"check of {g.TOP}.mag (placement only, nothing connected)")
    pix, per = geometry()
    drc()
    census()
    capacitors(pix)
    antenna()
    say()
    say(f"{sum(results)} of {len(results)} checks passed")
    open("check_report.txt", "w").write("\n".join(lines) + "\n")
    sys.exit(0 if all(results) else 1)


if __name__ == "__main__":
    main()
