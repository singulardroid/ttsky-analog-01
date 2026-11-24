v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {Schematic 6  davis_px  -  DAVIS pixel for the Tiny Tapeout GF180 test chip, built from blocks 1-5} -400 -700 0 0 0.6 0.6 {layer=4}
T {Signal path: light (photodiode D1) and/or emulator current -> PD -> logpr (3) -> sf_buf (2) -> diffamp (4) -> cmp_onoff (5) -> inverters -> ON / OFF (digital, to uo[ ] pins)} -400 -640 0 0 0.3 0.3 {}
T {Frame (APS) path: Mfb drain = vint -> Mrst (reset) / Mtx (global shutter) / Cs / Msfa / Msel -> col.  RST_B held low = APS off, pixel is a pure DVS.} -400 -600 0 0 0.3 0.3 {}
T {Monitor: amux4 picks VLOG / VSF / VDIFF / COL (S1 S0 = 00/01/10/11) -> obuf -> AMON (ua pin). Bias pins are temporary: on chip they come from the bias generator.} -400 -560 0 0 0.3 0.3 {}
T {PATENT NOTE: shared-photodiode DAVIS (US9631974 / EP2795894B1) - research use; see PATENTS.md.} -400 -520 0 0 0.3 0.3 {layer=7}
C {photo_emul.sym} -1800 -250 0 0 {name=x1}
N -1950 -270 -2000 -270 {lab=VDD}
C {lab_pin.sym} -2000 -270 0 0 {name=l1 sig_type=std_logic lab=VDD}
N -1950 -250 -2000 -250 {lab=IPH}
C {lab_pin.sym} -2000 -250 0 0 {name=l2 sig_type=std_logic lab=IPH}
N -1950 -230 -2000 -230 {lab=VSS}
C {lab_pin.sym} -2000 -230 0 0 {name=l3 sig_type=std_logic lab=VSS}
N -1650 -250 -1600 -250 {lab=emu_src}
C {lab_pin.sym} -1600 -250 0 1 {name=l4 sig_type=std_logic lab=emu_src}
C {symbols/nfet_03v3.sym} -1850 100 0 1 {name=Mk1
L=1u
W=1u
nf=1
m=10
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=nfet_03v3
spiceprefix=X}
N -1870 70 -1870 30 {lab=emu_src}
C {lab_pin.sym} -1870 30 3 1 {name=l5 sig_type=std_logic lab=emu_src}
N -1830 100 -1790 100 {lab=emu_src}
C {lab_pin.sym} -1790 100 0 1 {name=l6 sig_type=std_logic lab=emu_src}
N -1870 130 -1870 170 {lab=VSS}
C {lab_pin.sym} -1870 170 1 1 {name=l7 sig_type=std_logic lab=VSS}
N -1870 100 -1910 100 {lab=VSS}
C {lab_pin.sym} -1910 100 0 0 {name=l8 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} -1550 100 0 0 {name=Mk2
L=1u
W=1u
nf=1
m=1
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=nfet_03v3
spiceprefix=X}
N -1530 70 -1530 30 {lab=emu_d}
C {lab_pin.sym} -1530 30 3 1 {name=l9 sig_type=std_logic lab=emu_d}
N -1570 100 -1610 100 {lab=emu_src}
C {lab_pin.sym} -1610 100 0 0 {name=l10 sig_type=std_logic lab=emu_src}
N -1530 130 -1530 170 {lab=VSS}
C {lab_pin.sym} -1530 170 1 1 {name=l11 sig_type=std_logic lab=VSS}
N -1530 100 -1490 100 {lab=VSS}
C {lab_pin.sym} -1490 100 0 1 {name=l12 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} -1250 100 0 0 {name=Men
L=0.5u
W=1u
nf=1
m=1
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=nfet_03v3
spiceprefix=X}
N -1230 70 -1230 30 {lab=PD}
C {lab_pin.sym} -1230 30 3 1 {name=l13 sig_type=std_logic lab=PD}
N -1270 100 -1310 100 {lab=EMU_EN}
C {lab_pin.sym} -1310 100 0 0 {name=l14 sig_type=std_logic lab=EMU_EN}
N -1230 130 -1230 170 {lab=emu_d}
C {lab_pin.sym} -1230 170 1 1 {name=l15 sig_type=std_logic lab=emu_d}
N -1230 100 -1190 100 {lab=VSS}
C {lab_pin.sym} -1190 100 0 1 {name=l16 sig_type=std_logic lab=VSS}
T {emulator: IPH/100 (block 1) /10 (Mk1:Mk2) = IPH/1000 sunk from PD when EMU_EN=1} -2000 260 0 0 0.3 0.3 {}
C {symbols/diode_nw2ps_03v3.sym} -950 100 0 0 {name=D1
model=diode_nw2ps_03v3
r_w=8u
r_l=8u
m=1}
N -950 70 -950 30 {lab=VSS}
C {lab_pin.sym} -950 30 3 1 {name=l17 sig_type=std_logic lab=VSS}
N -950 130 -950 170 {lab=PD}
C {lab_pin.sym} -950 170 1 1 {name=l18 sig_type=std_logic lab=PD}
T {D1: n-well/p-sub photodiode 8x8 um} -1050 200 0 0 0.3 0.3 {}
C {logpr.sym} -500 -250 0 0 {name=x3}
N -650 -280 -700 -280 {lab=VDD}
C {lab_pin.sym} -700 -280 0 0 {name=l19 sig_type=std_logic lab=VDD}
N -650 -260 -700 -260 {lab=VPR}
C {lab_pin.sym} -700 -260 0 0 {name=l20 sig_type=std_logic lab=VPR}
N -650 -240 -700 -240 {lab=PD}
C {lab_pin.sym} -700 -240 0 0 {name=l21 sig_type=std_logic lab=PD}
N -650 -220 -700 -220 {lab=VSS}
C {lab_pin.sym} -700 -220 0 0 {name=l22 sig_type=std_logic lab=VSS}
N -350 -260 -300 -260 {lab=VLOG}
C {lab_pin.sym} -300 -260 0 1 {name=l23 sig_type=std_logic lab=VLOG}
N -350 -240 -300 -240 {lab=vint}
C {lab_pin.sym} -300 -240 0 1 {name=l24 sig_type=std_logic lab=vint}
C {sf_buf.sym} 250 -250 0 0 {name=x2}
N 100 -280 50 -280 {lab=VDD}
C {lab_pin.sym} 50 -280 0 0 {name=l25 sig_type=std_logic lab=VDD}
N 100 -260 50 -260 {lab=VLOG}
C {lab_pin.sym} 50 -260 0 0 {name=l26 sig_type=std_logic lab=VLOG}
N 100 -240 50 -240 {lab=IB_SF}
C {lab_pin.sym} 50 -240 0 0 {name=l27 sig_type=std_logic lab=IB_SF}
N 100 -220 50 -220 {lab=VSS}
C {lab_pin.sym} 50 -220 0 0 {name=l28 sig_type=std_logic lab=VSS}
N 400 -250 450 -250 {lab=VSF}
C {lab_pin.sym} 450 -250 0 1 {name=l29 sig_type=std_logic lab=VSF}
C {diffamp.sym} 1000 -250 0 0 {name=x4}
N 850 -290 800 -290 {lab=VDD}
C {lab_pin.sym} 800 -290 0 0 {name=l30 sig_type=std_logic lab=VDD}
N 850 -270 800 -270 {lab=VSF}
C {lab_pin.sym} 800 -270 0 0 {name=l31 sig_type=std_logic lab=VSF}
N 850 -250 800 -250 {lab=VDB}
C {lab_pin.sym} 800 -250 0 0 {name=l32 sig_type=std_logic lab=VDB}
N 850 -230 800 -230 {lab=RST}
C {lab_pin.sym} 800 -230 0 0 {name=l33 sig_type=std_logic lab=RST}
N 850 -210 800 -210 {lab=VSS}
C {lab_pin.sym} 800 -210 0 0 {name=l34 sig_type=std_logic lab=VSS}
N 1150 -250 1200 -250 {lab=VDIFF}
C {lab_pin.sym} 1200 -250 0 1 {name=l35 sig_type=std_logic lab=VDIFF}
C {cmp_onoff.sym} 1750 -250 0 0 {name=x5}
N 1600 -290 1550 -290 {lab=VDD}
C {lab_pin.sym} 1550 -290 0 0 {name=l36 sig_type=std_logic lab=VDD}
N 1600 -270 1550 -270 {lab=VDIFF}
C {lab_pin.sym} 1550 -270 0 0 {name=l37 sig_type=std_logic lab=VDIFF}
N 1600 -250 1550 -250 {lab=VON}
C {lab_pin.sym} 1550 -250 0 0 {name=l38 sig_type=std_logic lab=VON}
N 1600 -230 1550 -230 {lab=VOFF}
C {lab_pin.sym} 1550 -230 0 0 {name=l39 sig_type=std_logic lab=VOFF}
N 1600 -210 1550 -210 {lab=VSS}
C {lab_pin.sym} 1550 -210 0 0 {name=l40 sig_type=std_logic lab=VSS}
N 1900 -260 1950 -260 {lab=on_a}
C {lab_pin.sym} 1950 -260 0 1 {name=l41 sig_type=std_logic lab=on_a}
N 1900 -240 1950 -240 {lab=off_a}
C {lab_pin.sym} 1950 -240 0 1 {name=l42 sig_type=std_logic lab=off_a}
C {inv.sym} 2500 -350 0 0 {name=xi1}
N 2350 -370 2300 -370 {lab=VDD}
C {lab_pin.sym} 2300 -370 0 0 {name=l43 sig_type=std_logic lab=VDD}
N 2350 -350 2300 -350 {lab=on_a}
C {lab_pin.sym} 2300 -350 0 0 {name=l44 sig_type=std_logic lab=on_a}
N 2350 -330 2300 -330 {lab=VSS}
C {lab_pin.sym} 2300 -330 0 0 {name=l45 sig_type=std_logic lab=VSS}
N 2650 -350 2700 -350 {lab=on_b}
C {lab_pin.sym} 2700 -350 0 1 {name=l46 sig_type=std_logic lab=on_b}
C {inv.sym} 3200 -350 0 0 {name=xi2}
N 3050 -370 3000 -370 {lab=VDD}
C {lab_pin.sym} 3000 -370 0 0 {name=l47 sig_type=std_logic lab=VDD}
N 3050 -350 3000 -350 {lab=on_b}
C {lab_pin.sym} 3000 -350 0 0 {name=l48 sig_type=std_logic lab=on_b}
N 3050 -330 3000 -330 {lab=VSS}
C {lab_pin.sym} 3000 -330 0 0 {name=l49 sig_type=std_logic lab=VSS}
N 3350 -350 3400 -350 {lab=ON}
C {lab_pin.sym} 3400 -350 0 1 {name=l50 sig_type=std_logic lab=ON}
C {inv.sym} 2500 -150 0 0 {name=xi3}
N 2350 -170 2300 -170 {lab=VDD}
C {lab_pin.sym} 2300 -170 0 0 {name=l51 sig_type=std_logic lab=VDD}
N 2350 -150 2300 -150 {lab=off_a}
C {lab_pin.sym} 2300 -150 0 0 {name=l52 sig_type=std_logic lab=off_a}
N 2350 -130 2300 -130 {lab=VSS}
C {lab_pin.sym} 2300 -130 0 0 {name=l53 sig_type=std_logic lab=VSS}
N 2650 -150 2700 -150 {lab=OFF}
C {lab_pin.sym} 2700 -150 0 1 {name=l54 sig_type=std_logic lab=OFF}
C {symbols/pfet_03v3.sym} -500 250 0 0 {name=Mrst
L=0.28u
W=0.84u
nf=1
m=1
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=pfet_03v3
spiceprefix=X}
N -480 220 -480 180 {lab=VDD}
C {lab_pin.sym} -480 180 3 1 {name=l55 sig_type=std_logic lab=VDD}
N -520 250 -560 250 {lab=RST_B}
C {lab_pin.sym} -560 250 0 0 {name=l56 sig_type=std_logic lab=RST_B}
N -480 280 -480 320 {lab=vint}
C {lab_pin.sym} -480 320 1 1 {name=l57 sig_type=std_logic lab=vint}
N -480 250 -440 250 {lab=VDD}
C {lab_pin.sym} -440 250 0 1 {name=l58 sig_type=std_logic lab=VDD}
C {symbols/pfet_03v3.sym} -150 250 0 0 {name=Mtx
L=0.28u
W=0.42u
nf=1
m=1
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=pfet_03v3
spiceprefix=X}
N -130 220 -130 180 {lab=vint}
C {lab_pin.sym} -130 180 3 1 {name=l59 sig_type=std_logic lab=vint}
N -170 250 -210 250 {lab=TX_B}
C {lab_pin.sym} -210 250 0 0 {name=l60 sig_type=std_logic lab=TX_B}
N -130 280 -130 320 {lab=vs}
C {lab_pin.sym} -130 320 1 1 {name=l61 sig_type=std_logic lab=vs}
N -130 250 -90 250 {lab=VDD}
C {lab_pin.sym} -90 250 0 1 {name=l62 sig_type=std_logic lab=VDD}
C {capa.sym} 150 400 0 0 {name=Cs
value=16f m=1}
N 150 370 150 330 {lab=vs}
C {lab_pin.sym} 150 330 3 1 {name=l63 sig_type=std_logic lab=vs}
N 150 430 150 470 {lab=VSS}
C {lab_pin.sym} 150 470 1 1 {name=l64 sig_type=std_logic lab=VSS}
T {Cs: layout = cap_nmos_03v3 2x2 um (~16 fF inverted). Ideal here: the PDK's behavioural MOS-cap model stalls ngspice's time step.} 0 520 0 0 0.3 0.3 {}
C {symbols/nfet_03v3.sym} 450 250 0 0 {name=Msfa
L=0.5u
W=1u
nf=1
m=1
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=nfet_03v3
spiceprefix=X}
N 470 220 470 180 {lab=VDD}
C {lab_pin.sym} 470 180 3 1 {name=l65 sig_type=std_logic lab=VDD}
N 430 250 390 250 {lab=vs}
C {lab_pin.sym} 390 250 0 0 {name=l66 sig_type=std_logic lab=vs}
N 470 280 470 320 {lab=nsf}
C {lab_pin.sym} 470 320 1 1 {name=l67 sig_type=std_logic lab=nsf}
N 470 250 510 250 {lab=VSS}
C {lab_pin.sym} 510 250 0 1 {name=l68 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} 800 250 0 0 {name=Msel
L=0.28u
W=1u
nf=1
m=1
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=nfet_03v3
spiceprefix=X}
N 820 220 820 180 {lab=nsf}
C {lab_pin.sym} 820 180 3 1 {name=l69 sig_type=std_logic lab=nsf}
N 780 250 740 250 {lab=SEL}
C {lab_pin.sym} 740 250 0 0 {name=l70 sig_type=std_logic lab=SEL}
N 820 280 820 320 {lab=COL}
C {lab_pin.sym} 820 320 1 1 {name=l71 sig_type=std_logic lab=COL}
N 820 250 860 250 {lab=VSS}
C {lab_pin.sym} 860 250 0 1 {name=l72 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} 1150 250 0 0 {name=Mcol
L=1u
W=2u
nf=1
m=1
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=nfet_03v3
spiceprefix=X}
N 1170 220 1170 180 {lab=COL}
C {lab_pin.sym} 1170 180 3 1 {name=l73 sig_type=std_logic lab=COL}
N 1130 250 1090 250 {lab=IB_SF}
C {lab_pin.sym} 1090 250 0 0 {name=l74 sig_type=std_logic lab=IB_SF}
N 1170 280 1170 320 {lab=VSS}
C {lab_pin.sym} 1170 320 1 1 {name=l75 sig_type=std_logic lab=VSS}
N 1170 250 1210 250 {lab=VSS}
C {lab_pin.sym} 1210 250 0 1 {name=l76 sig_type=std_logic lab=VSS}
T {APS 4T global shutter. Mcol = column current sink (copy of the SF bias, would sit at the array edge).} -550 470 0 0 0.3 0.3 {}
C {amux4.sym} 400 800 0 0 {name=x6}
N 250 730 200 730 {lab=VDD}
C {lab_pin.sym} 200 730 0 0 {name=l77 sig_type=std_logic lab=VDD}
N 250 750 200 750 {lab=VLOG}
C {lab_pin.sym} 200 750 0 0 {name=l78 sig_type=std_logic lab=VLOG}
N 250 770 200 770 {lab=VSF}
C {lab_pin.sym} 200 770 0 0 {name=l79 sig_type=std_logic lab=VSF}
N 250 790 200 790 {lab=VDIFF}
C {lab_pin.sym} 200 790 0 0 {name=l80 sig_type=std_logic lab=VDIFF}
N 250 810 200 810 {lab=COL}
C {lab_pin.sym} 200 810 0 0 {name=l81 sig_type=std_logic lab=COL}
N 250 830 200 830 {lab=S0}
C {lab_pin.sym} 200 830 0 0 {name=l82 sig_type=std_logic lab=S0}
N 250 850 200 850 {lab=S1}
C {lab_pin.sym} 200 850 0 0 {name=l83 sig_type=std_logic lab=S1}
N 250 870 200 870 {lab=VSS}
C {lab_pin.sym} 200 870 0 0 {name=l84 sig_type=std_logic lab=VSS}
N 550 800 600 800 {lab=amon_i}
C {lab_pin.sym} 600 800 0 1 {name=l85 sig_type=std_logic lab=amon_i}
C {obuf.sym} 1250 800 0 0 {name=x7}
N 1100 770 1050 770 {lab=VDD}
C {lab_pin.sym} 1050 770 0 0 {name=l86 sig_type=std_logic lab=VDD}
N 1100 790 1050 790 {lab=amon_i}
C {lab_pin.sym} 1050 790 0 0 {name=l87 sig_type=std_logic lab=amon_i}
N 1100 810 1050 810 {lab=IB_BUF}
C {lab_pin.sym} 1050 810 0 0 {name=l88 sig_type=std_logic lab=IB_BUF}
N 1100 830 1050 830 {lab=VSS}
C {lab_pin.sym} 1050 830 0 0 {name=l89 sig_type=std_logic lab=VSS}
N 1400 800 1450 800 {lab=AMON}
C {lab_pin.sym} 1450 800 0 1 {name=l90 sig_type=std_logic lab=AMON}
C {ipin.sym} -2700 -350 0 0 {name=p_VDD lab=VDD}
N -2700 -350 -2670 -350 {lab=VDD}
C {lab_pin.sym} -2670 -350 0 1 {name=l91 sig_type=std_logic lab=VDD}
C {ipin.sym} -2700 -310 0 0 {name=p_IPH lab=IPH}
N -2700 -310 -2670 -310 {lab=IPH}
C {lab_pin.sym} -2670 -310 0 1 {name=l92 sig_type=std_logic lab=IPH}
C {ipin.sym} -2700 -270 0 0 {name=p_EMU_EN lab=EMU_EN}
N -2700 -270 -2670 -270 {lab=EMU_EN}
C {lab_pin.sym} -2670 -270 0 1 {name=l93 sig_type=std_logic lab=EMU_EN}
C {ipin.sym} -2700 -230 0 0 {name=p_VPR lab=VPR}
N -2700 -230 -2670 -230 {lab=VPR}
C {lab_pin.sym} -2670 -230 0 1 {name=l94 sig_type=std_logic lab=VPR}
C {ipin.sym} -2700 -190 0 0 {name=p_VDB lab=VDB}
N -2700 -190 -2670 -190 {lab=VDB}
C {lab_pin.sym} -2670 -190 0 1 {name=l95 sig_type=std_logic lab=VDB}
C {ipin.sym} -2700 -150 0 0 {name=p_VON lab=VON}
N -2700 -150 -2670 -150 {lab=VON}
C {lab_pin.sym} -2670 -150 0 1 {name=l96 sig_type=std_logic lab=VON}
C {ipin.sym} -2700 -110 0 0 {name=p_VOFF lab=VOFF}
N -2700 -110 -2670 -110 {lab=VOFF}
C {lab_pin.sym} -2670 -110 0 1 {name=l97 sig_type=std_logic lab=VOFF}
C {ipin.sym} -2700 -70 0 0 {name=p_IB_SF lab=IB_SF}
N -2700 -70 -2670 -70 {lab=IB_SF}
C {lab_pin.sym} -2670 -70 0 1 {name=l98 sig_type=std_logic lab=IB_SF}
C {ipin.sym} -2700 -30 0 0 {name=p_IB_BUF lab=IB_BUF}
N -2700 -30 -2670 -30 {lab=IB_BUF}
C {lab_pin.sym} -2670 -30 0 1 {name=l99 sig_type=std_logic lab=IB_BUF}
C {ipin.sym} -2700 10 0 0 {name=p_RST lab=RST}
N -2700 10 -2670 10 {lab=RST}
C {lab_pin.sym} -2670 10 0 1 {name=l100 sig_type=std_logic lab=RST}
C {ipin.sym} -2700 50 0 0 {name=p_RST_B lab=RST_B}
N -2700 50 -2670 50 {lab=RST_B}
C {lab_pin.sym} -2670 50 0 1 {name=l101 sig_type=std_logic lab=RST_B}
C {ipin.sym} -2700 90 0 0 {name=p_TX_B lab=TX_B}
N -2700 90 -2670 90 {lab=TX_B}
C {lab_pin.sym} -2670 90 0 1 {name=l102 sig_type=std_logic lab=TX_B}
C {ipin.sym} -2700 130 0 0 {name=p_SEL lab=SEL}
N -2700 130 -2670 130 {lab=SEL}
C {lab_pin.sym} -2670 130 0 1 {name=l103 sig_type=std_logic lab=SEL}
C {ipin.sym} -2700 170 0 0 {name=p_S0 lab=S0}
N -2700 170 -2670 170 {lab=S0}
C {lab_pin.sym} -2670 170 0 1 {name=l104 sig_type=std_logic lab=S0}
C {ipin.sym} -2700 210 0 0 {name=p_S1 lab=S1}
N -2700 210 -2670 210 {lab=S1}
C {lab_pin.sym} -2670 210 0 1 {name=l105 sig_type=std_logic lab=S1}
C {ipin.sym} -2700 250 0 0 {name=p_VSS lab=VSS}
N -2700 250 -2670 250 {lab=VSS}
C {lab_pin.sym} -2670 250 0 1 {name=l106 sig_type=std_logic lab=VSS}
C {opin.sym} 3900 -350 0 0 {name=p_ON lab=ON}
N 3870 -350 3900 -350 {lab=ON}
C {lab_pin.sym} 3870 -350 0 0 {name=l107 sig_type=std_logic lab=ON}
C {opin.sym} 3900 -310 0 0 {name=p_OFF lab=OFF}
N 3870 -310 3900 -310 {lab=OFF}
C {lab_pin.sym} 3870 -310 0 0 {name=l108 sig_type=std_logic lab=OFF}
C {opin.sym} 3900 -270 0 0 {name=p_AMON lab=AMON}
N 3870 -270 3900 -270 {lab=AMON}
C {lab_pin.sym} 3870 -270 0 0 {name=l109 sig_type=std_logic lab=AMON}
C {iopin.sym} 3900 -230 0 0 {name=p_PD lab=PD}
N 3870 -230 3900 -230 {lab=PD}
C {lab_pin.sym} 3870 -230 0 0 {name=l110 sig_type=std_logic lab=PD}
