#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Vorctis Digital. Research and educational use; not a product. Third-party patents: see PATENTS.md at the repo root.
"""
Rev 2 pixels of the Tiny Tapeout GF180 tile (verified 2026-11-14 with the ngspice battery in ver/):

  logpr_c        log photoreceptor + loop compensation (Cc 10 fF Miller, Cg 20 fF): no peaking, no wrong-polarity events
  logpr_c2       same with Cg 100 fF (pixel C: noise 1.3 % contrast rms instead of 2.4 %)
  nor2           2-input NOR (event gating in pixel C)
  davis_pixel_v2 tile pixel A: shared-PD DAVIS = davis_pixel + logpr_c + drain cascode Mac on the APS node
  dvs_pixel      tile pixel B: classic DVS = A without the APS (Mfb drain on VDD)
  hs_pixel       tile pixel C: high-sensitivity DAVIS: logpr_c2, gain-50 differencing amp (C1 200 fF / C2 4 fF),
                 auto-zeroed comparators (AZ) with capacitive thresholds set by the VON / VOFF pins (theta ~ 0.095 * VON),
                 outputs gated by EVEN
  emu_mirror / emu_sink   emulator split into the shared mirror and the per-pixel sink (27 pixels)
  amux32         32:1 monitor mux: S1 S0 node, S2 pixel (0/1), S4 S3 array (A/B/C)
  osel8          8 x 8:1 output selector: uo_out[7:0] = ON/OFF of group G2 G1 G0 (7 groups of 4 pixels)
  tt_um_singulardroid_davis   the tile: 9 x A2 + 9 x B2 + 9 x C + emulator + bias + monitor + selector
  tb_tt_um_singulardroid_davis

  python3 build_pixels_v2.py      # writes the cells (runs build_schematics / build_top first)
"""
import build_schematics as B
import build_top as T
from build_schematics import cell, pins, use, tb_common, SYMS
from xschem_gen import Sch

NODES = ["VLOG", "VSF", "VDIFF", "COL"]


# ----------------------------------------------------------------------------- small cells
def nor2():
    L, R = ["VDD", "A", "B", "VSS"], ["Y"]
    cell("nor2", L, R)
    s = Sch("nor2  -  2-input NOR (3.3 V)")
    s.pfet("Mp1", 0, -300, "n1", "A", "VDD", "VDD", 2, 0.28)
    s.pfet("Mp2", 0, -100, "Y", "B", "n1", "VDD", 2, 0.28)
    s.nfet("Mn1", -200, 150, "Y", "A", "VSS", "VSS", 1, 0.28)
    s.nfet("Mn2", 200, 150, "Y", "B", "VSS", "VSS", 1, 0.28)
    pins(s, L, R, x0=-600, x1=600)
    s.save("nor2.sch")


def logpr_c(name="logpr_c", cg=20):
    L, R = ["VDD", "VPR", "PD", "VSS"], ["VLOG", "VFB"]
    cell(name, L, R, {"VFB": "inout", "PD": "inout"})
    s = Sch(f"{name}  -  log photoreceptor with loop compensation: Cc 10 fF (VLOG-PD) + Cg {cg} fF (VLOG-VSS)")
    s.text("Uncompensated the loop peaks 9.5 dB at 100 pA (ringing, wrong-polarity events). Cc + Cg: < 0.3 dB from 10 pA to 10 nA.",
           -400, -640)
    s.text(f"Cg sets the noise floor (kT/C at VLOG): 20 fF -> 2.4 % contrast rms, 100 fF -> 1.3 %; latency at 1 nA 3 us -> 6 us.",
           -400, -600)
    use(s, "logpr", "x1", 0, 0, dict(VDD="VDD", VPR="VPR", PD="PD", VSS="VSS", VLOG="VLOG", VFB="VFB"))
    s.two("capa.sym", "Cc", 450, -100, "VLOG", "PD", "value=10f m=1")
    s.two("capa.sym", "Cg", 450, 150, "VLOG", "VSS", f"value={cg}f m=1")
    pins(s, L, R, x0=-600, x1=800)
    s.save(f"{name}.sch")


