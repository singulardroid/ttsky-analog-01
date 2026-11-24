#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Vorctis Digital. Research and educational use; not a product. Third-party patents: see PATENTS.md at the repo root.
"""
Top level of the Tiny Tapeout GF180 tile: everything that gets laid out.

  python3 build_top.py      # writes the cells below (runs build_schematics.py first)

  davis_pixel   one DAVIS pixel: photodiode + blocks 3, 2, 4, 5 + inverters + 4T APS
  emu_bank      block 1 + per-pixel 1/500 current sinks, EMU_EN and STEP switches
  biasgen       VDB, IB_SF, IB_BUF from one master current (ua[2])
  amux16        16:1 analog monitor mux (pixel x node)
  tielo         NMOS tie-low for unused digital outputs
  tt_um_singulardroid_davis   the tile: 2x2 pixels + emu_bank + biasgen + amux16 + obuf
  tb_tt_um_singulardroid_davis  testbench of the whole tile
"""
import build_schematics as B
from build_schematics import cell, pins, use, tb_common, SYMS
from xschem_gen import Sch

for f in (B.block1, B.block2, B.block3, B.block4, B.block5, B.helpers, B.top):
    f()

NODES = ["VLOG", "VSF", "VDIFF", "COL"]


# ----------------------------------------------------------------------------- pixel
def pixel():
    L = ["VDD", "PD", "VPR", "VDB", "VON", "VOFF", "IB_SF", "RST", "RST_B", "TX_B", "SEL", "VSS"]
    R = ["ON", "OFF"] + NODES
    cell("davis_pixel", L, R, {"PD": "inout"})
    s = Sch("davis_pixel  -  one DAVIS pixel of the 2x2 array (= davis_px without emulator, mux and pin driver)")
    s.text("PD is a pin so the shared emulator bank can sink current into it; the real photodiode D1 sits on the same node.",
           -400, -640)
    s.text("PATENT NOTE: shared-photodiode DAVIS (US9631974 / EP2795894B1) - research use; see PATENTS.md.",
           -400, -600, layer=7)
    s.dev("symbols/diode_nw2ps_03v3.sym", -950, 100, "name=D1\nmodel=diode_nw2ps_03v3\nr_w=8u\nr_l=8u\nm=1",
          {"p": "VSS", "m": "PD"})
    s.text("D1: n-well/p-sub photodiode 8x8 um", -1050, 200)
    use(s, "logpr", "x3", -500, -250, dict(VDD="VDD", VPR="VPR", PD="PD", VSS="VSS", VLOG="VLOG", VFB="vint"))
    use(s, "sf_buf", "x2", 250, -250, dict(VDD="VDD", VIN="VLOG", IBIAS="IB_SF", VSS="VSS", VOUT="VSF"))
    use(s, "diffamp", "x4", 1000, -250, dict(VDD="VDD", VIN="VSF", VDB="VDB", RST="RST", VSS="VSS", VOUT="VDIFF"))
    use(s, "cmp_onoff", "x5", 1750, -250, dict(VDD="VDD", VDIFF="VDIFF", VON="VON", VOFF="VOFF", VSS="VSS",
                                               ON="on_a", OFF="off_a"))
    use(s, "inv", "xi1", 2500, -350, dict(VDD="VDD", A="on_a", VSS="VSS", Y="on_b"))
    use(s, "inv", "xi2", 3200, -350, dict(VDD="VDD", A="on_b", VSS="VSS", Y="ON"))
    use(s, "inv", "xi3", 2500, -150, dict(VDD="VDD", A="off_a", VSS="VSS", Y="OFF"))
    s.pfet("Mrst", -500, 250, "vint", "RST_B", "VDD", "VDD", 0.84, 0.28)
    s.pfet("Mtx", -150, 250, "vs", "TX_B", "vint", "VDD", 0.42, 0.28)
    s.two("capa.sym", "Cs", 150, 400, "vs", "VSS", "value=16f m=1")
    s.text("Cs: layout = cap_nmos_03v3 2x2 um (~16 fF). Ideal in the schematic (PDK MOS-cap model stalls ngspice).",
           0, 520)
    s.nfet("Msfa", 450, 250, "VDD", "vs", "nsf", "VSS", 1, 0.5)
    s.nfet("Msel", 800, 250, "nsf", "SEL", "COL", "VSS", 1, 0.28)
    s.nfet("Mcol", 1150, 250, "COL", "IB_SF", "VSS", "VSS", 2, 1)
    s.text("Each pixel has its own COL (and column sink Mcol), so the 4 pixels never fight over one line.", -550, 470)
    pins(s, L, R, x0=-2000, x1=3700, y0=-350)
    s.save("davis_pixel.sch")


