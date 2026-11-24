v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {nor2  -  2-input NOR (3.3 V)} -400 -700 0 0 0.6 0.6 {layer=4}
C {symbols/pfet_03v3.sym} 0 -300 0 0 {name=Mp1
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
model=pfet_03v3
spiceprefix=X}
N 20 -330 20 -370 {lab=VDD}
C {lab_pin.sym} 20 -370 3 1 {name=l1 sig_type=std_logic lab=VDD}
N -20 -300 -60 -300 {lab=A}
C {lab_pin.sym} -60 -300 0 0 {name=l2 sig_type=std_logic lab=A}
N 20 -270 20 -230 {lab=n1}
C {lab_pin.sym} 20 -230 1 1 {name=l3 sig_type=std_logic lab=n1}
N 20 -300 60 -300 {lab=VDD}
C {lab_pin.sym} 60 -300 0 1 {name=l4 sig_type=std_logic lab=VDD}
C {symbols/pfet_03v3.sym} 0 -100 0 0 {name=Mp2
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
model=pfet_03v3
spiceprefix=X}
N 20 -130 20 -170 {lab=n1}
C {lab_pin.sym} 20 -170 3 1 {name=l5 sig_type=std_logic lab=n1}
N -20 -100 -60 -100 {lab=B}
C {lab_pin.sym} -60 -100 0 0 {name=l6 sig_type=std_logic lab=B}
N 20 -70 20 -30 {lab=Y}
C {lab_pin.sym} 20 -30 1 1 {name=l7 sig_type=std_logic lab=Y}
N 20 -100 60 -100 {lab=VDD}
C {lab_pin.sym} 60 -100 0 1 {name=l8 sig_type=std_logic lab=VDD}
C {symbols/nfet_03v3.sym} -200 150 0 0 {name=Mn1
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
N -180 120 -180 80 {lab=Y}
C {lab_pin.sym} -180 80 3 1 {name=l9 sig_type=std_logic lab=Y}
N -220 150 -260 150 {lab=A}
C {lab_pin.sym} -260 150 0 0 {name=l10 sig_type=std_logic lab=A}
N -180 180 -180 220 {lab=VSS}
C {lab_pin.sym} -180 220 1 1 {name=l11 sig_type=std_logic lab=VSS}
N -180 150 -140 150 {lab=VSS}
C {lab_pin.sym} -140 150 0 1 {name=l12 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} 200 150 0 0 {name=Mn2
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
N 220 120 220 80 {lab=Y}
C {lab_pin.sym} 220 80 3 1 {name=l13 sig_type=std_logic lab=Y}
N 180 150 140 150 {lab=B}
C {lab_pin.sym} 140 150 0 0 {name=l14 sig_type=std_logic lab=B}
N 220 180 220 220 {lab=VSS}
C {lab_pin.sym} 220 220 1 1 {name=l15 sig_type=std_logic lab=VSS}
N 220 150 260 150 {lab=VSS}
C {lab_pin.sym} 260 150 0 1 {name=l16 sig_type=std_logic lab=VSS}
C {ipin.sym} -600 -300 0 0 {name=p_VDD lab=VDD}
N -600 -300 -570 -300 {lab=VDD}
C {lab_pin.sym} -570 -300 0 1 {name=l17 sig_type=std_logic lab=VDD}
C {ipin.sym} -600 -260 0 0 {name=p_A lab=A}
N -600 -260 -570 -260 {lab=A}
C {lab_pin.sym} -570 -260 0 1 {name=l18 sig_type=std_logic lab=A}
C {ipin.sym} -600 -220 0 0 {name=p_B lab=B}
N -600 -220 -570 -220 {lab=B}
C {lab_pin.sym} -570 -220 0 1 {name=l19 sig_type=std_logic lab=B}
C {ipin.sym} -600 -180 0 0 {name=p_VSS lab=VSS}
N -600 -180 -570 -180 {lab=VSS}
C {lab_pin.sym} -570 -180 0 1 {name=l20 sig_type=std_logic lab=VSS}
C {opin.sym} 600 -300 0 0 {name=p_Y lab=Y}
N 570 -300 600 -300 {lab=Y}
C {lab_pin.sym} 570 -300 0 0 {name=l21 sig_type=std_logic lab=Y}
