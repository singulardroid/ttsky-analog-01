#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Vorctis Digital. Research and educational use; not a product. Third-party patents: see PATENTS.md at the repo root.
"""
Writes every GF180 schematic, symbol and testbench in this folder.

  python3 build_schematics.py        # (re)generates *.sch / *.sym

Blocks (same circuits as the SKY130 lab sheets, re-sized/re-biased for
GF180MCU-D 3.3 V devices nfet_03v3 / pfet_03v3):
  1 photo_emul   photocurrent emulator, two cascaded 10:1 mirrors
  2 sf_buf       NMOS source follower with mirrored bias
  3 logpr        logarithmic photoreceptor (feedback drain on pin VFB)
  4 diffamp      switched-capacitor differencing amplifier
  5 cmp_onoff    ON / OFF threshold comparators
  6 davis_px     DAVIS pixel built from 1-5 + photodiode, APS, output path
Helpers used by 6: inv, tgate, amux4 (4:1 analog monitor mux), obuf (pin
driver, PMOS-input OTA follower).
"""
from xschem_gen import Sch, make_sym, NFET, PFET

MODELS = """
.option klu
.include $::180MCU_MODELS/design.ngspice
.lib $::180MCU_MODELS/sm141064.ngspice typical
.lib $::180MCU_MODELS/sm141064.ngspice diode_typical
.lib $::180MCU_MODELS/sm141064.ngspice moscap_typical
"""

SYMS = {}


INOUT = set()   # pins declared inout in the current cell's symbol


def cell(name, left, right, dirs=None):
    SYMS[name] = (left, right)
    INOUT.clear()
    INOUT.update(p for p, d in (dirs or {}).items() if d == "inout")
    make_sym(f"{name}.sym", name, left, right, dirs or {})


def pins(s, left, right, x0=-700, x1=700, y0=-300):
    for i, p in enumerate(left):
        s.pin("iopin" if p in INOUT else "ipin", p, x0, y0 + 40 * i)
    for i, p in enumerate(right):
        s.pin("iopin" if p in INOUT else "opin", p, x1, y0 + 40 * i)


def use(s, name, inst, x, y, nets):
    left, right = SYMS[name]
    s.inst(f"{name}.sym", inst, x, y, left, right, nets)


def tb_common(s, control, x=600, y=-650):
    s.code("MODELS", -650, 500, MODELS, tcleval=True)
    s.code("CONTROL", x, y, control)


# ======================================================================
# 1  photocurrent emulator
# ======================================================================
def block1():
    L, R = ["VDD", "IIN", "VSS"], ["IOUT"]
    cell("photo_emul", L, R)
    s = Sch("Block 1  photo_emul  (GF180MCU-D, 3.3 V)   Iout = Iin / 100")
    s.text("M1:M2 = 10:1 NMOS, M3:M4 = 10:1 PMOS. Same sizes as the SKY130 cell; "
           "W/L now in metres (u suffix) and GF180 3.3 V devices.", -400, -640)
    s.nfet("M1", -150, 0, "IIN", "IIN", "VSS", "VSS", 1, 1, m=10, flip=1)
    s.nfet("M2", 100, 0, "net1", "IIN", "VSS", "VSS", 1, 1, m=1)
    s.pfet("M3", 300, -250, "net1", "net1", "VDD", "VDD", 2, 1, m=10, flip=1)
    s.pfet("M4", 550, -250, "IOUT", "net1", "VDD", "VDD", 2, 1, m=1)
    pins(s, L, R, x0=-700, x1=900)
    s.save("photo_emul.sch")

    t = Sch("tb_photo_emul  -  block 1 testbench, GF180MCU-D")
    use(t, "photo_emul", "x1", 0, 0, dict(VDD="VDD", IIN="iin", VSS="0", IOUT="iout"))
    t.two("vsource.sym", "V1", -500, 0, "VDD", "0", "value=3.3 savecurrent=false")
    t.two("isource.sym", "Iin", -350, -150, "VDD", "net_i", "value=\"dc 1u pulse(1u 10u 1u 1n 1n 5u 10u)\"")
    t.two("ammeter.sym", "Vamm", -350, 0, "net_i", "pad", "savecurrent=true")
    t.two("res.sym", "R1", -350, 150, "pad", "iin", "value=500 m=1")
    t.two("capa.sym", "C1", -200, 150, "pad", "0", "value=5p m=1")
    t.two("vsource.sym", "Vout", 300, 100, "iout", "0", "value=1.65 savecurrent=false")
    t.gnd(-500, 120)
    t.text("pin model: 500 ohm + 5 pF (TT analog path; GF180 numbers not published, SKY130 spec used)", -600, 300)
    tb_common(t, """
.option savecurrents
.control
save all
* 1: Iin 100 nA .. 100 uA at Vout = 1.65 V (mid-rail)
dc Iin 100n 100u 100n
let ratio = abs(i(vout))/abs(i(vamm))
plot abs(i(vout)) abs(i(vamm)) xlog ylog title 'Iout and Iin vs Iin'
plot ratio xlog title 'mirror ratio Iout/Iin (ideal 0.01)'
meas dc r_100n find ratio at=100n
meas dc r_1u   find ratio at=1u
meas dc r_10u  find ratio at=10u
meas dc r_99u  find ratio at=99u
meas dc vgs_10u find v(iin) at=10u
write tb_photo_emul.raw
set appendwrite
* 2: low end 10 nA .. 1 uA
dc Iin 10n 1u 10n
let ratio_lo = abs(i(vout))/abs(i(vamm))
meas dc r_10n find ratio_lo at=10n
write tb_photo_emul.raw
* 3: Vout = 0.5 / 1.5 / 2.5 V (where the emulator output sits)
dc Iin 100n 100u 100n Vout 0.5 2.5 1.0
plot abs(i(vout)) xlog ylog title 'Iout at Vout = 0.5 / 1.5 / 2.5 V'
write tb_photo_emul.raw
* 4: leakage floor with the input off, 27 and 85 C
alter Iin dc=0
op
print abs(i(vout))
option temp=85
op
print abs(i(vout))
option temp=27
* 5: transient 1 -> 10 -> 1 uA through the pin model
alter Iin dc=1u
tran 10n 12u
plot v(pad) v(iin) title 'pad and gate node during the step'
plot abs(i(vout))*100 abs(i(vamm)) title 'Iin and 100 x Iout'
meas tran iout_lo find i(vout) at=0.9u
meas tran iout_hi find i(vout) at=5.9u
write tb_photo_emul.raw
.endc
""")
    t.save("tb_photo_emul.sch")