# ----------------------------------------------------------------------------- emulator bank
def emu_bank():
    L = ["VDD", "IPH", "EMU_EN", "STEP", "VSS"]
    R = ["PD0", "PD1", "PD2", "PD3"]
    cell("emu_bank", L, R, {p: "inout" for p in R})
    s = Sch("emu_bank  -  photocurrent emulator for 4 pixels:  I(PDi) = IPH/500 (EMU_EN=1)  +  IPH/1000 (STEP=1, a +50 % step)")
    s.text("Block 1 (IPH/100, sources) -> Mk1 diode (m=10) -> per pixel Mk2 (m=2, /5) via switch Men, and Mks (m=1, /10) "
           "with its drain on PD.", -400, -640)
    s.text("STEP switches the SOURCE of each Mks to VSS (Msw). Nothing switches on the high-impedance PD node or on emu_src: "
           "a drain-side switch and a gate-side switch both caused false OFF events at the step edge.", -400, -680)
    s.text("IPH 10 uA on ua[0] -> 20 nA per pixel, 30 nA with STEP.  Range 1-100 uA -> 2-200 nA.", -400, -600)
    use(s, "photo_emul", "x1", -1300, -250, dict(VDD="VDD", IIN="IPH", VSS="VSS", IOUT="emu_src"))
    s.nfet("Mk1", -1300, 100, "emu_src", "emu_src", "VSS", "VSS", 1, 1, m=10, flip=1)
    for i in range(4):
        x = -800 + 600 * i
        s.nfet(f"Mk2_{i}", x, 100, f"e{i}", "emu_src", "VSS", "VSS", 1, 1, m=2)
        s.nfet(f"Men_{i}", x, -150, f"PD{i}", "EMU_EN", f"e{i}", "VSS", 1, 0.5)
        s.nfet(f"Mks_{i}", x + 280, 100, f"PD{i}", "emu_src", f"ss{i}", "VSS", 1, 1, m=1)
        s.nfet(f"Msw_{i}", x + 280, 400, f"ss{i}", "STEP", "VSS", "VSS", 2, 0.28)
    pins(s, L, R, x0=-1900, x1=2000, y0=-350)
    s.save("emu_bank.sch")


# ----------------------------------------------------------------------------- bias generator
def biasgen():
    L = ["VDD", "IBIAS", "VSS"]
    R = ["VDB", "IB_SF", "IB_BUF"]
    cell("biasgen", L, R, {"IB_SF": "out", "IB_BUF": "out"})
    s = Sch("biasgen  -  bias currents from one master current: IBIAS = 1 uA INTO ua[2]")
    s.text("Mb0 diode (m=2, 0.5 uA/unit).  Mn1 -> Mpdb diode (= diffamp load 2/2) -> VDB for 0.5 uA per pixel.", -400, -640)
    s.text("Mn2 (1 uA) -> Mpb diode m=10 (0.1 uA/unit) -> Mpsf m=28 = 2.8 uA into the 27 pixel SF diodes (IB_SF, ~0.1 uA each; "
           "was m=4 for the 4-pixel tile), Mpbuf W=20 m=10 = 10 uA into obuf (IB_BUF).", -400, -600)
    s.text("VPR, VON, VOFF come from pins ua[5], ua[3], ua[4] so they can be trimmed per chip and per corner.",
           -400, -560)
    s.nfet("Mb0", -500, 150, "IBIAS", "IBIAS", "VSS", "VSS", 2, 1, m=2, flip=1)
    s.nfet("Mn1", -150, 150, "VDB", "IBIAS", "VSS", "VSS", 2, 1)
    s.pfet("Mpdb", -150, -250, "VDB", "VDB", "VDD", "VDD", 2, 2, flip=1)
    s.nfet("Mn2", 250, 150, "pb", "IBIAS", "VSS", "VSS", 2, 1, m=2)
    s.pfet("Mpb", 250, -250, "pb", "pb", "VDD", "VDD", 2, 1, m=10, flip=1)
    s.pfet("Mpsf", 600, -250, "IB_SF", "pb", "VDD", "VDD", 2, 1, m=28)
    s.pfet("Mpbuf", 950, -250, "IB_BUF", "pb", "VDD", "VDD", 20, 1, m=10)
    pins(s, L, R, x0=-1000, x1=1500, y0=-350)
    s.save("biasgen.sch")