def emu_cells():
    L, R = ["VDD", "IPH", "VSS"], ["EMU_SRC"]
    cell("emu_mirror", L, R, {"EMU_SRC": "out"})
    s = Sch("emu_mirror  -  block 1 (IPH/100) + Mk1 diode (m=10): one per tile, EMU_SRC is the gate line of all sinks")
    use(s, "photo_emul", "x1", -300, 0, dict(VDD="VDD", IIN="IPH", VSS="VSS", IOUT="EMU_SRC"))
    s.nfet("Mk1", 300, 100, "EMU_SRC", "EMU_SRC", "VSS", "VSS", 1, 1, m=10, flip=1)
    pins(s, L, R, x0=-800, x1=700)
    s.save("emu_mirror.sch")

    L, R = ["PD", "EMU_SRC", "EMU_EN", "STEP", "VSS"], []
    cell("emu_sink", L, R, {"PD": "inout"})
    s = Sch("emu_sink  -  per-pixel emulator sink: Mk2 (m=2, IPH/500) behind Men (EMU_EN), Mks (IPH/1000) with source switch Msw (STEP = +50 %)")
    s.nfet("Mk2", -300, 100, "e", "EMU_SRC", "VSS", "VSS", 1, 1, m=2)
    s.nfet("Men", -300, -150, "PD", "EMU_EN", "e", "VSS", 1, 0.5)
    s.nfet("Mks", 100, 100, "PD", "EMU_SRC", "ss", "VSS", 1, 1)
    s.nfet("Msw", 100, 400, "ss", "STEP", "VSS", "VSS", 2, 0.28)
    pins(s, L, R, x0=-800, x1=600)
    s.save("emu_sink.sch")


# ----------------------------------------------------------------------------- pixels
def aps(s, x, y, vint_net="vint"):
    s.pfet("Mrst", x, y, vint_net, "RST_B", "VDD", "VDD", 0.84, 0.28)
    s.pfet("Mtx", x + 350, y, "vs", "TX_B", vint_net, "VDD", 0.42, 0.28)
    s.two("capa.sym", "Cs", x + 650, y + 150, "vs", "VSS", "value=16f m=1")
    s.nfet("Msfa", x + 950, y, "VDD", "vs", "nsf", "VSS", 1, 0.5)
    s.nfet("Msel", x + 1300, y, "nsf", "SEL", "COL", "VSS", 1, 0.28)
    s.nfet("Mcol", x + 1650, y, "COL", "IB_SF", "VSS", "VSS", 2, 1)


def pixel_a2():
    L = ["VDD", "PD", "VPR", "VDB", "VON", "VOFF", "IB_SF", "RST", "RST_B", "TX_B", "SEL", "VSS"]
    R = ["ON", "OFF"] + NODES
    cell("davis_pixel_v2", L, R, {"PD": "inout"})
    s = Sch("davis_pixel_v2  -  tile pixel A (rev 2): shared-PD DAVIS with compensated photoreceptor and APS drain cascode")
    s.text("Rev 2 vs davis_pixel: logpr_c (Cc 10 fF + Cg 20 fF) and Mac (gate VDB) between the APS node and Mfb's drain: "
           "frame reset/transfer edges no longer kick the photoreceptor (was 11 false events per 150 us exposure).", -400, -640)
    s.text("Verified pins: VON 2.43 V / VOFF 2.25 V -> theta 0.20 / 0.19 (tt, 27 C); trim per corner, see the spec.", -400, -600)
    s.text("PATENT NOTE: shared-photodiode DAVIS (US9631974 / EP2795894B1) - research use; see PATENTS.md.", -400, -560, layer=7)
    s.dev("symbols/diode_nw2ps_03v3.sym", -950, 100, "name=D1\nmodel=diode_nw2ps_03v3\nr_w=8u\nr_l=8u\nm=1", {"p": "VSS", "m": "PD"})
    use(s, "logpr_c", "x3", -500, -250, dict(VDD="VDD", VPR="VPR", PD="PD", VSS="VSS", VLOG="VLOG", VFB="vfb"))
    s.nfet("Mac", -500, 50, "vint", "VDB", "vfb", "VSS", 1, 0.5)
    use(s, "sf_buf", "x2", 250, -250, dict(VDD="VDD", VIN="VLOG", IBIAS="IB_SF", VSS="VSS", VOUT="VSF"))
    use(s, "diffamp", "x4", 1000, -250, dict(VDD="VDD", VIN="VSF", VDB="VDB", RST="RST", VSS="VSS", VOUT="VDIFF"))
    use(s, "cmp_onoff", "x5", 1750, -250, dict(VDD="VDD", VDIFF="VDIFF", VON="VON", VOFF="VOFF", VSS="VSS", ON="on_a", OFF="off_a"))
    use(s, "inv", "xi1", 2500, -350, dict(VDD="VDD", A="on_a", VSS="VSS", Y="on_b"))
    use(s, "inv", "xi2", 3200, -350, dict(VDD="VDD", A="on_b", VSS="VSS", Y="ON"))
    use(s, "inv", "xi3", 2500, -150, dict(VDD="VDD", A="off_a", VSS="VSS", Y="OFF"))
    aps(s, -150, 350)
    pins(s, L, R, x0=-2000, x1=3700, y0=-350)
    s.save("davis_pixel_v2.sch")


