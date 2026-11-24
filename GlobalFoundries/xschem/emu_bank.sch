v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {emu_bank  -  photocurrent emulator for 4 pixels:  I(PDi) = IPH/500 (EMU_EN=1)  +  IPH/1000 (STEP=1, a +50 % step)} -400 -700 0 0 0.6 0.6 {layer=4}
T {Block 1 (IPH/100, sources) -> Mk1 diode (m=10) -> per pixel Mk2 (m=2, /5) via switch Men, and Mks (m=1, /10) with its drain on PD.} -400 -640 0 0 0.3 0.3 {}
T {STEP switches the SOURCE of each Mks to VSS (Msw). Nothing switches on the high-impedance PD node or on emu_src: a drain-side switch and a gate-side switch both caused false OFF events at the step edge.} -400 -680 0 0 0.3 0.3 {}
T {IPH 10 uA on ua[0] -> 20 nA per pixel, 30 nA with STEP.  Range 1-100 uA -> 2-200 nA.} -400 -600 0 0 0.3 0.3 {}
C {photo_emul.sym} -1300 -250 0 0 {name=x1}
N -1450 -270 -1500 -270 {lab=VDD}
C {lab_pin.sym} -1500 -270 0 0 {name=l1 sig_type=std_logic lab=VDD}
N -1450 -250 -1500 -250 {lab=IPH}
C {lab_pin.sym} -1500 -250 0 0 {name=l2 sig_type=std_logic lab=IPH}
N -1450 -230 -1500 -230 {lab=VSS}
C {lab_pin.sym} -1500 -230 0 0 {name=l3 sig_type=std_logic lab=VSS}
N -1150 -250 -1100 -250 {lab=emu_src}
C {lab_pin.sym} -1100 -250 0 1 {name=l4 sig_type=std_logic lab=emu_src}
C {symbols/nfet_03v3.sym} -1300 100 0 1 {name=Mk1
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
N -1320 70 -1320 30 {lab=emu_src}
C {lab_pin.sym} -1320 30 3 1 {name=l5 sig_type=std_logic lab=emu_src}
N -1280 100 -1240 100 {lab=emu_src}
C {lab_pin.sym} -1240 100 0 1 {name=l6 sig_type=std_logic lab=emu_src}
N -1320 130 -1320 170 {lab=VSS}
C {lab_pin.sym} -1320 170 1 1 {name=l7 sig_type=std_logic lab=VSS}
N -1320 100 -1360 100 {lab=VSS}
C {lab_pin.sym} -1360 100 0 0 {name=l8 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} -800 100 0 0 {name=Mk2_0
L=1u
W=1u
nf=1
m=2
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=nfet_03v3
spiceprefix=X}
N -780 70 -780 30 {lab=e0}
C {lab_pin.sym} -780 30 3 1 {name=l9 sig_type=std_logic lab=e0}
N -820 100 -860 100 {lab=emu_src}
C {lab_pin.sym} -860 100 0 0 {name=l10 sig_type=std_logic lab=emu_src}
N -780 130 -780 170 {lab=VSS}
C {lab_pin.sym} -780 170 1 1 {name=l11 sig_type=std_logic lab=VSS}
N -780 100 -740 100 {lab=VSS}
C {lab_pin.sym} -740 100 0 1 {name=l12 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} -800 -150 0 0 {name=Men_0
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
N -780 -180 -780 -220 {lab=PD0}
C {lab_pin.sym} -780 -220 3 1 {name=l13 sig_type=std_logic lab=PD0}
N -820 -150 -860 -150 {lab=EMU_EN}
C {lab_pin.sym} -860 -150 0 0 {name=l14 sig_type=std_logic lab=EMU_EN}
N -780 -120 -780 -80 {lab=e0}
C {lab_pin.sym} -780 -80 1 1 {name=l15 sig_type=std_logic lab=e0}
N -780 -150 -740 -150 {lab=VSS}
C {lab_pin.sym} -740 -150 0 1 {name=l16 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} -520 100 0 0 {name=Mks_0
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
N -500 70 -500 30 {lab=PD0}
C {lab_pin.sym} -500 30 3 1 {name=l17 sig_type=std_logic lab=PD0}
N -540 100 -580 100 {lab=emu_src}
C {lab_pin.sym} -580 100 0 0 {name=l18 sig_type=std_logic lab=emu_src}
N -500 130 -500 170 {lab=ss0}
C {lab_pin.sym} -500 170 1 1 {name=l19 sig_type=std_logic lab=ss0}
N -500 100 -460 100 {lab=VSS}
C {lab_pin.sym} -460 100 0 1 {name=l20 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} -520 400 0 0 {name=Msw_0
L=0.28u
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
N -500 370 -500 330 {lab=ss0}
C {lab_pin.sym} -500 330 3 1 {name=l21 sig_type=std_logic lab=ss0}
N -540 400 -580 400 {lab=STEP}
C {lab_pin.sym} -580 400 0 0 {name=l22 sig_type=std_logic lab=STEP}
N -500 430 -500 470 {lab=VSS}
C {lab_pin.sym} -500 470 1 1 {name=l23 sig_type=std_logic lab=VSS}
N -500 400 -460 400 {lab=VSS}
C {lab_pin.sym} -460 400 0 1 {name=l24 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} -200 100 0 0 {name=Mk2_1
L=1u
W=1u
nf=1
m=2
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=nfet_03v3
spiceprefix=X}
N -180 70 -180 30 {lab=e1}
C {lab_pin.sym} -180 30 3 1 {name=l25 sig_type=std_logic lab=e1}
N -220 100 -260 100 {lab=emu_src}
C {lab_pin.sym} -260 100 0 0 {name=l26 sig_type=std_logic lab=emu_src}
N -180 130 -180 170 {lab=VSS}
C {lab_pin.sym} -180 170 1 1 {name=l27 sig_type=std_logic lab=VSS}
N -180 100 -140 100 {lab=VSS}
C {lab_pin.sym} -140 100 0 1 {name=l28 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} -200 -150 0 0 {name=Men_1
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
N -180 -180 -180 -220 {lab=PD1}
C {lab_pin.sym} -180 -220 3 1 {name=l29 sig_type=std_logic lab=PD1}
N -220 -150 -260 -150 {lab=EMU_EN}
C {lab_pin.sym} -260 -150 0 0 {name=l30 sig_type=std_logic lab=EMU_EN}
N -180 -120 -180 -80 {lab=e1}
C {lab_pin.sym} -180 -80 1 1 {name=l31 sig_type=std_logic lab=e1}
N -180 -150 -140 -150 {lab=VSS}
C {lab_pin.sym} -140 -150 0 1 {name=l32 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} 80 100 0 0 {name=Mks_1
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
N 100 70 100 30 {lab=PD1}
C {lab_pin.sym} 100 30 3 1 {name=l33 sig_type=std_logic lab=PD1}
N 60 100 20 100 {lab=emu_src}
C {lab_pin.sym} 20 100 0 0 {name=l34 sig_type=std_logic lab=emu_src}
N 100 130 100 170 {lab=ss1}
C {lab_pin.sym} 100 170 1 1 {name=l35 sig_type=std_logic lab=ss1}
N 100 100 140 100 {lab=VSS}
C {lab_pin.sym} 140 100 0 1 {name=l36 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} 80 400 0 0 {name=Msw_1
L=0.28u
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
N 100 370 100 330 {lab=ss1}
C {lab_pin.sym} 100 330 3 1 {name=l37 sig_type=std_logic lab=ss1}
N 60 400 20 400 {lab=STEP}
C {lab_pin.sym} 20 400 0 0 {name=l38 sig_type=std_logic lab=STEP}
N 100 430 100 470 {lab=VSS}
C {lab_pin.sym} 100 470 1 1 {name=l39 sig_type=std_logic lab=VSS}
N 100 400 140 400 {lab=VSS}
C {lab_pin.sym} 140 400 0 1 {name=l40 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} 400 100 0 0 {name=Mk2_2
L=1u
W=1u
nf=1
m=2
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=nfet_03v3
spiceprefix=X}
N 420 70 420 30 {lab=e2}
C {lab_pin.sym} 420 30 3 1 {name=l41 sig_type=std_logic lab=e2}
N 380 100 340 100 {lab=emu_src}
C {lab_pin.sym} 340 100 0 0 {name=l42 sig_type=std_logic lab=emu_src}
N 420 130 420 170 {lab=VSS}
C {lab_pin.sym} 420 170 1 1 {name=l43 sig_type=std_logic lab=VSS}
N 420 100 460 100 {lab=VSS}
C {lab_pin.sym} 460 100 0 1 {name=l44 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} 400 -150 0 0 {name=Men_2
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
N 420 -180 420 -220 {lab=PD2}
C {lab_pin.sym} 420 -220 3 1 {name=l45 sig_type=std_logic lab=PD2}
N 380 -150 340 -150 {lab=EMU_EN}
C {lab_pin.sym} 340 -150 0 0 {name=l46 sig_type=std_logic lab=EMU_EN}
N 420 -120 420 -80 {lab=e2}
C {lab_pin.sym} 420 -80 1 1 {name=l47 sig_type=std_logic lab=e2}
N 420 -150 460 -150 {lab=VSS}
C {lab_pin.sym} 460 -150 0 1 {name=l48 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} 680 100 0 0 {name=Mks_2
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
N 700 70 700 30 {lab=PD2}
C {lab_pin.sym} 700 30 3 1 {name=l49 sig_type=std_logic lab=PD2}
N 660 100 620 100 {lab=emu_src}
C {lab_pin.sym} 620 100 0 0 {name=l50 sig_type=std_logic lab=emu_src}
N 700 130 700 170 {lab=ss2}
C {lab_pin.sym} 700 170 1 1 {name=l51 sig_type=std_logic lab=ss2}
N 700 100 740 100 {lab=VSS}
C {lab_pin.sym} 740 100 0 1 {name=l52 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} 680 400 0 0 {name=Msw_2
L=0.28u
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
N 700 370 700 330 {lab=ss2}
C {lab_pin.sym} 700 330 3 1 {name=l53 sig_type=std_logic lab=ss2}
N 660 400 620 400 {lab=STEP}
C {lab_pin.sym} 620 400 0 0 {name=l54 sig_type=std_logic lab=STEP}
N 700 430 700 470 {lab=VSS}
C {lab_pin.sym} 700 470 1 1 {name=l55 sig_type=std_logic lab=VSS}
N 700 400 740 400 {lab=VSS}
C {lab_pin.sym} 740 400 0 1 {name=l56 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} 1000 100 0 0 {name=Mk2_3
L=1u
W=1u
nf=1
m=2
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=nfet_03v3
spiceprefix=X}
N 1020 70 1020 30 {lab=e3}
C {lab_pin.sym} 1020 30 3 1 {name=l57 sig_type=std_logic lab=e3}
N 980 100 940 100 {lab=emu_src}
C {lab_pin.sym} 940 100 0 0 {name=l58 sig_type=std_logic lab=emu_src}
N 1020 130 1020 170 {lab=VSS}
C {lab_pin.sym} 1020 170 1 1 {name=l59 sig_type=std_logic lab=VSS}
N 1020 100 1060 100 {lab=VSS}
C {lab_pin.sym} 1060 100 0 1 {name=l60 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} 1000 -150 0 0 {name=Men_3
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
N 1020 -180 1020 -220 {lab=PD3}
C {lab_pin.sym} 1020 -220 3 1 {name=l61 sig_type=std_logic lab=PD3}
N 980 -150 940 -150 {lab=EMU_EN}
C {lab_pin.sym} 940 -150 0 0 {name=l62 sig_type=std_logic lab=EMU_EN}
N 1020 -120 1020 -80 {lab=e3}
C {lab_pin.sym} 1020 -80 1 1 {name=l63 sig_type=std_logic lab=e3}
N 1020 -150 1060 -150 {lab=VSS}
C {lab_pin.sym} 1060 -150 0 1 {name=l64 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} 1280 100 0 0 {name=Mks_3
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
N 1300 70 1300 30 {lab=PD3}
C {lab_pin.sym} 1300 30 3 1 {name=l65 sig_type=std_logic lab=PD3}
N 1260 100 1220 100 {lab=emu_src}
C {lab_pin.sym} 1220 100 0 0 {name=l66 sig_type=std_logic lab=emu_src}
N 1300 130 1300 170 {lab=ss3}
C {lab_pin.sym} 1300 170 1 1 {name=l67 sig_type=std_logic lab=ss3}
N 1300 100 1340 100 {lab=VSS}
C {lab_pin.sym} 1340 100 0 1 {name=l68 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} 1280 400 0 0 {name=Msw_3
L=0.28u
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
N 1300 370 1300 330 {lab=ss3}
C {lab_pin.sym} 1300 330 3 1 {name=l69 sig_type=std_logic lab=ss3}
N 1260 400 1220 400 {lab=STEP}
C {lab_pin.sym} 1220 400 0 0 {name=l70 sig_type=std_logic lab=STEP}
N 1300 430 1300 470 {lab=VSS}
C {lab_pin.sym} 1300 470 1 1 {name=l71 sig_type=std_logic lab=VSS}
N 1300 400 1340 400 {lab=VSS}
C {lab_pin.sym} 1340 400 0 1 {name=l72 sig_type=std_logic lab=VSS}
C {ipin.sym} -1900 -350 0 0 {name=p_VDD lab=VDD}
N -1900 -350 -1870 -350 {lab=VDD}
C {lab_pin.sym} -1870 -350 0 1 {name=l73 sig_type=std_logic lab=VDD}
C {ipin.sym} -1900 -310 0 0 {name=p_IPH lab=IPH}
N -1900 -310 -1870 -310 {lab=IPH}
C {lab_pin.sym} -1870 -310 0 1 {name=l74 sig_type=std_logic lab=IPH}
C {ipin.sym} -1900 -270 0 0 {name=p_EMU_EN lab=EMU_EN}
N -1900 -270 -1870 -270 {lab=EMU_EN}
C {lab_pin.sym} -1870 -270 0 1 {name=l75 sig_type=std_logic lab=EMU_EN}
C {ipin.sym} -1900 -230 0 0 {name=p_STEP lab=STEP}
N -1900 -230 -1870 -230 {lab=STEP}
C {lab_pin.sym} -1870 -230 0 1 {name=l76 sig_type=std_logic lab=STEP}
C {ipin.sym} -1900 -190 0 0 {name=p_VSS lab=VSS}
N -1900 -190 -1870 -190 {lab=VSS}
C {lab_pin.sym} -1870 -190 0 1 {name=l77 sig_type=std_logic lab=VSS}
C {iopin.sym} 2000 -350 0 0 {name=p_PD0 lab=PD0}
N 1970 -350 2000 -350 {lab=PD0}
C {lab_pin.sym} 1970 -350 0 0 {name=l78 sig_type=std_logic lab=PD0}
C {iopin.sym} 2000 -310 0 0 {name=p_PD1 lab=PD1}
N 1970 -310 2000 -310 {lab=PD1}
C {lab_pin.sym} 1970 -310 0 0 {name=l79 sig_type=std_logic lab=PD1}
C {iopin.sym} 2000 -270 0 0 {name=p_PD2 lab=PD2}
N 1970 -270 2000 -270 {lab=PD2}
C {lab_pin.sym} 1970 -270 0 0 {name=l80 sig_type=std_logic lab=PD2}
C {iopin.sym} 2000 -230 0 0 {name=p_PD3 lab=PD3}
N 1970 -230 2000 -230 {lab=PD3}
C {lab_pin.sym} 1970 -230 0 0 {name=l81 sig_type=std_logic lab=PD3}