# ======================================================================
# 2  source follower
# ======================================================================
def block2():
    L, R = ["VDD", "VIN", "IBIAS", "VSS"], ["VOUT"]
    cell("sf_buf", L, R)
    s = Sch("Block 2  sf_buf  -  NMOS source follower, mirrored bias (GF180MCU-D)")
    s.text("Msf body = VSS (common p-substrate) -> gain ~0.79. Level shift ~0.88 V at 1 uA.", -400, -640)
    s.nfet("Msf", 100, -200, "VDD", "VIN", "VOUT", "VSS", 4, 0.5)
    s.nfet("Mb", 100, 100, "VOUT", "IBIAS", "VSS", "VSS", 2, 1)
    s.nfet("Mb1", -200, 100, "IBIAS", "IBIAS", "VSS", "VSS", 2, 1, flip=1)
    pins(s, L, R)
    s.save("sf_buf.sch")

    t = Sch("tb_sf_buf  -  block 2 testbench, GF180MCU-D")
    use(t, "sf_buf", "x1", 0, 0, dict(VDD="VDD", VIN="vin", IBIAS="ibias", VSS="0", VOUT="vout"))
    t.two("vsource.sym", "V1", -550, 0, "VDD", "0", "value=3.3 savecurrent=false")
    t.two("vsource.sym", "Vin", -400, 100, "vin", "0", "value=\"dc 1.65 pulse(1.65 1.7 1u 1n 1n 5u 10u)\"")
    t.two("isource.sym", "Ibias", -250, -150, "VDD", "ibias", "value=1u")
    t.two("res.sym", "Rsw", 300, 50, "vout", "vpin", "value=500 m=1")
    t.two("capa.sym", "Cload", 450, 50, "vpin", "0", "value=5p m=1")
    t.gnd(-550, 120)
    tb_common(t, """
.control
save all
* 1: DC transfer, gain = slope, shift = Vin - Vout
dc Vin 0 3.3 0.01
let gain = deriv(v(vout))
plot v(vout) v(vin) title 'source follower DC transfer'
meas dc g_165 find gain at=1.65
meas dc vout_165 find v(vout) at=1.65
meas dc vout_1v0 find v(vout) at=1.0
write tb_sf_buf.raw
set appendwrite
* 2/3: 50 mV step into 500 ohm + 5 pF at 1 uA and 10 uA
foreach ib 1u 10u
  alter Ibias dc=$ib
  tran 10n 12u
  plot v(vin) v(vpin) title 'step response'
  meas tran va find v(vpin) at=0.9u
  meas tran vb find v(vpin) at=5.9u
  let lo = va+0.1*(vb-va)
  let hi = va+0.9*(vb-va)
  meas tran t_rise trig v(vpin) val=$&lo rise=1 targ v(vpin) val=$&hi rise=1
  meas tran t_fall trig v(vpin) val=$&hi fall=1 targ v(vpin) val=$&lo fall=1
  write tb_sf_buf.raw
end
.endc
""")
    t.save("tb_sf_buf.sch")