def pixel_b():
    L = ["VDD", "PD", "VPR", "VDB", "VON", "VOFF", "IB_SF", "RST", "VSS"]
    R = ["ON", "OFF", "VLOG", "VSF", "VDIFF"]
    cell("dvs_pixel", L, R, {"PD": "inout"})
    s = Sch("dvs_pixel  -  tile pixel B: classic DVS (Lichtsteiner 2008 topology, off patent since 2026-05-29)")
    s.text("= davis_pixel_v2 without the APS: Mfb drain (VFB) tied to VDD. Same biases as A.", -400, -640)
    s.dev("symbols/diode_nw2ps_03v3.sym", -950, 100, "name=D1\nmodel=diode_nw2ps_03v3\nr_w=8u\nr_l=8u\nm=1", {"p": "VSS", "m": "PD"})
    use(s, "logpr_c", "x3", -500, -250, dict(VDD="VDD", VPR="VPR", PD="PD", VSS="VSS", VLOG="VLOG", VFB="VDD"))
    use(s, "sf_buf", "x2", 250, -250, dict(VDD="VDD", VIN="VLOG", IBIAS="IB_SF", VSS="VSS", VOUT="VSF"))
    use(s, "diffamp", "x4", 1000, -250, dict(VDD="VDD", VIN="VSF", VDB="VDB", RST="RST", VSS="VSS", VOUT="VDIFF"))
    use(s, "cmp_onoff", "x5", 1750, -250, dict(VDD="VDD", VDIFF="VDIFF", VON="VON", VOFF="VOFF", VSS="VSS", ON="on_a", OFF="off_a"))
    use(s, "inv", "xi1", 2500, -350, dict(VDD="VDD", A="on_a", VSS="VSS", Y="on_b"))
    use(s, "inv", "xi2", 3200, -350, dict(VDD="VDD", A="on_b", VSS="VSS", Y="ON"))
    use(s, "inv", "xi3", 2500, -150, dict(VDD="VDD", A="off_a", VSS="VSS", Y="OFF"))
    pins(s, L, R, x0=-2000, x1=3700, y0=-350)
    s.save("dvs_pixel.sch")


def pixel_c():
    L = ["VDD", "PD", "VPR", "VDB", "VON", "VOFF", "IB_SF", "RST", "AZ", "EVEN", "RST_B", "TX_B", "SEL", "VSS"]
    R = ["ON", "OFF"] + NODES
    cell("hs_pixel", L, R, {"PD": "inout"})
    s = Sch("hs_pixel  -  tile pixel C: high-sensitivity DAVIS (gain 50 + auto-zeroed comparators, theta 3-6 %)")
    s.text("Differencing amp: C1 200 fF / C2 4 fF (gain 50), Mdn 2/2 + Mdp 2/4 for open-loop gain, Mr minimum size "
           "(reset injection ~170 mV at VDIFF, cancelled by the auto-zero).", -400, -680)
    s.text("Comparators: AZ high (overlapping RST, ~2 us longer) diode-connects Mn1/Mn2 so Caz stores trip + reset level; "
           "Cth bottom plate steps by VON (ON, up) / VOFF (OFF, down) when AZ falls -> theta = VON * Cth/Caz / gain = 0.095 * VON.",
           -400, -640)
    s.text("EVEN (global, low during RST/AZ and ~1 us after) gates ON/OFF: the comparator outputs are mid-rail while auto-zeroing.",
           -400, -600)
    s.text("Verified (tt, 27 C, 1 nA): VON 0.32 / VOFF 0.50 V -> theta ~0.045 both; noise 1.3 % rms; latency 2.7 / 3 us.",
           -400, -560)
    s.text("PATENT NOTE: shared-photodiode DAVIS (US9631974 / EP2795894B1) - research use; see PATENTS.md.", -400, -520, layer=7)
    s.dev("symbols/diode_nw2ps_03v3.sym", -950, 100, "name=D1\nmodel=diode_nw2ps_03v3\nr_w=8u\nr_l=8u\nm=1", {"p": "VSS", "m": "PD"})
    use(s, "logpr_c2", "x3", -500, -250, dict(VDD="VDD", VPR="VPR", PD="PD", VSS="VSS", VLOG="VLOG", VFB="vfb"))
    s.nfet("Mac", -500, 50, "vint", "VDB", "vfb", "VSS", 1, 0.5)
    use(s, "sf_buf", "x2", 250, -250, dict(VDD="VDD", VIN="VLOG", IBIAS="IB_SF", VSS="VSS", VOUT="VSF"))
    # differencing amp
    s.pfet("Mdp", 1000, -400, "VDIFF", "VDB", "VDD", "VDD", 2, 4)
    s.nfet("Mdn", 1000, -100, "VDIFF", "X", "VSS", "VSS", 2, 2)
    s.nfet("Mr", 650, -400, "X", "RST", "VDIFF", "VSS", 0.22, 0.28)
    s.two("capa.sym", "C1", 500, -100, "VSF", "X", "value=200f m=1")
    s.two("capa.sym", "C2", 750, -100, "X", "VDIFF", "value=4f m=1")
    # auto-zero control + comparators
    use(s, "inv", "xazb", 1300, -550, dict(VDD="VDD", A="AZ", VSS="VSS", Y="AZB"))
    use(s, "inv", "xazi", 1800, -550, dict(VDD="VDD", A="AZB", VSS="VSS", Y="AZi"))
    use(s, "inv", "xazb2", 2300, -550, dict(VDD="VDD", A="AZi", VSS="VSS", Y="AZB2"))
    use(s, "inv", "xevb", 2800, -550, dict(VDD="VDD", A="EVEN", VSS="VSS", Y="EVB"))
    s.text("AZ re-timed in the pixel: the auto-zero switches (AZi) open one inverter delay BEFORE the threshold step (AZB2), "
           "whatever the edge speed of the global AZ line.", -400, -480)
    for side, g, o, tb, vth, y in (("1", "gon", "onx", "tbon", "VON", -300), ("2", "goff", "offx", "tboff", "VOFF", 200)):
        s.two("capa.sym", f"Caz{side}", 1400, y, "VDIFF", g, "value=40f m=1")
        s.two("capa.sym", f"Cth{side}", 1600, y, tb, g, "value=5f m=1")
        if side == "1":
            s.nfet("Son1", 1800, y + 150, tb, "AZi", "VSS", "VSS", 0.42, 0.28)
            s.nfet("Son2", 2050, y + 150, tb, "AZB2", vth, "VSS", 0.42, 0.28)
        else:
            s.nfet("Soff1", 1800, y + 150, tb, "AZi", vth, "VSS", 0.42, 0.28)
            s.nfet("Soff2", 2050, y + 150, tb, "AZB2", "VSS", "VSS", 0.42, 0.28)
        s.nfet(f"Mn{side}", 2350, y + 100, o, g, "VSS", "VSS", 2, 1)
        s.pfet(f"Mp{side}", 2350, y - 150, o, "VDB", "VDD", "VDD", 2, 4)
        s.nfet(f"Saz{side}", 2650, y - 50, o, "AZi", g, "VSS", 0.22, 0.28)
    use(s, "inv", "xi1", 3000, -350, dict(VDD="VDD", A="onx", VSS="VSS", Y="on_b"))
    use(s, "nor2", "xn1", 3600, -350, dict(VDD="VDD", A="on_b", B="EVB", VSS="VSS", Y="ON"))
    use(s, "nor2", "xn2", 3600, 100, dict(VDD="VDD", A="offx", B="EVB", VSS="VSS", Y="OFF"))
    aps(s, -150, 500)
    pins(s, L, R, x0=-2000, x1=4200, y0=-400)
    s.save("hs_pixel.sch")


