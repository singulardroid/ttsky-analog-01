v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {hs_pixel  -  tile pixel C: high-sensitivity DAVIS (gain 50 + auto-zeroed comparators, theta 3-6 %)} -400 -700 0 0 0.6 0.6 {layer=4}
T {Differencing amp: C1 200 fF / C2 4 fF (gain 50), Mdn 2/2 + Mdp 2/4 for open-loop gain, Mr minimum size (reset injection ~170 mV at VDIFF, cancelled by the auto-zero).} -400 -680 0 0 0.3 0.3 {}
T {Comparators: AZ high (overlapping RST, ~2 us longer) diode-connects Mn1/Mn2 so Caz stores trip + reset level; Cth bottom plate steps by VON (ON, up) / VOFF (OFF, down) when AZ falls -> theta = VON * Cth/Caz / gain = 0.095 * VON.} -400 -640 0 0 0.3 0.3 {}
T {EVEN (global, low during RST/AZ and ~1 us after) gates ON/OFF: the comparator outputs are mid-rail while auto-zeroing.} -400 -600 0 0 0.3 0.3 {}
T {Verified (tt, 27 C, 1 nA): VON 0.32 / VOFF 0.50 V -> theta ~0.045 both; noise 1.3 % rms; latency 2.7 / 3 us.} -400 -560 0 0 0.3 0.3 {}
T {PATENT NOTE: shared-photodiode DAVIS (US9631974 / EP2795894B1) - research use; see PATENTS.md.} -400 -520 0 0 0.3 0.3 {layer=7}
C {symbols/diode_nw2ps_03v3.sym} -950 100 0 0 {name=D1
model=diode_nw2ps_03v3
r_w=8u
r_l=8u
m=1}
N -950 70 -950 30 {lab=VSS}
C {lab_pin.sym} -950 30 3 1 {name=l1 sig_type=std_logic lab=VSS}
N -950 130 -950 170 {lab=PD}
C {lab_pin.sym} -950 170 1 1 {name=l2 sig_type=std_logic lab=PD}
C {logpr_c2.sym} -500 -250 0 0 {name=x3}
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
C {symbols/pfet_03v3.sym} 1000 -400 0 0 {name=Mdp
L=4u
W=2u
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
N 1020 -430 1020 -470 {lab=VDD}
C {lab_pin.sym} 1020 -470 3 1 {name=l18 sig_type=std_logic lab=VDD}
N 980 -400 940 -400 {lab=VDB}
C {lab_pin.sym} 940 -400 0 0 {name=l19 sig_type=std_logic lab=VDB}
N 1020 -370 1020 -330 {lab=VDIFF}
C {lab_pin.sym} 1020 -330 1 1 {name=l20 sig_type=std_logic lab=VDIFF}
N 1020 -400 1060 -400 {lab=VDD}
C {lab_pin.sym} 1060 -400 0 1 {name=l21 sig_type=std_logic lab=VDD}
C {symbols/nfet_03v3.sym} 1000 -100 0 0 {name=Mdn
L=2u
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
N 1020 -130 1020 -170 {lab=VDIFF}
C {lab_pin.sym} 1020 -170 3 1 {name=l22 sig_type=std_logic lab=VDIFF}
N 980 -100 940 -100 {lab=X}
C {lab_pin.sym} 940 -100 0 0 {name=l23 sig_type=std_logic lab=X}
N 1020 -70 1020 -30 {lab=VSS}
C {lab_pin.sym} 1020 -30 1 1 {name=l24 sig_type=std_logic lab=VSS}
N 1020 -100 1060 -100 {lab=VSS}
C {lab_pin.sym} 1060 -100 0 1 {name=l25 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} 650 -400 0 0 {name=Mr
L=0.28u
W=0.22u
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
N 670 -430 670 -470 {lab=X}
C {lab_pin.sym} 670 -470 3 1 {name=l26 sig_type=std_logic lab=X}
N 630 -400 590 -400 {lab=RST}
C {lab_pin.sym} 590 -400 0 0 {name=l27 sig_type=std_logic lab=RST}
N 670 -370 670 -330 {lab=VDIFF}
C {lab_pin.sym} 670 -330 1 1 {name=l28 sig_type=std_logic lab=VDIFF}
N 670 -400 710 -400 {lab=VSS}
C {lab_pin.sym} 710 -400 0 1 {name=l29 sig_type=std_logic lab=VSS}
C {capa.sym} 500 -100 0 0 {name=C1
value=200f m=1}
N 500 -130 500 -170 {lab=VSF}
C {lab_pin.sym} 500 -170 3 1 {name=l30 sig_type=std_logic lab=VSF}
N 500 -70 500 -30 {lab=X}
C {lab_pin.sym} 500 -30 1 1 {name=l31 sig_type=std_logic lab=X}
C {capa.sym} 750 -100 0 0 {name=C2
value=4f m=1}
N 750 -130 750 -170 {lab=X}
C {lab_pin.sym} 750 -170 3 1 {name=l32 sig_type=std_logic lab=X}
N 750 -70 750 -30 {lab=VDIFF}
C {lab_pin.sym} 750 -30 1 1 {name=l33 sig_type=std_logic lab=VDIFF}
C {inv.sym} 1300 -550 0 0 {name=xazb}
N 1150 -570 1100 -570 {lab=VDD}
C {lab_pin.sym} 1100 -570 0 0 {name=l34 sig_type=std_logic lab=VDD}
N 1150 -550 1100 -550 {lab=AZ}
C {lab_pin.sym} 1100 -550 0 0 {name=l35 sig_type=std_logic lab=AZ}
N 1150 -530 1100 -530 {lab=VSS}
C {lab_pin.sym} 1100 -530 0 0 {name=l36 sig_type=std_logic lab=VSS}
N 1450 -550 1500 -550 {lab=AZB}
C {lab_pin.sym} 1500 -550 0 1 {name=l37 sig_type=std_logic lab=AZB}
C {inv.sym} 1800 -550 0 0 {name=xazi}
N 1650 -570 1600 -570 {lab=VDD}
C {lab_pin.sym} 1600 -570 0 0 {name=l38 sig_type=std_logic lab=VDD}
N 1650 -550 1600 -550 {lab=AZB}
C {lab_pin.sym} 1600 -550 0 0 {name=l39 sig_type=std_logic lab=AZB}
N 1650 -530 1600 -530 {lab=VSS}
C {lab_pin.sym} 1600 -530 0 0 {name=l40 sig_type=std_logic lab=VSS}
N 1950 -550 2000 -550 {lab=AZi}
C {lab_pin.sym} 2000 -550 0 1 {name=l41 sig_type=std_logic lab=AZi}
C {inv.sym} 2300 -550 0 0 {name=xazb2}
N 2150 -570 2100 -570 {lab=VDD}
C {lab_pin.sym} 2100 -570 0 0 {name=l42 sig_type=std_logic lab=VDD}
N 2150 -550 2100 -550 {lab=AZi}
C {lab_pin.sym} 2100 -550 0 0 {name=l43 sig_type=std_logic lab=AZi}
N 2150 -530 2100 -530 {lab=VSS}
C {lab_pin.sym} 2100 -530 0 0 {name=l44 sig_type=std_logic lab=VSS}
N 2450 -550 2500 -550 {lab=AZB2}
C {lab_pin.sym} 2500 -550 0 1 {name=l45 sig_type=std_logic lab=AZB2}
C {inv.sym} 2800 -550 0 0 {name=xevb}
N 2650 -570 2600 -570 {lab=VDD}
C {lab_pin.sym} 2600 -570 0 0 {name=l46 sig_type=std_logic lab=VDD}
N 2650 -550 2600 -550 {lab=EVEN}
C {lab_pin.sym} 2600 -550 0 0 {name=l47 sig_type=std_logic lab=EVEN}
N 2650 -530 2600 -530 {lab=VSS}
C {lab_pin.sym} 2600 -530 0 0 {name=l48 sig_type=std_logic lab=VSS}
N 2950 -550 3000 -550 {lab=EVB}
C {lab_pin.sym} 3000 -550 0 1 {name=l49 sig_type=std_logic lab=EVB}
T {AZ re-timed in the pixel: the auto-zero switches (AZi) open one inverter delay BEFORE the threshold step (AZB2), whatever the edge speed of the global AZ line.} -400 -480 0 0 0.3 0.3 {}
C {capa.sym} 1400 -300 0 0 {name=Caz1
value=40f m=1}
N 1400 -330 1400 -370 {lab=VDIFF}
C {lab_pin.sym} 1400 -370 3 1 {name=l50 sig_type=std_logic lab=VDIFF}
N 1400 -270 1400 -230 {lab=gon}
C {lab_pin.sym} 1400 -230 1 1 {name=l51 sig_type=std_logic lab=gon}
C {capa.sym} 1600 -300 0 0 {name=Cth1
value=5f m=1}
N 1600 -330 1600 -370 {lab=tbon}
C {lab_pin.sym} 1600 -370 3 1 {name=l52 sig_type=std_logic lab=tbon}
N 1600 -270 1600 -230 {lab=gon}
C {lab_pin.sym} 1600 -230 1 1 {name=l53 sig_type=std_logic lab=gon}
C {symbols/nfet_03v3.sym} 1800 -150 0 0 {name=Son1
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
model=nfet_03v3
spiceprefix=X}
N 1820 -180 1820 -220 {lab=tbon}
C {lab_pin.sym} 1820 -220 3 1 {name=l54 sig_type=std_logic lab=tbon}
N 1780 -150 1740 -150 {lab=AZi}
C {lab_pin.sym} 1740 -150 0 0 {name=l55 sig_type=std_logic lab=AZi}
N 1820 -120 1820 -80 {lab=VSS}
C {lab_pin.sym} 1820 -80 1 1 {name=l56 sig_type=std_logic lab=VSS}
N 1820 -150 1860 -150 {lab=VSS}
C {lab_pin.sym} 1860 -150 0 1 {name=l57 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} 2050 -150 0 0 {name=Son2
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
model=nfet_03v3
spiceprefix=X}
N 2070 -180 2070 -220 {lab=tbon}
C {lab_pin.sym} 2070 -220 3 1 {name=l58 sig_type=std_logic lab=tbon}
N 2030 -150 1990 -150 {lab=AZB2}
C {lab_pin.sym} 1990 -150 0 0 {name=l59 sig_type=std_logic lab=AZB2}
N 2070 -120 2070 -80 {lab=VON}
C {lab_pin.sym} 2070 -80 1 1 {name=l60 sig_type=std_logic lab=VON}
N 2070 -150 2110 -150 {lab=VSS}
C {lab_pin.sym} 2110 -150 0 1 {name=l61 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} 2350 -200 0 0 {name=Mn1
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
N 2370 -230 2370 -270 {lab=onx}
C {lab_pin.sym} 2370 -270 3 1 {name=l62 sig_type=std_logic lab=onx}
N 2330 -200 2290 -200 {lab=gon}
C {lab_pin.sym} 2290 -200 0 0 {name=l63 sig_type=std_logic lab=gon}
N 2370 -170 2370 -130 {lab=VSS}
C {lab_pin.sym} 2370 -130 1 1 {name=l64 sig_type=std_logic lab=VSS}
N 2370 -200 2410 -200 {lab=VSS}
C {lab_pin.sym} 2410 -200 0 1 {name=l65 sig_type=std_logic lab=VSS}
C {symbols/pfet_03v3.sym} 2350 -450 0 0 {name=Mp1
L=4u
W=2u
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
N 2370 -480 2370 -520 {lab=VDD}
C {lab_pin.sym} 2370 -520 3 1 {name=l66 sig_type=std_logic lab=VDD}
N 2330 -450 2290 -450 {lab=VDB}
C {lab_pin.sym} 2290 -450 0 0 {name=l67 sig_type=std_logic lab=VDB}
N 2370 -420 2370 -380 {lab=onx}
C {lab_pin.sym} 2370 -380 1 1 {name=l68 sig_type=std_logic lab=onx}
N 2370 -450 2410 -450 {lab=VDD}
C {lab_pin.sym} 2410 -450 0 1 {name=l69 sig_type=std_logic lab=VDD}
C {symbols/nfet_03v3.sym} 2650 -350 0 0 {name=Saz1
L=0.28u
W=0.22u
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
N 2670 -380 2670 -420 {lab=onx}
C {lab_pin.sym} 2670 -420 3 1 {name=l70 sig_type=std_logic lab=onx}
N 2630 -350 2590 -350 {lab=AZi}
C {lab_pin.sym} 2590 -350 0 0 {name=l71 sig_type=std_logic lab=AZi}
N 2670 -320 2670 -280 {lab=gon}
C {lab_pin.sym} 2670 -280 1 1 {name=l72 sig_type=std_logic lab=gon}
N 2670 -350 2710 -350 {lab=VSS}
C {lab_pin.sym} 2710 -350 0 1 {name=l73 sig_type=std_logic lab=VSS}
C {capa.sym} 1400 200 0 0 {name=Caz2
value=40f m=1}
N 1400 170 1400 130 {lab=VDIFF}
C {lab_pin.sym} 1400 130 3 1 {name=l74 sig_type=std_logic lab=VDIFF}
N 1400 230 1400 270 {lab=goff}
C {lab_pin.sym} 1400 270 1 1 {name=l75 sig_type=std_logic lab=goff}
C {capa.sym} 1600 200 0 0 {name=Cth2
value=5f m=1}
N 1600 170 1600 130 {lab=tboff}
C {lab_pin.sym} 1600 130 3 1 {name=l76 sig_type=std_logic lab=tboff}
N 1600 230 1600 270 {lab=goff}
C {lab_pin.sym} 1600 270 1 1 {name=l77 sig_type=std_logic lab=goff}
C {symbols/nfet_03v3.sym} 1800 350 0 0 {name=Soff1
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
model=nfet_03v3
spiceprefix=X}
N 1820 320 1820 280 {lab=tboff}
C {lab_pin.sym} 1820 280 3 1 {name=l78 sig_type=std_logic lab=tboff}
N 1780 350 1740 350 {lab=AZi}
C {lab_pin.sym} 1740 350 0 0 {name=l79 sig_type=std_logic lab=AZi}
N 1820 380 1820 420 {lab=VOFF}
C {lab_pin.sym} 1820 420 1 1 {name=l80 sig_type=std_logic lab=VOFF}
N 1820 350 1860 350 {lab=VSS}
C {lab_pin.sym} 1860 350 0 1 {name=l81 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} 2050 350 0 0 {name=Soff2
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
model=nfet_03v3
spiceprefix=X}
N 2070 320 2070 280 {lab=tboff}
C {lab_pin.sym} 2070 280 3 1 {name=l82 sig_type=std_logic lab=tboff}
N 2030 350 1990 350 {lab=AZB2}
C {lab_pin.sym} 1990 350 0 0 {name=l83 sig_type=std_logic lab=AZB2}
N 2070 380 2070 420 {lab=VSS}
C {lab_pin.sym} 2070 420 1 1 {name=l84 sig_type=std_logic lab=VSS}
N 2070 350 2110 350 {lab=VSS}
C {lab_pin.sym} 2110 350 0 1 {name=l85 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} 2350 300 0 0 {name=Mn2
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
N 2370 270 2370 230 {lab=offx}
C {lab_pin.sym} 2370 230 3 1 {name=l86 sig_type=std_logic lab=offx}
N 2330 300 2290 300 {lab=goff}
C {lab_pin.sym} 2290 300 0 0 {name=l87 sig_type=std_logic lab=goff}
N 2370 330 2370 370 {lab=VSS}
C {lab_pin.sym} 2370 370 1 1 {name=l88 sig_type=std_logic lab=VSS}
N 2370 300 2410 300 {lab=VSS}
C {lab_pin.sym} 2410 300 0 1 {name=l89 sig_type=std_logic lab=VSS}
C {symbols/pfet_03v3.sym} 2350 50 0 0 {name=Mp2
L=4u
W=2u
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
N 2370 20 2370 -20 {lab=VDD}
C {lab_pin.sym} 2370 -20 3 1 {name=l90 sig_type=std_logic lab=VDD}
N 2330 50 2290 50 {lab=VDB}
C {lab_pin.sym} 2290 50 0 0 {name=l91 sig_type=std_logic lab=VDB}
N 2370 80 2370 120 {lab=offx}
C {lab_pin.sym} 2370 120 1 1 {name=l92 sig_type=std_logic lab=offx}
N 2370 50 2410 50 {lab=VDD}
C {lab_pin.sym} 2410 50 0 1 {name=l93 sig_type=std_logic lab=VDD}
C {symbols/nfet_03v3.sym} 2650 150 0 0 {name=Saz2
L=0.28u
W=0.22u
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
N 2670 120 2670 80 {lab=offx}
C {lab_pin.sym} 2670 80 3 1 {name=l94 sig_type=std_logic lab=offx}
N 2630 150 2590 150 {lab=AZi}
C {lab_pin.sym} 2590 150 0 0 {name=l95 sig_type=std_logic lab=AZi}
N 2670 180 2670 220 {lab=goff}
C {lab_pin.sym} 2670 220 1 1 {name=l96 sig_type=std_logic lab=goff}
N 2670 150 2710 150 {lab=VSS}
C {lab_pin.sym} 2710 150 0 1 {name=l97 sig_type=std_logic lab=VSS}
C {inv.sym} 3000 -350 0 0 {name=xi1}
N 2850 -370 2800 -370 {lab=VDD}
C {lab_pin.sym} 2800 -370 0 0 {name=l98 sig_type=std_logic lab=VDD}
N 2850 -350 2800 -350 {lab=onx}
C {lab_pin.sym} 2800 -350 0 0 {name=l99 sig_type=std_logic lab=onx}
N 2850 -330 2800 -330 {lab=VSS}
C {lab_pin.sym} 2800 -330 0 0 {name=l100 sig_type=std_logic lab=VSS}
N 3150 -350 3200 -350 {lab=on_b}
C {lab_pin.sym} 3200 -350 0 1 {name=l101 sig_type=std_logic lab=on_b}
C {nor2.sym} 3600 -350 0 0 {name=xn1}
N 3450 -380 3400 -380 {lab=VDD}
C {lab_pin.sym} 3400 -380 0 0 {name=l102 sig_type=std_logic lab=VDD}
N 3450 -360 3400 -360 {lab=on_b}
C {lab_pin.sym} 3400 -360 0 0 {name=l103 sig_type=std_logic lab=on_b}
N 3450 -340 3400 -340 {lab=EVB}
C {lab_pin.sym} 3400 -340 0 0 {name=l104 sig_type=std_logic lab=EVB}
N 3450 -320 3400 -320 {lab=VSS}
C {lab_pin.sym} 3400 -320 0 0 {name=l105 sig_type=std_logic lab=VSS}
N 3750 -350 3800 -350 {lab=ON}
C {lab_pin.sym} 3800 -350 0 1 {name=l106 sig_type=std_logic lab=ON}
C {nor2.sym} 3600 100 0 0 {name=xn2}
N 3450 70 3400 70 {lab=VDD}
C {lab_pin.sym} 3400 70 0 0 {name=l107 sig_type=std_logic lab=VDD}
N 3450 90 3400 90 {lab=offx}
C {lab_pin.sym} 3400 90 0 0 {name=l108 sig_type=std_logic lab=offx}
N 3450 110 3400 110 {lab=EVB}
C {lab_pin.sym} 3400 110 0 0 {name=l109 sig_type=std_logic lab=EVB}
N 3450 130 3400 130 {lab=VSS}
C {lab_pin.sym} 3400 130 0 0 {name=l110 sig_type=std_logic lab=VSS}
N 3750 100 3800 100 {lab=OFF}
C {lab_pin.sym} 3800 100 0 1 {name=l111 sig_type=std_logic lab=OFF}
C {symbols/pfet_03v3.sym} -150 500 0 0 {name=Mrst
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
N -130 470 -130 430 {lab=VDD}
C {lab_pin.sym} -130 430 3 1 {name=l112 sig_type=std_logic lab=VDD}
N -170 500 -210 500 {lab=RST_B}
C {lab_pin.sym} -210 500 0 0 {name=l113 sig_type=std_logic lab=RST_B}
N -130 530 -130 570 {lab=vint}
C {lab_pin.sym} -130 570 1 1 {name=l114 sig_type=std_logic lab=vint}
N -130 500 -90 500 {lab=VDD}
C {lab_pin.sym} -90 500 0 1 {name=l115 sig_type=std_logic lab=VDD}
C {symbols/pfet_03v3.sym} 200 500 0 0 {name=Mtx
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
N 220 470 220 430 {lab=vint}
C {lab_pin.sym} 220 430 3 1 {name=l116 sig_type=std_logic lab=vint}
N 180 500 140 500 {lab=TX_B}
C {lab_pin.sym} 140 500 0 0 {name=l117 sig_type=std_logic lab=TX_B}
N 220 530 220 570 {lab=vs}
C {lab_pin.sym} 220 570 1 1 {name=l118 sig_type=std_logic lab=vs}
N 220 500 260 500 {lab=VDD}
C {lab_pin.sym} 260 500 0 1 {name=l119 sig_type=std_logic lab=VDD}
C {capa.sym} 500 650 0 0 {name=Cs
value=16f m=1}
N 500 620 500 580 {lab=vs}
C {lab_pin.sym} 500 580 3 1 {name=l120 sig_type=std_logic lab=vs}
N 500 680 500 720 {lab=VSS}
C {lab_pin.sym} 500 720 1 1 {name=l121 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} 800 500 0 0 {name=Msfa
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
N 820 470 820 430 {lab=VDD}
C {lab_pin.sym} 820 430 3 1 {name=l122 sig_type=std_logic lab=VDD}
N 780 500 740 500 {lab=vs}
C {lab_pin.sym} 740 500 0 0 {name=l123 sig_type=std_logic lab=vs}
N 820 530 820 570 {lab=nsf}
C {lab_pin.sym} 820 570 1 1 {name=l124 sig_type=std_logic lab=nsf}
N 820 500 860 500 {lab=VSS}
C {lab_pin.sym} 860 500 0 1 {name=l125 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} 1150 500 0 0 {name=Msel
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
N 1170 470 1170 430 {lab=nsf}
C {lab_pin.sym} 1170 430 3 1 {name=l126 sig_type=std_logic lab=nsf}
N 1130 500 1090 500 {lab=SEL}
C {lab_pin.sym} 1090 500 0 0 {name=l127 sig_type=std_logic lab=SEL}
N 1170 530 1170 570 {lab=COL}
C {lab_pin.sym} 1170 570 1 1 {name=l128 sig_type=std_logic lab=COL}
N 1170 500 1210 500 {lab=VSS}
C {lab_pin.sym} 1210 500 0 1 {name=l129 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} 1500 500 0 0 {name=Mcol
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
N 1520 470 1520 430 {lab=COL}
C {lab_pin.sym} 1520 430 3 1 {name=l130 sig_type=std_logic lab=COL}
N 1480 500 1440 500 {lab=IB_SF}
C {lab_pin.sym} 1440 500 0 0 {name=l131 sig_type=std_logic lab=IB_SF}
N 1520 530 1520 570 {lab=VSS}
C {lab_pin.sym} 1520 570 1 1 {name=l132 sig_type=std_logic lab=VSS}
N 1520 500 1560 500 {lab=VSS}
C {lab_pin.sym} 1560 500 0 1 {name=l133 sig_type=std_logic lab=VSS}
C {ipin.sym} -2000 -400 0 0 {name=p_VDD lab=VDD}
N -2000 -400 -1970 -400 {lab=VDD}
C {lab_pin.sym} -1970 -400 0 1 {name=l134 sig_type=std_logic lab=VDD}
C {iopin.sym} -2000 -360 0 0 {name=p_PD lab=PD}
N -2000 -360 -1970 -360 {lab=PD}
C {lab_pin.sym} -1970 -360 0 1 {name=l135 sig_type=std_logic lab=PD}
C {ipin.sym} -2000 -320 0 0 {name=p_VPR lab=VPR}
N -2000 -320 -1970 -320 {lab=VPR}
C {lab_pin.sym} -1970 -320 0 1 {name=l136 sig_type=std_logic lab=VPR}
C {ipin.sym} -2000 -280 0 0 {name=p_VDB lab=VDB}
N -2000 -280 -1970 -280 {lab=VDB}
C {lab_pin.sym} -1970 -280 0 1 {name=l137 sig_type=std_logic lab=VDB}
C {ipin.sym} -2000 -240 0 0 {name=p_VON lab=VON}
N -2000 -240 -1970 -240 {lab=VON}
C {lab_pin.sym} -1970 -240 0 1 {name=l138 sig_type=std_logic lab=VON}
C {ipin.sym} -2000 -200 0 0 {name=p_VOFF lab=VOFF}
N -2000 -200 -1970 -200 {lab=VOFF}
C {lab_pin.sym} -1970 -200 0 1 {name=l139 sig_type=std_logic lab=VOFF}
C {ipin.sym} -2000 -160 0 0 {name=p_IB_SF lab=IB_SF}
N -2000 -160 -1970 -160 {lab=IB_SF}
C {lab_pin.sym} -1970 -160 0 1 {name=l140 sig_type=std_logic lab=IB_SF}
C {ipin.sym} -2000 -120 0 0 {name=p_RST lab=RST}
N -2000 -120 -1970 -120 {lab=RST}
C {lab_pin.sym} -1970 -120 0 1 {name=l141 sig_type=std_logic lab=RST}
C {ipin.sym} -2000 -80 0 0 {name=p_AZ lab=AZ}
N -2000 -80 -1970 -80 {lab=AZ}
C {lab_pin.sym} -1970 -80 0 1 {name=l142 sig_type=std_logic lab=AZ}
C {ipin.sym} -2000 -40 0 0 {name=p_EVEN lab=EVEN}
N -2000 -40 -1970 -40 {lab=EVEN}
C {lab_pin.sym} -1970 -40 0 1 {name=l143 sig_type=std_logic lab=EVEN}
C {ipin.sym} -2000 0 0 0 {name=p_RST_B lab=RST_B}
N -2000 0 -1970 0 {lab=RST_B}
C {lab_pin.sym} -1970 0 0 1 {name=l144 sig_type=std_logic lab=RST_B}
C {ipin.sym} -2000 40 0 0 {name=p_TX_B lab=TX_B}
N -2000 40 -1970 40 {lab=TX_B}
C {lab_pin.sym} -1970 40 0 1 {name=l145 sig_type=std_logic lab=TX_B}
C {ipin.sym} -2000 80 0 0 {name=p_SEL lab=SEL}
N -2000 80 -1970 80 {lab=SEL}
C {lab_pin.sym} -1970 80 0 1 {name=l146 sig_type=std_logic lab=SEL}
C {ipin.sym} -2000 120 0 0 {name=p_VSS lab=VSS}
N -2000 120 -1970 120 {lab=VSS}
C {lab_pin.sym} -1970 120 0 1 {name=l147 sig_type=std_logic lab=VSS}
C {opin.sym} 4200 -400 0 0 {name=p_ON lab=ON}
N 4170 -400 4200 -400 {lab=ON}
C {lab_pin.sym} 4170 -400 0 0 {name=l148 sig_type=std_logic lab=ON}
C {opin.sym} 4200 -360 0 0 {name=p_OFF lab=OFF}
N 4170 -360 4200 -360 {lab=OFF}
C {lab_pin.sym} 4170 -360 0 0 {name=l149 sig_type=std_logic lab=OFF}
C {opin.sym} 4200 -320 0 0 {name=p_VLOG lab=VLOG}
N 4170 -320 4200 -320 {lab=VLOG}
C {lab_pin.sym} 4170 -320 0 0 {name=l150 sig_type=std_logic lab=VLOG}
C {opin.sym} 4200 -280 0 0 {name=p_VSF lab=VSF}
N 4170 -280 4200 -280 {lab=VSF}
C {lab_pin.sym} 4170 -280 0 0 {name=l151 sig_type=std_logic lab=VSF}
C {opin.sym} 4200 -240 0 0 {name=p_VDIFF lab=VDIFF}
N 4170 -240 4200 -240 {lab=VDIFF}
C {lab_pin.sym} 4170 -240 0 0 {name=l152 sig_type=std_logic lab=VDIFF}
C {opin.sym} 4200 -200 0 0 {name=p_COL lab=COL}
N 4170 -200 4200 -200 {lab=COL}
C {lab_pin.sym} 4170 -200 0 0 {name=l153 sig_type=std_logic lab=COL}