# ======================================================================
# 3  log photoreceptor
# ======================================================================
def block3():
    L, R = ["VDD", "VPR", "PD", "VSS"], ["VLOG", "VFB"]
    cell("logpr", L, R, {"VFB": "inout", "PD": "inout"})
    s = Sch("Block 3  logpr  -  logarithmic photoreceptor (GF180MCU-D)")
    s.text("New vs SKY130: Mfb drain is pin VFB (tie to VDD for the plain DVS front end; "
           "in the DAVIS pixel it is the APS integration node).", -400, -640)
    s.pfet("Mp", 200, -250, "VLOG", "VPR", "VDD", "VDD", 2, 2)
    s.nfet("Mn", 200, 50, "VLOG", "PD", "VSS", "VSS", 2, 1)
    s.nfet("Mfb", -200, -100, "VFB", "VLOG", "PD", "VSS", 1, 1, flip=1)
    pins(s, L, R)
    s.save("logpr.sch")

    t = Sch("tb_logpr  -  block 3 testbench, GF180MCU-D   (Vpr = 2.7 V -> ~1 nA in Mp)")
    use(t, "logpr", "x1", 0, 0, dict(VDD="VDD", VPR="vpr", PD="pd", VSS="0", VLOG="vlog", VFB="VDD"))
    t.two("vsource.sym", "V1", -550, 0, "VDD", "0", "value=3.3 savecurrent=false")
    t.two("vsource.sym", "Vpr", -400, 100, "vpr", "0", "value=2.7")
    t.two("isource.sym", "Iph", 300, 150, "pd", "0", "value=\"dc 10n pulse(10n 20n 20u 1n 1n 40u 80u)\"")
    t.two("capa.sym", "Cpd", 450, 150, "pd", "0", "value=100f m=1")
    t.gnd(-550, 120)
    tb_common(t, """
.control
save all
* 1: Vlog vs Iph, one point per decade (op), then a fine sweep per decade
foreach ip 100p 1n 10n 100n 1u
  alter Iph dc=$ip
  op
  print v(vlog) v(pd)
end
alter Iph dc=10n
dc Iph 1n 10n 100p
plot v(vlog) xlog title 'Vlog vs Iph, 1 - 10 nA'
write tb_logpr.raw
set appendwrite
* 2: one-octave step 10 -> 20 nA
tran 20n 100u
plot v(vlog) title 'Vlog, Iph 10 -> 20 nA at 20 us'
meas tran va find v(vlog) at=19u
meas tran vb find v(vlog) at=59u
let dv = vb-va
let v90 = va+0.9*dv
print dv
meas tran t90 when v(vlog)=$&v90 rise=1
write tb_logpr.raw
* 3: same contrast ten times darker, 1 -> 2 nA
alter @Iph[pulse] = [ 1n 2n 20u 1n 1n 40u 80u ]
alter Iph dc = 1n
tran 20n 100u
meas tran va find v(vlog) at=19u
meas tran vb find v(vlog) at=59u
let dv = vb-va
let v90 = va+0.9*dv
print dv
meas tran t90 when v(vlog)=$&v90 rise=1
write tb_logpr.raw
.endc
""")
    t.save("tb_logpr.sch")