# ----------------------------------------------------------------------------- monitor mux and output selector
def amux32():
    L = ["VDD"] + [f"IN{i}" for i in range(32)] + ["S0", "S1", "S2", "S3", "S4", "VSS"]
    R = ["OUT"]
    cell("amux32", L, R, {"OUT": "inout"})
    s = Sch("amux32  -  32:1 monitor mux.  S1 S0 = node (VLOG/VSF/VDIFF/COL), S2 = pixel 0/1, S4 S3 = array A/B/C (11 unused)")
    for g in range(8):
        use(s, "amux4", f"xg{g}", -600, -1000 + 280 * g,
            dict(VDD="VDD", IN0=f"IN{4*g}", IN1=f"IN{4*g+1}", IN2=f"IN{4*g+2}", IN3=f"IN{4*g+3}", S0="S0", S1="S1", VSS="VSS", OUT=f"m{g}"))
    use(s, "amux4", "xh0", 200, -300, dict(VDD="VDD", IN0="m0", IN1="m1", IN2="m2", IN3="m3", S0="S2", S1="S3", VSS="VSS", OUT="n0"))
    use(s, "amux4", "xh1", 200, 300, dict(VDD="VDD", IN0="m4", IN1="m5", IN2="m6", IN3="m7", S0="S2", S1="S3", VSS="VSS", OUT="n1"))
    use(s, "inv", "xs4", 1000, -400, dict(VDD="VDD", A="S4", VSS="VSS", Y="S4B"))
    use(s, "tgate", "xo0", 1000, 0, dict(VDD="VDD", A="n0", EN="S4B", ENB="S4", VSS="VSS", B="OUT"))
    use(s, "tgate", "xo1", 1000, 300, dict(VDD="VDD", A="n1", EN="S4", ENB="S4B", VSS="VSS", B="OUT"))
    pins(s, L, R, x0=-1500, x1=1600, y0=-1100)
    s.save("amux32.sch")