# ----------------------------------------------------------------------------- 16:1 mux
def amux16():
    L = ["VDD"] + [f"IN{i}" for i in range(16)] + ["S0", "S1", "S2", "S3", "VSS"]
    R = ["OUT"]
    cell("amux16", L, R, {"OUT": "inout"})
    s = Sch("amux16  -  16:1 analog monitor mux.  S1 S0 = node (VLOG/VSF/VDIFF/COL),  S3 S2 = pixel 0..3")
    for g in range(4):
        use(s, "amux4", f"xg{g}", -200, -300 + 450 * g,
            dict(VDD="VDD", IN0=f"IN{4*g}", IN1=f"IN{4*g+1}", IN2=f"IN{4*g+2}", IN3=f"IN{4*g+3}",
                 S0="S0", S1="S1", VSS="VSS", OUT=f"m{g}"))
    use(s, "amux4", "xo", 600, 300, dict(VDD="VDD", IN0="m0", IN1="m1", IN2="m2", IN3="m3",
                                         S0="S2", S1="S3", VSS="VSS", OUT="OUT"))
    pins(s, L, R, x0=-1100, x1=1200, y0=-500)
    s.save("amux16.sch")


def tielo():
    L, R = ["VDD", "VSS"], ["Y"]
    cell("tielo", L, R)
    s = Sch("tielo  -  holds an unused digital output low (no direct short between a pin and VGND)")
    s.nfet("Mn", 0, 0, "Y", "VDD", "VSS", "VSS", 0.5, 0.28)
    pins(s, L, R, x0=-500, x1=500)
    s.save("tielo.sch")


# ----------------------------------------------------------------------------- the tile
TOP = "tt_um_singulardroid_davis"
TL = ["VDPWR", "VGND", "ui_in[7:0]", "uio_in[7:0]", "ena", "clk", "rst_n"]
TR = ["uo_out[7:0]", "uio_out[7:0]", "uio_oe[7:0]", "ua[7:0]"]

PINMAP = [  # shown on the schematic and in the docs
    ("ua[0]", "IPH", "emulator reference current, 1-100 uA into the pin (10 uA -> 20 nA per pixel)"),
    ("ua[1]", "AMON", "buffered monitor output (amux16 -> obuf)"),
    ("ua[2]", "IBIAS", "master bias current, 1 uA into the pin"),
    ("ua[3]", "VON", "ON threshold voltage (~2.5 V), trim per chip"),
    ("ua[4]", "VOFF", "OFF threshold voltage (~2.25 V), trim per chip"),
    ("ua[5]", "VPR", "photoreceptor bias voltage (~2.7 V)"),
    ("ui_in[0]", "RST", "diff-amp reset, all pixels (active high)"),
    ("ui_in[1]", "RST_B", "APS reset (active low; hold low = DVS only)"),
    ("ui_in[2]", "TX_B", "APS global shutter (active low)"),
    ("ui_in[3]", "SEL", "APS row select -> each pixel drives its own COL"),
    ("ui_in[4]", "EMU_EN", "emulator current on"),
    ("ui_in[5]", "STEP", "+50 % emulator step on all 4 pixels"),
    ("ui_in[6]", "S0", "monitor node select bit 0"),
    ("ui_in[7]", "S1", "monitor node select bit 1"),
    ("uio_in[0]", "S2", "monitor pixel select bit 0"),
    ("uio_in[1]", "S3", "monitor pixel select bit 1"),
    ("uo_out[0..7]", "ON0 OFF0 ... ON3 OFF3", "event outputs of pixels 0-3"),
]