# ======================================================================
# 4  differencing amplifier
# ======================================================================
def block4():
    L, R = ["VDD", "VIN", "VDB", "RST", "VSS"], ["VOUT"]
    cell("diffamp", L, R)
    s = Sch("Block 4  diffamp  -  switched-capacitor differencing amp (GF180MCU-D)")
    s.text("C1/C2 = 200f/20f ideal here. On Tiny Tapeout GF180 there is no MIM (needs Metal 5): "
           "both become metal finger (MOM) caps, values from extraction.", -400, -640)
    s.pfet("Mdp", 250, -250, "VOUT", "VDB", "VDD", "VDD", 2, 2)
    s.nfet("Mdn", 250, 50, "VOUT", "X", "VSS", "VSS", 2, 1)
    s.nfet("Mr", -100, -250, "X", "RST", "VOUT", "VSS", 0.42, 0.5)
    s.two("capa.sym", "C1", -350, 50, "VIN", "X", "value=200f m=1")
    s.two("capa.sym", "C2", -100, 50, "X", "VOUT", "value=20f m=1")
    pins(s, L, R)
    s.save("diffamp.sch")

    t = Sch("tb_diffamp  -  block 4 testbench, GF180MCU-D  (Vdb = 2.35 V -> ~0.5 uA)")
    use(t, "diffamp", "x1", 0, 0, dict(VDD="VDD", VIN="vin", VDB="vdb", RST="rst", VSS="0", VOUT="vout"))
    t.two("vsource.sym", "V1", -650, 0, "VDD", "0", "value=3.3 savecurrent=false")
    t.two("vsource.sym", "Vdb", -500, 150, "vdb", "0", "value=2.35")
    t.two("vsource.sym", "Vrst", -350, 150, "rst", "0",
          "value=\"pwl(0 3.3 1u 3.3 1.01u 0 20u 0 20.01u 3.3 21u 3.3 21.01u 0 30u 0)\"")
    t.two("vsource.sym", "Vin", -200, 150, "vin", "0",
          "value=\"pwl(0 0.9 5u 0.9 5.01u 0.91 15u 0.91 15.01u 0.89 25u 0.89 25.01u 0.9 30u 0.9)\"")
    t.gnd(-650, 120)
    tb_common(t, """
.ic v(x1.x)=0
.control
save all
tran 5n 30u
plot v(vin) title 'input: +10 / -20 / +10 mV steps'
plot v(vout) v(x1.x) title 'Vdiff (out) and node X'
meas tran v_park find v(vout) at=0.9u
meas tran v_rel  find v(vout) at=4u
meas tran v_s1   find v(vout) at=14.9u
meas tran v_s2   find v(vout) at=19.9u
meas tran v_rel2 find v(vout) at=24u
let g1 = (v_s1-v_rel)/0.01
let g2 = (v_s2-v_s1)/(-0.02)
print g1 g2
write tb_diffamp.raw
.endc
""")
    t.save("tb_diffamp.sch")


# ======================================================================
# 5  ON / OFF comparators
# ======================================================================
def block5():
    L, R = ["VDD", "VDIFF", "VON", "VOFF", "VSS"], ["ON", "OFF"]
    cell("cmp_onoff", L, R)
    s = Sch("Block 5  cmp_onoff  -  ON / OFF comparators (GF180MCU-D)")
    s.text("Changed vs SKY130: OFF side is now NMOS input + PMOS threshold load (like ON). "
           "A PMOS input would trip at VDD-|Vgs| ~2.4 V, far above the 0.76 V park point at 3.3 V.", -400, -640)
    s.text("ON  -> HIGH when VDIFF falls below its trip (brighter).   OFF -> LOW when VDIFF rises above its trip (darker).",
           -400, -600)
    s.pfet("Mpon", -150, -250, "ON", "VON", "VDD", "VDD", 2, 1)
    s.nfet("Mon", -150, 50, "ON", "VDIFF", "VSS", "VSS", 2, 1)
    s.pfet("Mpoff", 300, -250, "OFF", "VOFF", "VDD", "VDD", 2, 1)
    s.nfet("Moff", 300, 50, "OFF", "VDIFF", "VSS", "VSS", 2, 1)
    pins(s, L, R)
    s.save("cmp_onoff.sch")

    t = Sch("tb_cmp_onoff  -  block 5 testbench, GF180MCU-D")
    use(t, "cmp_onoff", "x1", 0, 0, dict(VDD="VDD", VDIFF="vdiff", VON="von", VOFF="voff", VSS="0",
                                         ON="on", OFF="off"))
    t.two("vsource.sym", "V1", -650, 0, "VDD", "0", "value=3.3 savecurrent=false")
    t.two("vsource.sym", "Vdiff", -500, 150, "vdiff", "0", "value=0.76")
    t.two("vsource.sym", "Von", -350, 150, "von", "0", "value=2.5")
    t.two("vsource.sym", "Voff", -200, 150, "voff", "0", "value=2.25")
    t.gnd(-650, 120)
    tb_common(t, """
.control
save all
* 1: ON trip vs Von
foreach v 2.3 2.4 2.5 2.6 2.7
  alter Von dc=$v
  dc Vdiff 0 3.3 0.002
  meas dc trip_on find v(vdiff) when v(on)=1.65 cross=1
end
plot v(on) title 'ON vs Vdiff (last Von)'
write tb_cmp_onoff.raw
set appendwrite
* 2: OFF trip vs Voff
alter Von dc=2.5
foreach v 2.0 2.1 2.2 2.25 2.3
  alter Voff dc=$v
  dc Vdiff 0 3.3 0.002
  meas dc trip_off find v(vdiff) when v(off)=1.65 cross=1
end
plot v(off) title 'OFF vs Vdiff (last Voff)'
* 3: nominal pair, edge steepness
alter Voff dc=2.25
dc Vdiff 0 3.3 0.001
let gon = deriv(v(on))
meas dc trip_on find v(vdiff) when v(on)=1.65 cross=1
meas dc trip_off find v(vdiff) when v(off)=1.65 cross=1
meas dc slope_on find gon when v(on)=1.65 cross=1
write tb_cmp_onoff.raw
.endc
""")
    t.save("tb_cmp_onoff.sch")


