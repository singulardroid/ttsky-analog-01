v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {tgate  -  CMOS transmission gate, conducts when EN=1 / ENB=0} -400 -700 0 0 0.6 0.6 {layer=4}
C {symbols/nfet_03v3.sym} 0 100 0 0 {name=Mn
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
N 20 70 20 30 {lab=A}
C {lab_pin.sym} 20 30 3 1 {name=l1 sig_type=std_logic lab=A}
N -20 100 -60 100 {lab=EN}
C {lab_pin.sym} -60 100 0 0 {name=l2 sig_type=std_logic lab=EN}
N 20 130 20 170 {lab=B}
C {lab_pin.sym} 20 170 1 1 {name=l3 sig_type=std_logic lab=B}
N 20 100 60 100 {lab=VSS}
C {lab_pin.sym} 60 100 0 1 {name=l4 sig_type=std_logic lab=VSS}
C {symbols/pfet_03v3.sym} 0 -150 0 0 {name=Mp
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
N 20 -180 20 -220 {lab=B}
C {lab_pin.sym} 20 -220 3 1 {name=l5 sig_type=std_logic lab=B}
N -20 -150 -60 -150 {lab=ENB}
C {lab_pin.sym} -60 -150 0 0 {name=l6 sig_type=std_logic lab=ENB}
N 20 -120 20 -80 {lab=A}
C {lab_pin.sym} 20 -80 1 1 {name=l7 sig_type=std_logic lab=A}
N 20 -150 60 -150 {lab=VDD}
C {lab_pin.sym} 60 -150 0 1 {name=l8 sig_type=std_logic lab=VDD}
C {ipin.sym} -500 -300 0 0 {name=p_VDD lab=VDD}
N -500 -300 -470 -300 {lab=VDD}
C {lab_pin.sym} -470 -300 0 1 {name=l9 sig_type=std_logic lab=VDD}
C {iopin.sym} -500 -260 0 0 {name=p_A lab=A}
N -500 -260 -470 -260 {lab=A}
C {lab_pin.sym} -470 -260 0 1 {name=l10 sig_type=std_logic lab=A}
C {ipin.sym} -500 -220 0 0 {name=p_EN lab=EN}
N -500 -220 -470 -220 {lab=EN}
C {lab_pin.sym} -470 -220 0 1 {name=l11 sig_type=std_logic lab=EN}
C {ipin.sym} -500 -180 0 0 {name=p_ENB lab=ENB}
N -500 -180 -470 -180 {lab=ENB}
C {lab_pin.sym} -470 -180 0 1 {name=l12 sig_type=std_logic lab=ENB}
C {ipin.sym} -500 -140 0 0 {name=p_VSS lab=VSS}
N -500 -140 -470 -140 {lab=VSS}
C {lab_pin.sym} -470 -140 0 1 {name=l13 sig_type=std_logic lab=VSS}
C {iopin.sym} 500 -300 0 0 {name=p_B lab=B}
N 470 -300 500 -300 {lab=B}
C {lab_pin.sym} 470 -300 0 0 {name=l14 sig_type=std_logic lab=B}
