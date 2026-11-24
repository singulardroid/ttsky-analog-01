v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {tielo  -  holds an unused digital output low (no direct short between a pin and VGND)} -400 -700 0 0 0.6 0.6 {layer=4}
C {symbols/nfet_03v3.sym} 0 0 0 0 {name=Mn
L=0.28u
W=0.5u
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
N 20 -30 20 -70 {lab=Y}
C {lab_pin.sym} 20 -70 3 1 {name=l1 sig_type=std_logic lab=Y}
N -20 0 -60 0 {lab=VDD}
C {lab_pin.sym} -60 0 0 0 {name=l2 sig_type=std_logic lab=VDD}
N 20 30 20 70 {lab=VSS}
C {lab_pin.sym} 20 70 1 1 {name=l3 sig_type=std_logic lab=VSS}
N 20 0 60 0 {lab=VSS}
C {lab_pin.sym} 60 0 0 1 {name=l4 sig_type=std_logic lab=VSS}
C {ipin.sym} -500 -300 0 0 {name=p_VDD lab=VDD}
N -500 -300 -470 -300 {lab=VDD}
C {lab_pin.sym} -470 -300 0 1 {name=l5 sig_type=std_logic lab=VDD}
C {ipin.sym} -500 -260 0 0 {name=p_VSS lab=VSS}
N -500 -260 -470 -260 {lab=VSS}
C {lab_pin.sym} -470 -260 0 1 {name=l6 sig_type=std_logic lab=VSS}
C {opin.sym} 500 -300 0 0 {name=p_Y lab=Y}
N 470 -300 500 -300 {lab=Y}
C {lab_pin.sym} 470 -300 0 0 {name=l7 sig_type=std_logic lab=Y}