def osel8():
    L = ["VDD"] + [f"I{g}_{b}" for g in range(7) for b in range(8)] + ["G0", "G1", "G2", "VSS"]
    R = [f"Y{b}" for b in range(8)]
    cell("osel8", L, R)
    s = Sch("osel8  -  output selector: Y[7:0] = group G2 G1 G0 of 8 event lines (groups 0..6, group 7 = 0), buffered")
    s.text("Per output bit: 8:1 transmission-gate tree (4 + 2 + 1) + two inverters as a CMOS driver for the uo_out pin.", -400, -640)
    for k, g in enumerate(("G0", "G1", "G2")):
        use(s, "inv", f"xs{k}", -1800 + 500 * k, -900, dict(VDD="VDD", A=g, VSS="VSS", Y=f"{g}B"))
    for b in range(8):
        y = -600 + 340 * b
        for j in range(4):   # level 1: pairs by G0
            a, c = f"I{2*j}_{b}", (f"I{2*j+1}_{b}" if 2 * j + 1 < 7 else "VSS")
            use(s, "tgate", f"xa{b}_{j}", -1800 + 450 * j, y, dict(VDD="VDD", A=a, EN="G0B", ENB="G0", VSS="VSS", B=f"p{b}_{j}"))
            use(s, "tgate", f"xb{b}_{j}", -1800 + 450 * j, y + 160, dict(VDD="VDD", A=c, EN="G0", ENB="G0B", VSS="VSS", B=f"p{b}_{j}"))
        for j in range(2):   # level 2 by G1
            use(s, "tgate", f"xc{b}_{j}", 100 + 450 * j, y, dict(VDD="VDD", A=f"p{b}_{2*j}", EN="G1B", ENB="G1", VSS="VSS", B=f"q{b}_{j}"))
            use(s, "tgate", f"xd{b}_{j}", 100 + 450 * j, y + 160, dict(VDD="VDD", A=f"p{b}_{2*j+1}", EN="G1", ENB="G1B", VSS="VSS", B=f"q{b}_{j}"))
        use(s, "tgate", f"xe{b}", 1100, y, dict(VDD="VDD", A=f"q{b}_0", EN="G2B", ENB="G2", VSS="VSS", B=f"r{b}"))
        use(s, "tgate", f"xf{b}", 1100, y + 160, dict(VDD="VDD", A=f"q{b}_1", EN="G2", ENB="G2B", VSS="VSS", B=f"r{b}"))
        use(s, "inv", f"xi{b}", 1600, y, dict(VDD="VDD", A=f"r{b}", VSS="VSS", Y=f"rb{b}"))
        use(s, "inv", f"xj{b}", 2100, y, dict(VDD="VDD", A=f"rb{b}", VSS="VSS", Y=f"Y{b}"))
    pins(s, L, R, x0=-2600, x1=2600, y0=-1100)
    s.save("osel8.sch")


# ----------------------------------------------------------------------------- the tile
TOP = "tt_um_singulardroid_davis"
PINMAP = [
    ("ua[0]", "IPH", "emulator reference current, 0.1-100 uA into the pin (IPH/500 per pixel, +50 % with STEP)"),
    ("ua[1]", "AMON", "buffered monitor output (amux32 -> obuf)"),
    ("ua[2]", "IBIAS", "master bias current, 1 uA into the pin"),
    ("ua[3]", "VON", "ON threshold: A/B ~2.43 V; C ~0.32 V (theta = 0.095 * VON)"),
    ("ua[4]", "VOFF", "OFF threshold: A/B ~2.25 V; C ~0.50 V"),
    ("ua[5]", "VPR", "photoreceptor bias voltage (~2.7 V)"),
    ("ui_in[0]", "RST", "diff-amp reset, all pixels (active high)"),
    ("ui_in[1]", "RST_B", "APS reset (active low; hold low = DVS only)"),
    ("ui_in[2]", "TX_B", "APS global shutter (active low)"),
    ("ui_in[3]", "SEL", "APS row select -> each pixel drives its own COL"),
    ("ui_in[4]", "EMU_EN", "emulator current on"),
    ("ui_in[5]", "STEP", "+50 % emulator step on all pixels"),
    ("ui_in[6]", "S0", "monitor node select bit 0 (S1 S0: VLOG VSF VDIFF COL)"),
    ("ui_in[7]", "S1", "monitor node select bit 1"),
    ("uio_in[0]", "S2", "monitor pixel select (pixel 0 / 1 of the array)"),
    ("uio_in[1]", "S3", "monitor array select bit 0 (S4 S3: A B C)"),
    ("uio_in[2]", "S4", "monitor array select bit 1"),
    ("uio_in[3]", "G0", "output group select bit 0 (G2 G1 G0 = 0..6)"),
    ("uio_in[4]", "G1", "output group select bit 1"),
    ("uio_in[5]", "G2", "output group select bit 2"),
    ("uio_in[6]", "AZ", "pixel C auto-zero (high with RST, release ~2 us after RST)"),
    ("uio_in[7]", "EVEN", "pixel C event enable (low during RST/AZ and ~1 us after)"),
    ("uo_out[7:0]", "ON OFF x 4", "group g: pixels 4g..4g+3 of A0-8 B0-8 C0-8 (27 pixels = groups 0..6, last slot empty)"),
]
ARR = [("davis_pixel_v2", "A"), ("dvs_pixel", "B"), ("hs_pixel", "C")]