def tile():
    cell(TOP, TL, TR, {"VDPWR": "inout", "VGND": "inout", "ua[7:0]": "inout"})
    s = Sch(f"{TOP}  -  Tiny Tapeout GF180 analog tile (1x2): 2x2 DAVIS pixels + emulator + bias + monitor")
    y = -640
    for p, n, d in PINMAP:
        s.text(f"{p:<13} {n:<22} {d}", -400, y, size=0.25)
        y += 26
    s.text("Unused: uio_in[7:2], ena, clk, rst_n (no connect); uio_out / uio_oe tied low (tielo); ua[7:6] not usable on TT.",
           -400, y + 10, size=0.25)
    V, G = "VDPWR", "VGND"
    use(s, "biasgen", "xbias", -1900, 250, dict(VDD=V, IBIAS="ua[2]", VSS=G, VDB="VDB", IB_SF="IB_SF", IB_BUF="IB_BUF"))
    use(s, "emu_bank", "xemu", -1900, 850, dict(VDD=V, IPH="ua[0]", EMU_EN="ui_in[4]", STEP="ui_in[5]", VSS=G,
                                                PD0="pd0", PD1="pd1", PD2="pd2", PD3="pd3"))
    mux = {}
    for i in range(4):
        x, yy = -700 + 1000 * (i % 2), 200 + 650 * (i // 2)
        use(s, "davis_pixel", f"xp{i}", x, yy,
            dict(VDD=V, PD=f"pd{i}", VPR="ua[5]", VDB="VDB", VON="ua[3]", VOFF="ua[4]", IB_SF="IB_SF",
                 RST="ui_in[0]", RST_B="ui_in[1]", TX_B="ui_in[2]", SEL="ui_in[3]", VSS=G,
                 ON=f"uo_out[{2*i}]", OFF=f"uo_out[{2*i+1}]",
                 VLOG=f"vlog{i}", VSF=f"vsf{i}", VDIFF=f"vdiff{i}", COL=f"col{i}"))
        for k, n in enumerate(NODES):
            mux[f"IN{4*i+k}"] = f"{n.lower()}{i}"
        s.text(f"pixel {i}", x - 40, yy - 160, size=0.4, layer=4)
    mux.update(VDD=V, VSS=G, S0="ui_in[6]", S1="ui_in[7]", S2="uio_in[0]", S3="uio_in[1]", OUT="amon_i")
    use(s, "amux16", "xmux", 1500, 350, mux)
    use(s, "obuf", "xbuf", 1500, 1050, dict(VDD=V, VIN="amon_i", IBIAS="IB_BUF", VSS=G, VOUT="ua[1]"))
    # ties for unused outputs
    for k, bus in enumerate(("uio_out", "uio_oe")):
        for i in range(8):
            use(s, "tielo", f"xt_{bus}{i}", 2400 + 550 * k, -200 + 130 * i, dict(VDD=V, VSS=G, Y=f"{bus}[{i}]"))
    # no-connects
    nc = [f"uio_in[{i}]" for i in range(2, 8)] + ["ena", "clk", "rst_n", "ua[6]", "ua[7]"]
    for i, n in enumerate(nc):
        x, yy = 3550, -200 + 60 * i
        s.wire(x, yy, x + 40, yy, n)
        s.label(x, yy, n, "L")
        s.comp("noconn.sym", x + 40, yy, f"name=nc{i}")
    pins(s, TL, TR, x0=-2800, x1=4200, y0=-300)
    s.save(f"{TOP}.sch")

    # ------------------------------------------------------------- testbench
    t = Sch(f"tb_{TOP}  -  whole tile: emulator step on all 4 pixels, monitor of pixel 2, APS frame")
    bus = lambda n: ",".join(f"{n}{i}" for i in range(7, -1, -1))   # plain net names: no [] in tcleval formats
    nets = {"VDPWR": "VDPWR", "VGND": "0", "ui_in[7:0]": bus("ui"), "uio_in[7:0]": bus("uioi"), "ena": "VDPWR",
            "clk": "0", "rst_n": "VDPWR", "uo_out[7:0]": bus("uo"), "uio_out[7:0]": bus("uioo"),
            "uio_oe[7:0]": bus("uiooe"), "ua[7:0]": bus("ua")}
    use(t, TOP, "x1", 0, 0, nets)
    src = [("V1", "VDPWR", "3.3"),
           ("Vrst", "ui0", '"pulse(0 3.3 0 10n 10n 2u 100u)"'),
           ("Vrstb", "ui1", '"pwl(0 0 20u 0 20.01u 0)"'),
           ("Vtxb", "ui2", '"pwl(0 0 24u 0 24.01u 0)"'),
           ("Vsel", "ui3", "0"),
           ("Vemu", "ui4", "3.3"),
           ("Vstep", "ui5", '"pwl(0 0 150u 0 150.05u 3.3 350u 3.3 350.05u 0)"'),
           ("Vs0", "ui6", "0"), ("Vs1", "ui7", "3.3"),
           ("Vs2", "uioi0", "0"), ("Vs3", "uioi1", "3.3"),
           ("Von", "ua3", "2.5"), ("Voff", "ua4", "2.25"), ("Vpr", "ua5", "2.7")]
    for i in range(2, 8):
        src.append((f"Vu{i}", f"uioi{i}", "0"))
    for i, (n, net, val) in enumerate(src):
        x, yy = -1300 + 110 * (i % 8), -500 + 300 * (i // 8)
        t.two("vsource.sym", n, x, yy, net, "0", f"value={val}" + (" savecurrent=false" if n == "V1" else ""))
        t.gnd(x, yy + 60)
    t.two("isource.sym", "Iph", -1300, 300, "VDPWR", "ua0", "value=10u")
    t.two("isource.sym", "Ibias", -1150, 300, "VDPWR", "ua2", "value=1u")
    t.two("res.sym", "Ramon", 400, 300, "ua1", "amon_pad", "value=500 m=1")
    t.two("capa.sym", "Camon", 550, 300, "amon_pad", "0", "value=5p m=1")
    t.text("Monitor = pixel 2 (S3 S2 = 10), VDIFF (S1 S0 = 10).  STEP on 150-350 us = +50 % on all pixels.", -1300, 650)
    ic = " ".join(f"v(x1.xp{i}.x4.x)=0" for i in range(4))
    tb_common(t, f"""
.ic {ic}
.control
save all
* ---- run 1: DVS events on all four pixels, monitor shows pixel 2 VDIFF
tran 0.2u 500u
meas tran vdb   find v(x1.vdb) at=140u
meas tran ibsf  find v(x1.ib_sf) at=140u
meas tran ibbuf find v(x1.ib_buf) at=140u
meas tran vlog2 find v(x1.vlog2) at=140u
meas tran vdiff2 find v(x1.vdiff2) at=140u
meas tran amon  find v(amon_pad) at=140u
meas tran on0  when v(uo0)=1.65 rise=1
meas tran off0 when v(uo1)=1.65 rise=1
meas tran on1  when v(uo2)=1.65 rise=1
meas tran off1 when v(uo3)=1.65 rise=1
meas tran on2  when v(uo4)=1.65 rise=1
meas tran off2 when v(uo5)=1.65 rise=1
meas tran on3  when v(uo6)=1.65 rise=1
meas tran off3 when v(uo7)=1.65 rise=1
meas tran pre_on_max  max v(uo0) from=3u to=149u
meas tran pre_off_max max v(uo1) from=3u to=149u
meas tran uio_max max v(uioo3) from=3u to=499u
let iv = -i(v1)
meas tran idd avg iv from=110u to=140u
write tb_{TOP}.raw
set appendwrite
* ---- run 2: APS frame on pixel 2's COL through the monitor (S1 S0 = 11)
alter Vs0 dc=3.3
alter Vsel dc=3.3
alter @Vrstb[pwl] = [ 0 0 20u 0 20.01u 3.3 ]
alter @Vtxb[pwl] = [ 0 0 24u 0 24.01u 3.3 ]
alter @Vstep[pwl] = [ 0 0 150u 0 150.05u 0 350u 0 350.05u 0 ]
tran 0.1u 50u
meas tran aps_rst find v(amon_pad) at=19u
meas tran aps_sig find v(amon_pad) at=40u
write tb_{TOP}.raw
.endc
""", x=900)
    t.save(f"tb_{TOP}.sch")


if __name__ == "__main__":
    pixel()
    emu_bank()
    biasgen()
    amux16()
    tielo()
    tile()
    print("written: davis_pixel, emu_bank, biasgen, amux16, tielo,", TOP)