# ======================================================================
# helpers for the pixel top level
# ======================================================================
def helpers():
    # inverter
    L, R = ["VDD", "A", "VSS"], ["Y"]
    cell("inv", L, R)
    s = Sch("inv  -  3.3 V CMOS inverter (squares up the comparator outputs)")
    s.pfet("Mp", 0, -150, "Y", "A", "VDD", "VDD", 2, 0.28)
    s.nfet("Mn", 0, 100, "Y", "A", "VSS", "VSS", 1, 0.28)
    pins(s, L, R, x0=-500, x1=500)
    s.save("inv.sch")

    # transmission gate
    L, R = ["VDD", "A", "EN", "ENB", "VSS"], ["B"]
    cell("tgate", L, R, {"A": "inout", "B": "inout"})
    s = Sch("tgate  -  CMOS transmission gate, conducts when EN=1 / ENB=0")
    s.nfet("Mn", 0, 100, "A", "EN", "B", "VSS", 1, 0.28)
    s.pfet("Mp", 0, -150, "A", "ENB", "B", "VDD", 2, 0.28)
    pins(s, L, R, x0=-500, x1=500)
    s.save("tgate.sch")

    # 4:1 analog mux = two levels of 2:1 transmission-gate muxes
    L, R = ["VDD", "IN0", "IN1", "IN2", "IN3", "S0", "S1", "VSS"], ["OUT"]
    cell("amux4", L, R, {"OUT": "inout"})
    s = Sch("amux4  -  4:1 analog monitor mux.  S1 S0 = 00 IN0, 01 IN1, 10 IN2, 11 IN3")
    use(s, "inv", "xs0", -350, -350, dict(VDD="VDD", A="S0", VSS="VSS", Y="S0B"))
    use(s, "inv", "xs1", 250, -350, dict(VDD="VDD", A="S1", VSS="VSS", Y="S1B"))
    use(s, "tgate", "xa", -350, -100, dict(VDD="VDD", A="IN0", EN="S0B", ENB="S0", VSS="VSS", B="m01"))
    use(s, "tgate", "xb", -350, 100, dict(VDD="VDD", A="IN1", EN="S0", ENB="S0B", VSS="VSS", B="m01"))
    use(s, "tgate", "xc", -350, 300, dict(VDD="VDD", A="IN2", EN="S0B", ENB="S0", VSS="VSS", B="m23"))
    use(s, "tgate", "xd", -350, 500, dict(VDD="VDD", A="IN3", EN="S0", ENB="S0B", VSS="VSS", B="m23"))
    use(s, "tgate", "xe", 250, 0, dict(VDD="VDD", A="m01", EN="S1B", ENB="S1", VSS="VSS", B="OUT"))
    use(s, "tgate", "xf", 250, 200, dict(VDD="VDD", A="m23", EN="S1", ENB="S1B", VSS="VSS", B="OUT"))
    pins(s, L, R, x0=-1000, x1=900, y0=-400)
    s.save("amux4.sch")

    # output buffer: PMOS-input 5T OTA as unity-gain follower
    L, R = ["VDD", "VIN", "IBIAS", "VSS"], ["VOUT"]
    cell("obuf", L, R)
    s = Sch("obuf  -  pin driver: PMOS-input OTA in unity gain (range ~0.15 .. 2.1 V)")
    s.text("Why not block 2: an NMOS follower shifts down ~0.9 V, so VDIFF (0.76 V) and VSF (~0.5 V) "
           "would hit ground. TT gives only a passive switch per analog pin - no amplifier.", -400, -640)
    s.text("IBIAS: current INTO the pin (diode Mb1). Ibias = tail current = slew Ibias/C_pin.", -400, -600)
    s.nfet("Mb1", -450, 250, "IBIAS", "IBIAS", "VSS", "VSS", 2, 1, flip=1)
    s.nfet("Mb2", -200, 250, "pb", "IBIAS", "VSS", "VSS", 2, 1)
    s.pfet("Mpb", -200, -300, "pb", "pb", "VDD", "VDD", 4, 1, flip=1)
    s.pfet("Mt", 150, -300, "tail", "pb", "VDD", "VDD", 4, 1)
    s.pfet("Mi1", 0, -80, "n1", "VIN", "tail", "VDD", 8, 1)
    s.pfet("Mi2", 350, -80, "VOUT", "VOUT", "tail", "VDD", 8, 1, flip=1)
    s.nfet("Mm1", 0, 250, "n1", "n1", "VSS", "VSS", 4, 1)
    s.nfet("Mm2", 350, 250, "VOUT", "n1", "VSS", "VSS", 4, 1, flip=1)
    pins(s, L, R, x0=-900, x1=800)
    s.save("obuf.sch")

    t = Sch("tb_obuf  -  pin driver into 500 ohm + 5 pF, Ibias 10 uA")
    use(t, "obuf", "x1", 0, 0, dict(VDD="VDD", VIN="vin", IBIAS="ibias", VSS="0", VOUT="vout"))
    t.two("vsource.sym", "V1", -550, 0, "VDD", "0", "value=3.3 savecurrent=false")
    t.two("vsource.sym", "Vin", -400, 100, "vin", "0", "value=\"dc 0.8 pulse(0.8 0.9 1u 1n 1n 5u 10u)\"")
    t.two("isource.sym", "Ibias", -250, -150, "VDD", "ibias", "value=10u")
    t.two("res.sym", "Rsw", 300, 50, "vout", "vpin", "value=500 m=1")
    t.two("capa.sym", "Cload", 450, 50, "vpin", "0", "value=5p m=1")
    t.gnd(-550, 120)
    tb_common(t, """
.control
save all
dc Vin 0 3.3 0.01
let err = v(vout)-v(vin)
plot v(vout) v(vin) title 'follower DC transfer'
meas dc err_02 find err at=0.2
meas dc err_08 find err at=0.8
meas dc err_15 find err at=1.5
meas dc err_20 find err at=2.0
meas dc err_23 find err at=2.3
write tb_obuf.raw
set appendwrite
tran 5n 12u
plot v(vin) v(vpin) title '100 mV step into the pin model'
meas tran t_rise trig v(vpin) val=0.81 rise=1 targ v(vpin) val=0.89 rise=1
meas tran t_fall trig v(vpin) val=0.89 fall=1 targ v(vpin) val=0.81 fall=1
write tb_obuf.raw
.endc
""")
    t.save("tb_obuf.sch")