def tile():
    cell(TOP, T.TL, T.TR, {"VDPWR": "inout", "VGND": "inout", "ua[7:0]": "inout"})
    s = Sch(f"{TOP}  -  Tiny Tapeout GF180 analog tile (1x2): 3 x 3x3 pixels (A rev 2, B, C) + emulator + bias + monitor + selector")
    y = -900
    for p, n, d in PINMAP:
        s.text(f"{p:<13} {n:<16} {d}", -400, y, size=0.25)
        y += 26
    s.text("Unused: ena, clk, rst_n (no connect); uio_out / uio_oe tied low (tielo); ua[7:6] not usable on TT.", -400, y + 10, size=0.25)
    V, G = "VDPWR", "VGND"
    use(s, "biasgen", "xbias", -2600, 250, dict(VDD=V, IBIAS="ua[2]", VSS=G, VDB="VDB", IB_SF="IB_SF", IB_BUF="IB_BUF"))
    use(s, "emu_mirror", "xemu", -2600, 650, dict(VDD=V, IPH="ua[0]", VSS=G, EMU_SRC="emu_src"))
    mux = {}
    lines = []     # 54 event lines in group order
    for a, (cellname, tag) in enumerate(ARR):
        for i in range(9):
            x, yy = -1600 + 900 * (i % 3), 200 + 750 * a + 250 * (i // 3)
            pd = f"pd_{tag.lower()}{i}"
            nets = dict(VDD=V, PD=pd, VPR="ua[5]", VDB="VDB", VON="ua[3]", VOFF="ua[4]", IB_SF="IB_SF", RST="ui_in[0]", VSS=G,
                        ON=f"on_{tag.lower()}{i}", OFF=f"off_{tag.lower()}{i}", VLOG=f"vlog_{tag.lower()}{i}", VSF=f"vsf_{tag.lower()}{i}",
                        VDIFF=f"vdiff_{tag.lower()}{i}")
            if cellname != "dvs_pixel":
                nets.update(RST_B="ui_in[1]", TX_B="ui_in[2]", SEL="ui_in[3]", COL=f"col_{tag.lower()}{i}")
            if cellname == "hs_pixel":
                nets.update(AZ="uio_in[6]", EVEN="uio_in[7]")
            use(s, cellname, f"x{tag.lower()}{i}", x, yy, nets)
            use(s, "emu_sink", f"xe{tag.lower()}{i}", x + 450, yy, dict(PD=pd, EMU_SRC="emu_src", EMU_EN="ui_in[4]", STEP="ui_in[5]", VSS=G))
            lines += [nets["ON"], nets["OFF"]]
            if i < 2:
                for k, n in enumerate(NODES):
                    mux[f"IN{8*a+4*i+k}"] = f"{n.lower()}_{tag.lower()}{i}" if (n != "COL" or cellname != "dvs_pixel") else G
        s.text(f"array {tag}: {cellname} x 9 (3x3 lattice)", -1700, 200 + 750 * a - 160, size=0.4, layer=4)
    for k in range(24, 32):
        mux[f"IN{k}"] = G
    mux.update(VDD=V, VSS=G, S0="ui_in[6]", S1="ui_in[7]", S2="uio_in[0]", S3="uio_in[1]", S4="uio_in[2]", OUT="amon_i")
    use(s, "amux32", "xmux", 1800, 350, mux)
    use(s, "obuf", "xbuf", 1800, 1050, dict(VDD=V, VIN="amon_i", IBIAS="IB_BUF", VSS=G, VOUT="ua[1]"))
    sel = {f"I{g}_{b}": (lines[8 * g + b] if 8 * g + b < len(lines) else G) for g in range(7) for b in range(8)}
    sel.update(VDD=V, VSS=G, G0="uio_in[3]", G1="uio_in[4]", G2="uio_in[5]")
    sel.update({f"Y{b}": f"uo_out[{b}]" for b in range(8)})
    use(s, "osel8", "xsel", 1800, 1700, sel)
    for k, bus in enumerate(("uio_out", "uio_oe")):
        for i in range(8):
            use(s, "tielo", f"xt_{bus}{i}", 2700 + 550 * k, -200 + 130 * i, dict(VDD=V, VSS=G, Y=f"{bus}[{i}]"))
    nc = ["ena", "clk", "rst_n", "ua[6]", "ua[7]"]
    for i, n in enumerate(nc):
        x, yy = 3850, -200 + 60 * i
        s.wire(x, yy, x + 40, yy, n)
        s.label(x, yy, n, "L")
        s.comp("noconn.sym", x + 40, yy, f"name=nc{i}")
    pins(s, T.TL, T.TR, x0=-3400, x1=4500, y0=-300)
    s.save(f"{TOP}.sch")
    return lines


def tb(lines):
    t = Sch(f"tb_{TOP}  -  whole tile: +50 % emulator step on all 27 pixels; group 0 (A0..A3) on uo_out; monitor A0 VDIFF")
    bus = lambda n: ",".join(f"{n}{i}" for i in range(7, -1, -1))
    nets = {"VDPWR": "VDPWR", "VGND": "0", "ui_in[7:0]": bus("ui"), "uio_in[7:0]": bus("uioi"), "ena": "VDPWR",
            "clk": "0", "rst_n": "VDPWR", "uo_out[7:0]": bus("uo"), "uio_out[7:0]": bus("uioo"), "uio_oe[7:0]": bus("uiooe"), "ua[7:0]": bus("ua")}
    use(t, TOP, "x1", 0, 0, nets)
    src = [("V1", "VDPWR", "3.3"),
           ("Vrst", "ui0", '"pulse(0 3.3 0 10n 10n 200u 400u)"'),
           ("Vrstb", "ui1", "0"), ("Vtxb", "ui2", "0"), ("Vsel", "ui3", "0"),
           ("Vemu", "ui4", "3.3"),
           ("Vstep", "ui5", '"pwl(0 0 500u 0 500.05u 3.3 700u 3.3 700.05u 0)"'),
           ("Vs0", "ui6", "0"), ("Vs1", "ui7", "3.3"),
           ("Vs2", "uioi0", "0"), ("Vs3", "uioi1", "0"), ("Vs4", "uioi2", "0"),
           ("Vg0", "uioi3", "0"), ("Vg1", "uioi4", "0"), ("Vg2", "uioi5", "0"),
           ("Vaz", "uioi6", '"pulse(0 3.3 0 10n 10n 202u 400u)"'),
           ("Veven", "uioi7", '"pulse(3.3 0 0 10n 10n 203u 400u)"'),
           ("Von", "ua3", "2.43"), ("Voff", "ua4", "2.25"), ("Vpr", "ua5", "2.7")]
    for i, (n, net, val) in enumerate(src):
        x, yy = -1500 + 110 * (i % 10), -500 + 300 * (i // 10)
        t.two("vsource.sym", n, x, yy, net, "0", f"value={val}" + (" savecurrent=false" if n == "V1" else ""))
        t.gnd(x, yy + 60)
    t.two("isource.sym", "Iph", -1500, 400, "VDPWR", "ua0", "value=10u")
    t.two("isource.sym", "Ibias", -1350, 400, "VDPWR", "ua2", "value=1u")
    t.two("res.sym", "Ramon", 400, 300, "ua1", "amon_pad", "value=500 m=1")
    t.two("capa.sym", "Camon", 550, 300, "amon_pad", "0", "value=5p m=1")
    t.text("RST every 400 us (200 us high: lets VLOG settle at start). STEP 500-700 us = +50 % on all pixels. "
           "VON/VOFF are set for A/B here; for C events use 0.32 / 0.50 V.", -1500, 750)
    ic = " ".join(f"v(x1.xa{i}.x4.x)=0 v(x1.xb{i}.x4.x)=0 v(x1.xc{i}.x)=0" for i in range(9))
    tb_common(t, f"""
.ic {ic}
.control
save all
tran 0.5u 1000u
meas tran vdb find v(x1.vdb) at=450u
meas tran amon find v(amon_pad) at=450u
meas tran on_a0 when v(uo0)=1.65 rise=1
meas tran off_a0 when v(uo1)=1.65 rise=1
meas tran on_a1 when v(uo2)=1.65 rise=1
meas tran on_b0 when v(x1.on_b0)=1.65 rise=1
meas tran off_b0 when v(x1.off_b0)=1.65 rise=1
let iv = -i(v1)
meas tran idd avg iv from=400u to=450u
plot v(uo0) v(uo1)+4 v(uo2)+8 v(uo3)+12 title 'group 0: ON0 OFF0 ON1 OFF1 (A0, A1)'
plot v(x1.vdiff_a0) v(amon_pad) title 'A0 VDIFF and AMON'
write tb_{TOP}.raw
.endc
""")
    t.save(f"tb_{TOP}.sch")




# ----------------------------------------------------------------------------- pixel testbenches (same stimulus as ver/pixel_tests.t_step)
ACK_SPICE = """* behavioural board acknowledge: an ON/OFF edge -> RST pulse (~1 us) after a monostable; RST held high for t < 400 us
Vinit init 0 PWL(0 3.3 400u 3.3 400.01u 0)
Bev ev 0 V = 1.65 * (1 + tanh((max(v(on), v(off)) - 1.65) / 0.04))
Bchg cap 0 I = -(3.3 - v(cap)) * 5e-2 * (1 + tanh((v(ev) - 1.65) / 0.1))
Ccap cap 0 1p
Rdis cap 0 1.443meg
Brst rst 0 V = 1.65 * (1 + tanh((max(v(cap), v(init)) - 1.65) / 0.1))
* pixel C: AZ follows RST and releases 3 us later; EVEN low from RST until 2 us after AZ
Bchg2 cap2 0 I = -(3.3 - v(cap2)) * 5e-2 * (1 + tanh((v(rst) - 1.65) / 0.1))
Ccap2 cap2 0 1p
Rdis2 cap2 0 4.329meg
Baz az 0 V = 1.65 * (1 + tanh((v(cap2) - 1.65) / 0.1))
Bchg3 cap3 0 I = -(3.3 - v(cap3)) * 5e-2 * (1 + tanh((max(v(az), v(rst)) - 1.65) / 0.1))
Ccap3 cap3 0 1p
Rdis3 cap3 0 2.886meg
Beven even 0 V = 1.65 * (1 - tanh((v(cap3) - 1.65) / 0.1))
.ic v(cap)=0 v(cap2)=3.3 v(cap3)=3.3"""


def pixel_tb(cellname, tag, von, voff, aps, az):
    name = f"tb_{cellname}"
    t = Sch(f"{name}  -  pixel {tag}: +50 % step at 400 us, -33 % at 600 us, 1 nA; board ack = RST 1 us after each event")
    nets = dict(VDD="VDD", PD="pd", VPR="vpr", VDB="VDB", VON="von", VOFF="voff", IB_SF="IB_SF", RST="rst", VSS="0",
                ON="on", OFF="off", VLOG="vlog", VSF="vsf", VDIFF="vdiff")
    if aps:
        nets.update(RST_B="rstb", TX_B="txb", SEL="0", COL="col")
    if az:
        nets.update(AZ="az", EVEN="even")
    use(t, cellname, "x1", 0, 0, nets)
    use(t, "biasgen", "xbg", -900, 300, dict(VDD="VDD", IBIAS="ibias", VSS="0", VDB="VDB", IB_SF="IB_SF", IB_BUF="IB_BUF"))
    t.nfet("Mdum", -400, 350, "IB_SF", "IB_SF", "0", "0", 2, 1, m=27)
    t.text("Mdum = the other 27 pixels' SF diodes on IB_SF (biasgen Mpsf m=28)", -500, 480)
    t.nfet("Mbufl", -150, 350, "IB_BUF", "IB_BUF", "0", "0", 2, 1)
    src = [("V1", "VDD", "3.3"), ("Vpr", "vpr", "2.7"), ("Von", "von", f"{von}"), ("Voff", "voff", f"{voff}")]
    if aps:
        src += [("Vrstb", "rstb", "0"), ("Vtxb", "txb", "0")]
    for i, (n, net, val) in enumerate(src):
        x, yy = -1500 + 130 * i, -400
        t.two("vsource.sym", n, x, yy, net, "0", f"value={val}" + (" savecurrent=false" if n == "V1" else ""))
        t.gnd(x, yy + 60)
    t.two("isource.sym", "Ibias", -1500, -150, "0", "ibias", "value=1u")
    t.two("isource.sym", "Ilight", 500, 300, "pd", "0", "value=\"pwl(0 1n 400u 1n 401u 1.5n 600u 1.5n 601u 1n 800u 1n)\"")
    t.code("ACK", -1500, 100, ACK_SPICE)
    t.text("All transients with uic: the operating point of pixel + behavioural ack does not converge at ss / -40 C, "
           "and the 400 us RST hold covers the start-up from zero.", -1500, 650)
    ctrl = f"""
.control
save all
tran 0.1u 800u uic
plot v(vlog) title 'VLOG: +50 % at 400 us, -33 % at 600 us'
plot v(vdiff) v(rst)/10 title 'VDIFF and RST/10'
plot v(on) v(off)+4 title 'ON / OFF (OFF shifted +4 V)'
meas tran t_on when v(on)=1.65 rise=1 from=401u to=600u
meas tran t_off when v(off)=1.65 rise=1 from=601u to=800u
let lat_on = t_on - 400u
let lat_off = t_off - 600u
print lat_on lat_off
meas tran vdb find v(VDB) at=390u
meas tran vdiff_park find v(vdiff) at=390u
write {name}.raw
.endc
"""
    tb_common(t, ctrl, x=900, y=-650)
    t.save(f"{name}.sch")


if __name__ == "__main__":
    T.pixel(); T.emu_bank(); T.biasgen(); T.amux16(); T.tielo()      # rev-1 cells (biasgen, tielo, amux4/inv/tgate symbols)
    nor2()
    logpr_c("logpr_c", 20)
    logpr_c("logpr_c2", 100)
    emu_cells()
    pixel_a2()
    pixel_b()
    pixel_c()
    amux32()
    osel8()
    lines = tile()
    tb(lines)
    pixel_tb("davis_pixel_v2", "A rev 2", 2.43, 2.25, True, False)
    pixel_tb("dvs_pixel", "B", 2.43, 2.25, False, False)
    pixel_tb("hs_pixel", "C", 0.32, 0.50, True, True)
    print("wrote rev-2 cells and the 27-pixel tile")
