v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {Block 1  photo_emul  (GF180MCU-D, 3.3 V)   Iout = Iin / 100} -400 -700 0 0 0.6 0.6 {layer=4}
T {M1:M2 = 10:1 NMOS, M3:M4 = 10:1 PMOS. Same sizes as the SKY130 cell; W/L now in metres (u suffix) and GF180 3.3 V devices.} -400 -640 0 0 0.3 0.3 {}
C {symbols/nfet_03v3.sym} -150 0 0 1 {name=M1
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
N -170 -30 -170 -70 {lab=IIN}
C {lab_pin.sym} -170 -70 3 1 {name=l1 sig_type=std_logic lab=IIN}
N -130 0 -90 0 {lab=IIN}
C {lab_pin.sym} -90 0 0 1 {name=l2 sig_type=std_logic lab=IIN}
N -170 30 -170 70 {lab=VSS}
C {lab_pin.sym} -170 70 1 1 {name=l3 sig_type=std_logic lab=VSS}
N -170 0 -210 0 {lab=VSS}
C {lab_pin.sym} -210 0 0 0 {name=l4 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} 100 0 0 0 {name=M2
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
N 120 -30 120 -70 {lab=net1}
C {lab_pin.sym} 120 -70 3 1 {name=l5 sig_type=std_logic lab=net1}
N 80 0 40 0 {lab=IIN}
C {lab_pin.sym} 40 0 0 0 {name=l6 sig_type=std_logic lab=IIN}
N 120 30 120 70 {lab=VSS}
C {lab_pin.sym} 120 70 1 1 {name=l7 sig_type=std_logic lab=VSS}
N 120 0 160 0 {lab=VSS}
C {lab_pin.sym} 160 0 0 1 {name=l8 sig_type=std_logic lab=VSS}
C {symbols/pfet_03v3.sym} 300 -250 0 1 {name=M3
L=1u
W=2u
nf=1
m=10
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=pfet_03v3
spiceprefix=X}
N 280 -280 280 -320 {lab=VDD}
C {lab_pin.sym} 280 -320 3 1 {name=l9 sig_type=std_logic lab=VDD}
N 320 -250 360 -250 {lab=net1}
C {lab_pin.sym} 360 -250 0 1 {name=l10 sig_type=std_logic lab=net1}
N 280 -220 280 -180 {lab=net1}
C {lab_pin.sym} 280 -180 1 1 {name=l11 sig_type=std_logic lab=net1}
N 280 -250 240 -250 {lab=VDD}
C {lab_pin.sym} 240 -250 0 0 {name=l12 sig_type=std_logic lab=VDD}
C {symbols/pfet_03v3.sym} 550 -250 0 0 {name=M4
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
model=pfet_03v3
spiceprefix=X}
N 570 -280 570 -320 {lab=VDD}
C {lab_pin.sym} 570 -320 3 1 {name=l13 sig_type=std_logic lab=VDD}
N 530 -250 490 -250 {lab=net1}
C {lab_pin.sym} 490 -250 0 0 {name=l14 sig_type=std_logic lab=net1}
N 570 -220 570 -180 {lab=IOUT}
C {lab_pin.sym} 570 -180 1 1 {name=l15 sig_type=std_logic lab=IOUT}
N 570 -250 610 -250 {lab=VDD}
C {lab_pin.sym} 610 -250 0 1 {name=l16 sig_type=std_logic lab=VDD}
C {ipin.sym} -700 -300 0 0 {name=p_VDD lab=VDD}
N -700 -300 -670 -300 {lab=VDD}
C {lab_pin.sym} -670 -300 0 1 {name=l17 sig_type=std_logic lab=VDD}
C {ipin.sym} -700 -260 0 0 {name=p_IIN lab=IIN}
N -700 -260 -670 -260 {lab=IIN}
C {lab_pin.sym} -670 -260 0 1 {name=l18 sig_type=std_logic lab=IIN}
C {ipin.sym} -700 -220 0 0 {name=p_VSS lab=VSS}
N -700 -220 -670 -220 {lab=VSS}
C {lab_pin.sym} -670 -220 0 1 {name=l19 sig_type=std_logic lab=VSS}
C {opin.sym} 900 -300 0 0 {name=p_IOUT lab=IOUT}
N 870 -300 900 -300 {lab=IOUT}
C {lab_pin.sym} 870 -300 0 0 {name=l20 sig_type=std_logic lab=IOUT}