# ======================================================================
# 6  DAVIS pixel (test-chip version) built from blocks 1-5
# ======================================================================
TOP_L = ["VDD", "IPH", "EMU_EN", "VPR", "VDB", "VON", "VOFF", "IB_SF", "IB_BUF",
         "RST", "RST_B", "TX_B", "SEL", "S0", "S1", "VSS"]
TOP_R = ["ON", "OFF", "AMON", "PD"]


def top():
    cell("davis_px", TOP_L, TOP_R, {"PD": "inout", "AMON": "out"})
    s = Sch("Schematic 6  davis_px  -  DAVIS pixel for the Tiny Tapeout GF180 test chip, built from blocks 1-5")
    s.text("Signal path: light (photodiode D1) and/or emulator current -> PD -> logpr (3) -> sf_buf (2) -> diffamp (4) -> "
           "cmp_onoff (5) -> inverters -> ON / OFF (digital, to uo[ ] pins)", -400, -640)
    s.text("Frame (APS) path: Mfb drain = vint -> Mrst (reset) / Mtx (global shutter) / Cs / Msfa / Msel -> col.  "
           "RST_B held low = APS off, pixel is a pure DVS.", -400, -600)
    s.text("Monitor: amux4 picks VLOG / VSF / VDIFF / COL (S1 S0 = 00/01/10/11) -> obuf -> AMON (ua pin). "
           "Bias pins are temporary: on chip they come from the bias generator.", -400, -560)
    s.text("PATENT NOTE: shared-photodiode DAVIS (US9631974 / EP2795894B1) - research use; see PATENTS.md.",
           -400, -520, layer=7)
    # --- emulator: block 1 + third 10:1 NMOS stage that SINKS current from PD
    use(s, "photo_emul", "x1", -1800, -250, dict(VDD="VDD", IIN="IPH", VSS="VSS", IOUT="emu_src"))
    s.nfet("Mk1", -1850, 100, "emu_src", "emu_src", "VSS", "VSS", 1, 1, m=10, flip=1)
    s.nfet("Mk2", -1550, 100, "emu_d", "emu_src", "VSS", "VSS", 1, 1)
    s.nfet("Men", -1250, 100, "PD", "EMU_EN", "emu_d", "VSS", 1, 0.5)
    s.text("emulator: IPH/100 (block 1) /10 (Mk1:Mk2) = IPH/1000 sunk from PD when EMU_EN=1", -2000, 260)
    # --- photodiode (real light) on the same node
    s.dev("symbols/diode_nw2ps_03v3.sym", -950, 100, "name=D1\nmodel=diode_nw2ps_03v3\nr_w=8u\nr_l=8u\nm=1",
          {"p": "VSS", "m": "PD"})
    s.text("D1: n-well/p-sub photodiode 8x8 um", -1050, 200)
    # --- pixel chain
    use(s, "logpr", "x3", -500, -250, dict(VDD="VDD", VPR="VPR", PD="PD", VSS="VSS", VLOG="VLOG", VFB="vint"))
    use(s, "sf_buf", "x2", 250, -250, dict(VDD="VDD", VIN="VLOG", IBIAS="IB_SF", VSS="VSS", VOUT="VSF"))
    use(s, "diffamp", "x4", 1000, -250, dict(VDD="VDD", VIN="VSF", VDB="VDB", RST="RST", VSS="VSS", VOUT="VDIFF"))
    use(s, "cmp_onoff", "x5", 1750, -250, dict(VDD="VDD", VDIFF="VDIFF", VON="VON", VOFF="VOFF", VSS="VSS",
                                               ON="on_a", OFF="off_a"))
    use(s, "inv", "xi1", 2500, -350, dict(VDD="VDD", A="on_a", VSS="VSS", Y="on_b"))
    use(s, "inv", "xi2", 3200, -350, dict(VDD="VDD", A="on_b", VSS="VSS", Y="ON"))
    use(s, "inv", "xi3", 2500, -150, dict(VDD="VDD", A="off_a", VSS="VSS", Y="OFF"))
    # --- APS on the feedback drain
    s.pfet("Mrst", -500, 250, "vint", "RST_B", "VDD", "VDD", 0.84, 0.28)
    s.pfet("Mtx", -150, 250, "vs", "TX_B", "vint", "VDD", 0.42, 0.28)
    s.two("capa.sym", "Cs", 150, 400, "vs", "VSS", "value=16f m=1")
    s.text("Cs: layout = cap_nmos_03v3 2x2 um (~16 fF inverted). Ideal here: the PDK's behavioural "
           "MOS-cap model stalls ngspice's time step.", 0, 520)
    s.nfet("Msfa", 450, 250, "VDD", "vs", "nsf", "VSS", 1, 0.5)
    s.nfet("Msel", 800, 250, "nsf", "SEL", "COL", "VSS", 1, 0.28)
    s.nfet("Mcol", 1150, 250, "COL", "IB_SF", "VSS", "VSS", 2, 1)
    s.text("APS 4T global shutter. Mcol = column current sink (copy of the SF bias, would sit at the array edge).",
           -550, 470)
    # --- monitor path
    use(s, "amux4", "x6", 400, 800, dict(VDD="VDD", IN0="VLOG", IN1="VSF", IN2="VDIFF", IN3="COL",
                                         S0="S0", S1="S1", VSS="VSS", OUT="amon_i"))
    use(s, "obuf", "x7", 1250, 800, dict(VDD="VDD", VIN="amon_i", IBIAS="IB_BUF", VSS="VSS", VOUT="AMON"))
    pins(s, TOP_L, TOP_R, x0=-2700, x1=3900, y0=-350)
    s.save("davis_px.sch")

    # ---------------- testbench
    t = Sch("tb_davis_px  -  schematic 6 testbench: emulator events, real-photodiode events, APS frame")
    nets = {p: p.lower() for p in TOP_L + TOP_R}
    nets.update(VDD="VDD", VSS="0")
    use(t, "davis_px", "x1", 0, 0, nets)
    src = [  # name, net, value
        ("V1", "VDD", "3.3"),
        ("Vemu", "emu_en", "3.3"),
        ("Vpr", "vpr", "2.7"),
        ("Vdb", "vdb", "2.35"),
        ("Von", "von", "2.5"),
        ("Voff", "voff", "2.25"),
        ("Vrst", "rst", "\"pulse(0 3.3 0 10n 10n 2u 100u)\""),
        ("Vrstb", "rst_b", "\"pwl(0 0 20u 0 20.01u 0)\""),
        ("Vtxb", "tx_b", "\"pwl(0 0 24u 0 24.01u 0)\""),
        ("Vsel", "sel", "0"),
        ("Vs0", "s0", "0"),
        ("Vs1", "s1", "3.3"),
    ]
    for i, (n, net, val) in enumerate(src):
        t.two("vsource.sym", n, -1300 + 110 * (i % 6), -500 + 300 * (i // 6), net, "0",
              f"value={val}" + (" savecurrent=false" if n == "V1" else ""))
        t.gnd(-1300 + 110 * (i % 6), -440 + 300 * (i // 6))
    t.two("isource.sym", "Iph", -1300, 300, "VDD", "iph_n", "value=\"dc 10u pulse(10u 15u 150u 1u 1u 200u 1)\"")
    t.two("res.sym", "Rph", -1300, 450, "iph_n", "iph", "value=500 m=1")
    t.two("isource.sym", "Isf", -1150, 300, "VDD", "ib_sf", "value=100n")
    t.two("isource.sym", "Ibuf", -1000, 300, "VDD", "ib_buf", "value=10u")
    t.two("isource.sym", "Ilight", -850, 300, "pd", "0", "value=\"dc 0 pulse(0 0 150u 1u 1u 200u 1)\"")
    t.two("res.sym", "Ramon", 400, 300, "amon", "amon_pad", "value=500 m=1")
    t.two("capa.sym", "Camon", 550, 300, "amon_pad", "0", "value=5p m=1")
    t.text("Iph = pin current into ua[0]: 10 uA -> 10 nA at PD; +50 % step at 150 us, back at 350 us. "
           "RST: 2 us reset every 100 us (stands in for the event handshake).", -1300, 650)
    t.text("Ilight = light on the real photodiode (run 2, EMU_EN = 0).", -1300, 690)
    tb_common(t, """
.ic v(x1.x4.x)=0
.control
save all
* ---- run 1: emulator drives PD, DVS only (RST_B low), monitor = VDIFF
tran 0.2u 500u
plot v(x1.vlog) title 'VLOG (log of IPH/1000)'
plot v(x1.vdiff) v(amon_pad) title 'VDIFF in the pixel and on the AMON pin'
plot v(on) v(off)+4 title 'ON / OFF (OFF shifted +4 V)'
meas tran vlog_lo find v(x1.vlog) at=140u
meas tran vlog_hi find v(x1.vlog) at=340u
meas tran vsf     find v(x1.vsf) at=140u
meas tran vdiff_p find v(x1.vdiff) at=140u
meas tran amon_p  find v(amon_pad) at=140u
meas tran vdiff_on find v(x1.vdiff) at=190u
meas tran t_on  when v(on)=1.65 rise=1
meas tran t_off when v(off)=1.65 rise=1
meas tran vdiff_120 find v(x1.vdiff) at=120u
meas tran vdiff_199 find v(x1.vdiff) at=199u
meas tran vdiff_345 find v(x1.vdiff) at=345u
meas tran vdiff_360 find v(x1.vdiff) at=360u
meas tran on_max_pre max v(on) from=3u to=149u
meas tran off_max_pre max v(off) from=3u to=149u
write tb_davis_px.raw
set appendwrite
* ---- run 2: emulator off, light on the photodiode 10 -> 15 nA
alter Vemu dc=0
alter Iph dc=0
alter @Iph[pulse] = [ 0 0 150u 1u 1u 200u 1 ]
alter Ilight dc=10n
alter @Ilight[pulse] = [ 10n 15n 150u 1u 1u 200u 1 ]
tran 0.2u 500u
meas tran pd_vlog_lo find v(x1.vlog) at=140u
meas tran pd_vlog_hi find v(x1.vlog) at=340u
meas tran pd_t_on  when v(on)=1.65 rise=1
meas tran pd_t_off when v(off)=1.65 rise=1
write tb_davis_px.raw
* ---- run 3: APS frame on the emulator current, monitor = COL
alter Vemu dc=3.3
alter Ilight dc=0
alter @Ilight[pulse] = [ 0 0 150u 1u 1u 200u 1 ]
alter Iph dc=10u
alter @Iph[pulse] = [ 10u 10u 150u 1u 1u 200u 1 ]
alter Vs0 dc=3.3
alter Vsel dc=3.3
alter @Vrstb[pwl] = [ 0 0 20u 0 20.01u 3.3 ]
alter @Vtxb[pwl] = [ 0 0 24u 0 24.01u 3.3 ]
tran 0.1u 50u
plot v(x1.vint) v(x1.vs) v(amon_pad) title 'APS: vint, vs, COL on the AMON pin'
meas tran aps_rst find v(amon_pad) at=19u
meas tran aps_sig find v(amon_pad) at=40u
meas tran vs_rst find v(x1.vs) at=19u
meas tran vs_sig find v(x1.vs) at=40u
let swing = aps_rst-aps_sig
print swing
write tb_davis_px.raw
.endc
""", x=900)
    t.save("tb_davis_px.sch")


if __name__ == "__main__":
    block1()
    block2()
    block3()
    block4()
    block5()
    helpers()
    top()
    print("written:", ", ".join(sorted(SYMS)))
