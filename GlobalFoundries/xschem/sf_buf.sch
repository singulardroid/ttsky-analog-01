v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {Block 2  sf_buf  -  NMOS source follower, mirrored bias (GF180MCU-D)} -400 -700 0 0 0.6 0.6 {layer=4}
T {Msf body = VSS (common p-substrate) -> gain ~0.79. Level shift ~0.88 V at 1 uA.} -400 -640 0 0 0.3 0.3 {}
C {symbols/nfet_03v3.sym} 100 -200 0 0 {name=Msf
L=0.5u
W=4u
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
N 120 -230 120 -270 {lab=VDD}
C {lab_pin.sym} 120 -270 3 1 {name=l1 sig_type=std_logic lab=VDD}
N 80 -200 40 -200 {lab=VIN}
C {lab_pin.sym} 40 -200 0 0 {name=l2 sig_type=std_logic lab=VIN}
N 120 -170 120 -130 {lab=VOUT}
C {lab_pin.sym} 120 -130 1 1 {name=l3 sig_type=std_logic lab=VOUT}
N 120 -200 160 -200 {lab=VSS}
C {lab_pin.sym} 160 -200 0 1 {name=l4 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} 100 100 0 0 {name=Mb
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
N 120 70 120 30 {lab=VOUT}
C {lab_pin.sym} 120 30 3 1 {name=l5 sig_type=std_logic lab=VOUT}
N 80 100 40 100 {lab=IBIAS}
C {lab_pin.sym} 40 100 0 0 {name=l6 sig_type=std_logic lab=IBIAS}
N 120 130 120 170 {lab=VSS}
C {lab_pin.sym} 120 170 1 1 {name=l7 sig_type=std_logic lab=VSS}
N 120 100 160 100 {lab=VSS}
C {lab_pin.sym} 160 100 0 1 {name=l8 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} -200 100 0 1 {name=Mb1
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
N -220 70 -220 30 {lab=IBIAS}
C {lab_pin.sym} -220 30 3 1 {name=l9 sig_type=std_logic lab=IBIAS}
N -180 100 -140 100 {lab=IBIAS}
C {lab_pin.sym} -140 100 0 1 {name=l10 sig_type=std_logic lab=IBIAS}
N -220 130 -220 170 {lab=VSS}
C {lab_pin.sym} -220 170 1 1 {name=l11 sig_type=std_logic lab=VSS}
N -220 100 -260 100 {lab=VSS}
C {lab_pin.sym} -260 100 0 0 {name=l12 sig_type=std_logic lab=VSS}
C {ipin.sym} -700 -300 0 0 {name=p_VDD lab=VDD}
N -700 -300 -670 -300 {lab=VDD}
C {lab_pin.sym} -670 -300 0 1 {name=l13 sig_type=std_logic lab=VDD}
C {ipin.sym} -700 -260 0 0 {name=p_VIN lab=VIN}
N -700 -260 -670 -260 {lab=VIN}
C {lab_pin.sym} -670 -260 0 1 {name=l14 sig_type=std_logic lab=VIN}
C {ipin.sym} -700 -220 0 0 {name=p_IBIAS lab=IBIAS}
N -700 -220 -670 -220 {lab=IBIAS}
C {lab_pin.sym} -670 -220 0 1 {name=l15 sig_type=std_logic lab=IBIAS}
C {ipin.sym} -700 -180 0 0 {name=p_VSS lab=VSS}
N -700 -180 -670 -180 {lab=VSS}
C {lab_pin.sym} -670 -180 0 1 {name=l16 sig_type=std_logic lab=VSS}
C {opin.sym} 700 -300 0 0 {name=p_VOUT lab=VOUT}
N 670 -300 700 -300 {lab=VOUT}
C {lab_pin.sym} 670 -300 0 0 {name=l17 sig_type=std_logic lab=VOUT}
