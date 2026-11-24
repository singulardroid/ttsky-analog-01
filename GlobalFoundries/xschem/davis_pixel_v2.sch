v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {davis_pixel_v2  -  tile pixel A (rev 2): shared-PD DAVIS with compensated photoreceptor and APS drain cascode} -400 -700 0 0 0.6 0.6 {layer=4}
T {Rev 2 vs davis_pixel: logpr_c (Cc 10 fF + Cg 20 fF) and Mac (gate VDB) between the APS node and Mfb's drain: frame reset/transfer edges no longer kick the photoreceptor (was 11 false events per 150 us exposure).} -400 -640 0 0 0.3 0.3 {}
T {Verified pins: VON 2.43 V / VOFF 2.25 V -> theta 0.20 / 0.19 (tt, 27 C); trim per corner, see the spec.} -400 -600 0 0 0.3 0.3 {}
T {PATENT NOTE: shared-photodiode DAVIS (US9631974 / EP2795894B1) - research use; see PATENTS.md.} -400 -560 0 0 0.3 0.3 {layer=7}
C {symbols/diode_nw2ps_03v3.sym} -950 100 0 0 {name=D1
model=diode_nw2ps_03v3
r_w=8u
r_l=8u
m=1}
N -950 70 -950 30 {lab=VSS}
C {lab_pin.sym} -950 30 3 1 {name=l1 sig_type=std_logic lab=VSS}
N -950 130 -950 170 {lab=PD}
C {lab_pin.sym} -950 170 1 1 {name=l2 sig_type=std_logic lab=PD}
C {logpr_c.sym} -500 -250 0 0 {name=x3}
N -650 -280 -700 -280 {lab=VDD}
C {lab_pin.sym} -700 -280 0 0 {name=l3 sig_type=std_logic lab=VDD}
N -650 -260 -700 -260 {lab=VPR}
C {lab_pin.sym} -700 -260 0 0 {name=l4 sig_type=std_logic lab=VPR}
N -650 -240 -700 -240 {lab=PD}
C {lab_pin.sym} -700 -240 0 0 {name=l5 sig_type=std_logic lab=PD}
N -650 -220 -700 -220 {lab=VSS}
C {lab_pin.sym} -700 -220 0 0 {name=l6 sig_type=std_logic lab=VSS}
N -350 -260 -300 -260 {lab=VLOG}
C {lab_pin.sym} -300 -260 0 1 {name=l7 sig_type=std_logic lab=VLOG}
N -350 -240 -300 -240 {lab=vfb}
C {lab_pin.sym} -300 -240 0 1 {name=l8 sig_type=std_logic lab=vfb}
C {symbols/nfet_03v3.sym} -500 50 0 0 {name=Mac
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
N -480 20 -480 -20 {lab=vint}
C {lab_pin.sym} -480 -20 3 1 {name=l9 sig_type=std_logic lab=vint}
N -520 50 -560 50 {lab=VDB}
C {lab_pin.sym} -560 50 0 0 {name=l10 sig_type=std_logic lab=VDB}
N -480 80 -480 120 {lab=vfb}
C {lab_pin.sym} -480 120 1 1 {name=l11 sig_type=std_logic lab=vfb}
N -480 50 -440 50 {lab=VSS}
C {lab_pin.sym} -440 50 0 1 {name=l12 sig_type=std_logic lab=VSS}
C {sf_buf.sym} 250 -250 0 0 {name=x2}
N 100 -280 50 -280 {lab=VDD}
C {lab_pin.sym} 50 -280 0 0 {name=l13 sig_type=std_logic lab=VDD}
N 100 -260 50 -260 {lab=VLOG}
C {lab_pin.sym} 50 -260 0 0 {name=l14 sig_type=std_logic lab=VLOG}
N 100 -240 50 -240 {lab=IB_SF}
C {lab_pin.sym} 50 -240 0 0 {name=l15 sig_type=std_logic lab=IB_SF}
N 100 -220 50 -220 {lab=VSS}
C {lab_pin.sym} 50 -220 0 0 {name=l16 sig_type=std_logic lab=VSS}
N 400 -250 450 -250 {lab=VSF}
C {lab_pin.sym} 450 -250 0 1 {name=l17 sig_type=std_logic lab=VSF}
C {diffamp.sym} 1000 -250 0 0 {name=x4}
N 850 -290 800 -290 {lab=VDD}
C {lab_pin.sym} 800 -290 0 0 {name=l18 sig_type=std_logic lab=VDD}
N 850 -270 800 -270 {lab=VSF}
C {lab_pin.sym} 800 -270 0 0 {name=l19 sig_type=std_logic lab=VSF}
N 850 -250 800 -250 {lab=VDB}
C {lab_pin.sym} 800 -250 0 0 {name=l20 sig_type=std_logic lab=VDB}
N 850 -230 800 -230 {lab=RST}
C {lab_pin.sym} 800 -230 0 0 {name=l21 sig_type=std_logic lab=RST}
N 850 -210 800 -210 {lab=VSS}
C {lab_pin.sym} 800 -210 0 0 {name=l22 sig_type=std_logic lab=VSS}
N 1150 -250 1200 -250 {lab=VDIFF}
C {lab_pin.sym} 1200 -250 0 1 {name=l23 sig_type=std_logic lab=VDIFF}
C {cmp_onoff.sym} 1750 -250 0 0 {name=x5}
N 1600 -290 1550 -290 {lab=VDD}
C {lab_pin.sym} 1550 -290 0 0 {name=l24 sig_type=std_logic lab=VDD}
N 1600 -270 1550 -270 {lab=VDIFF}
C {lab_pin.sym} 1550 -270 0 0 {name=l25 sig_type=std_logic lab=VDIFF}
N 1600 -250 1550 -250 {lab=VON}
C {lab_pin.sym} 1550 -250 0 0 {name=l26 sig_type=std_logic lab=VON}
N 1600 -230 1550 -230 {lab=VOFF}
C {lab_pin.sym} 1550 -230 0 0 {name=l27 sig_type=std_logic lab=VOFF}
N 1600 -210 1550 -210 {lab=VSS}
C {lab_pin.sym} 1550 -210 0 0 {name=l28 sig_type=std_logic lab=VSS}
N 1900 -260 1950 -260 {lab=on_a}
C {lab_pin.sym} 1950 -260 0 1 {name=l29 sig_type=std_logic lab=on_a}
N 1900 -240 1950 -240 {lab=off_a}
C {lab_pin.sym} 1950 -240 0 1 {name=l30 sig_type=std_logic lab=off_a}
C {inv.sym} 2500 -350 0 0 {name=xi1}
N 2350 -370 2300 -370 {lab=VDD}
C {lab_pin.sym} 2300 -370 0 0 {name=l31 sig_type=std_logic lab=VDD}
N 2350 -350 2300 -350 {lab=on_a}
C {lab_pin.sym} 2300 -350 0 0 {name=l32 sig_type=std_logic lab=on_a}
N 2350 -330 2300 -330 {lab=VSS}
C {lab_pin.sym} 2300 -330 0 0 {name=l33 sig_type=std_logic lab=VSS}
N 2650 -350 2700 -350 {lab=on_b}
C {lab_pin.sym} 2700 -350 0 1 {name=l34 sig_type=std_logic lab=on_b}
C {inv.sym} 3200 -350 0 0 {name=xi2}
N 3050 -370 3000 -370 {lab=VDD}
C {lab_pin.sym} 3000 -370 0 0 {name=l35 sig_type=std_logic lab=VDD}
N 3050 -350 3000 -350 {lab=on_b}
C {lab_pin.sym} 3000 -350 0 0 {name=l36 sig_type=std_logic lab=on_b}
N 3050 -330 3000 -330 {lab=VSS}
C {lab_pin.sym} 3000 -330 0 0 {name=l37 sig_type=std_logic lab=VSS}
N 3350 -350 3400 -350 {lab=ON}
C {lab_pin.sym} 3400 -350 0 1 {name=l38 sig_type=std_logic lab=ON}
C {inv.sym} 2500 -150 0 0 {name=xi3}
N 2350 -170 2300 -170 {lab=VDD}
C {lab_pin.sym} 2300 -170 0 0 {name=l39 sig_type=std_logic lab=VDD}
N 2350 -150 2300 -150 {lab=off_a}
C {lab_pin.sym} 2300 -150 0 0 {name=l40 sig_type=std_logic lab=off_a}
N 2350 -130 2300 -130 {lab=VSS}
C {lab_pin.sym} 2300 -130 0 0 {name=l41 sig_type=std_logic lab=VSS}
N 2650 -150 2700 -150 {lab=OFF}
C {lab_pin.sym} 2700 -150 0 1 {name=l42 sig_type=std_logic lab=OFF}
C {symbols/pfet_03v3.sym} -150 350 0 0 {name=Mrst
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
N -130 320 -130 280 {lab=VDD}
C {lab_pin.sym} -130 280 3 1 {name=l43 sig_type=std_logic lab=VDD}
N -170 350 -210 350 {lab=RST_B}
C {lab_pin.sym} -210 350 0 0 {name=l44 sig_type=std_logic lab=RST_B}
N -130 380 -130 420 {lab=vint}
C {lab_pin.sym} -130 420 1 1 {name=l45 sig_type=std_logic lab=vint}
N -130 350 -90 350 {lab=VDD}
C {lab_pin.sym} -90 350 0 1 {name=l46 sig_type=std_logic lab=VDD}
C {symbols/pfet_03v3.sym} 200 350 0 0 {name=Mtx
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
N 220 320 220 280 {lab=vint}
C {lab_pin.sym} 220 280 3 1 {name=l47 sig_type=std_logic lab=vint}
N 180 350 140 350 {lab=TX_B}
C {lab_pin.sym} 140 350 0 0 {name=l48 sig_type=std_logic lab=TX_B}
N 220 380 220 420 {lab=vs}
C {lab_pin.sym} 220 420 1 1 {name=l49 sig_type=std_logic lab=vs}
N 220 350 260 350 {lab=VDD}
C {lab_pin.sym} 260 350 0 1 {name=l50 sig_type=std_logic lab=VDD}
C {capa.sym} 500 500 0 0 {name=Cs
value=16f m=1}
N 500 470 500 430 {lab=vs}
C {lab_pin.sym} 500 430 3 1 {name=l51 sig_type=std_logic lab=vs}
N 500 530 500 570 {lab=VSS}
C {lab_pin.sym} 500 570 1 1 {name=l52 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} 800 350 0 0 {name=Msfa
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
N 820 320 820 280 {lab=VDD}
C {lab_pin.sym} 820 280 3 1 {name=l53 sig_type=std_logic lab=VDD}
N 780 350 740 350 {lab=vs}
C {lab_pin.sym} 740 350 0 0 {name=l54 sig_type=std_logic lab=vs}
N 820 380 820 420 {lab=nsf}
C {lab_pin.sym} 820 420 1 1 {name=l55 sig_type=std_logic lab=nsf}
N 820 350 860 350 {lab=VSS}
C {lab_pin.sym} 860 350 0 1 {name=l56 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} 1150 350 0 0 {name=Msel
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
N 1170 320 1170 280 {lab=nsf}
C {lab_pin.sym} 1170 280 3 1 {name=l57 sig_type=std_logic lab=nsf}
N 1130 350 1090 350 {lab=SEL}
C {lab_pin.sym} 1090 350 0 0 {name=l58 sig_type=std_logic lab=SEL}
N 1170 380 1170 420 {lab=COL}
C {lab_pin.sym} 1170 420 1 1 {name=l59 sig_type=std_logic lab=COL}
N 1170 350 1210 350 {lab=VSS}
C {lab_pin.sym} 1210 350 0 1 {name=l60 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} 1500 350 0 0 {name=Mcol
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
N 1520 320 1520 280 {lab=COL}
C {lab_pin.sym} 1520 280 3 1 {name=l61 sig_type=std_logic lab=COL}
N 1480 350 1440 350 {lab=IB_SF}
C {lab_pin.sym} 1440 350 0 0 {name=l62 sig_type=std_logic lab=IB_SF}
N 1520 380 1520 420 {lab=VSS}
C {lab_pin.sym} 1520 420 1 1 {name=l63 sig_type=std_logic lab=VSS}
N 1520 350 1560 350 {lab=VSS}
C {lab_pin.sym} 1560 350 0 1 {name=l64 sig_type=std_logic lab=VSS}
C {ipin.sym} -2000 -350 0 0 {name=p_VDD lab=VDD}
N -2000 -350 -1970 -350 {lab=VDD}
C {lab_pin.sym} -1970 -350 0 1 {name=l65 sig_type=std_logic lab=VDD}
C {iopin.sym} -2000 -310 0 0 {name=p_PD lab=PD}
N -2000 -310 -1970 -310 {lab=PD}
C {lab_pin.sym} -1970 -310 0 1 {name=l66 sig_type=std_logic lab=PD}
C {ipin.sym} -2000 -270 0 0 {name=p_VPR lab=VPR}
N -2000 -270 -1970 -270 {lab=VPR}
C {lab_pin.sym} -1970 -270 0 1 {name=l67 sig_type=std_logic lab=VPR}
C {ipin.sym} -2000 -230 0 0 {name=p_VDB lab=VDB}
N -2000 -230 -1970 -230 {lab=VDB}
C {lab_pin.sym} -1970 -230 0 1 {name=l68 sig_type=std_logic lab=VDB}
C {ipin.sym} -2000 -190 0 0 {name=p_VON lab=VON}
N -2000 -190 -1970 -190 {lab=VON}
C {lab_pin.sym} -1970 -190 0 1 {name=l69 sig_type=std_logic lab=VON}
C {ipin.sym} -2000 -150 0 0 {name=p_VOFF lab=VOFF}
N -2000 -150 -1970 -150 {lab=VOFF}
C {lab_pin.sym} -1970 -150 0 1 {name=l70 sig_type=std_logic lab=VOFF}
C {ipin.sym} -2000 -110 0 0 {name=p_IB_SF lab=IB_SF}
N -2000 -110 -1970 -110 {lab=IB_SF}
C {lab_pin.sym} -1970 -110 0 1 {name=l71 sig_type=std_logic lab=IB_SF}
C {ipin.sym} -2000 -70 0 0 {name=p_RST lab=RST}
N -2000 -70 -1970 -70 {lab=RST}
C {lab_pin.sym} -1970 -70 0 1 {name=l72 sig_type=std_logic lab=RST}
C {ipin.sym} -2000 -30 0 0 {name=p_RST_B lab=RST_B}
N -2000 -30 -1970 -30 {lab=RST_B}
C {lab_pin.sym} -1970 -30 0 1 {name=l73 sig_type=std_logic lab=RST_B}
C {ipin.sym} -2000 10 0 0 {name=p_TX_B lab=TX_B}
N -2000 10 -1970 10 {lab=TX_B}
C {lab_pin.sym} -1970 10 0 1 {name=l74 sig_type=std_logic lab=TX_B}
C {ipin.sym} -2000 50 0 0 {name=p_SEL lab=SEL}
N -2000 50 -1970 50 {lab=SEL}
C {lab_pin.sym} -1970 50 0 1 {name=l75 sig_type=std_logic lab=SEL}
C {ipin.sym} -2000 90 0 0 {name=p_VSS lab=VSS}
N -2000 90 -1970 90 {lab=VSS}
C {lab_pin.sym} -1970 90 0 1 {name=l76 sig_type=std_logic lab=VSS}
C {opin.sym} 3700 -350 0 0 {name=p_ON lab=ON}
N 3670 -350 3700 -350 {lab=ON}
C {lab_pin.sym} 3670 -350 0 0 {name=l77 sig_type=std_logic lab=ON}
C {opin.sym} 3700 -310 0 0 {name=p_OFF lab=OFF}
N 3670 -310 3700 -310 {lab=OFF}
C {lab_pin.sym} 3670 -310 0 0 {name=l78 sig_type=std_logic lab=OFF}
C {opin.sym} 3700 -270 0 0 {name=p_VLOG lab=VLOG}
N 3670 -270 3700 -270 {lab=VLOG}
C {lab_pin.sym} 3670 -270 0 0 {name=l79 sig_type=std_logic lab=VLOG}
C {opin.sym} 3700 -230 0 0 {name=p_VSF lab=VSF}
N 3670 -230 3700 -230 {lab=VSF}
C {lab_pin.sym} 3670 -230 0 0 {name=l80 sig_type=std_logic lab=VSF}
C {opin.sym} 3700 -190 0 0 {name=p_VDIFF lab=VDIFF}
N 3670 -190 3700 -190 {lab=VDIFF}
C {lab_pin.sym} 3670 -190 0 0 {name=l81 sig_type=std_logic lab=VDIFF}
C {opin.sym} 3700 -150 0 0 {name=p_COL lab=COL}
N 3670 -150 3700 -150 {lab=COL}
C {lab_pin.sym} 3670 -150 0 0 {name=l82 sig_type=std_logic lab=COL}
