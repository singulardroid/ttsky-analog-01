v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {Block 3  logpr  -  logarithmic photoreceptor (GF180MCU-D)} -400 -700 0 0 0.6 0.6 {layer=4}
T {New vs SKY130: Mfb drain is pin VFB (tie to VDD for the plain DVS front end; in the DAVIS pixel it is the APS integration node).} -400 -640 0 0 0.3 0.3 {}
C {symbols/pfet_03v3.sym} 200 -250 0 0 {name=Mp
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
model=pfet_03v3
spiceprefix=X}
N 220 -280 220 -320 {lab=VDD}
C {lab_pin.sym} 220 -320 3 1 {name=l1 sig_type=std_logic lab=VDD}
N 180 -250 140 -250 {lab=VPR}
C {lab_pin.sym} 140 -250 0 0 {name=l2 sig_type=std_logic lab=VPR}
N 220 -220 220 -180 {lab=VLOG}
C {lab_pin.sym} 220 -180 1 1 {name=l3 sig_type=std_logic lab=VLOG}
N 220 -250 260 -250 {lab=VDD}
C {lab_pin.sym} 260 -250 0 1 {name=l4 sig_type=std_logic lab=VDD}
C {symbols/nfet_03v3.sym} 200 50 0 0 {name=Mn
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
N 220 20 220 -20 {lab=VLOG}
C {lab_pin.sym} 220 -20 3 1 {name=l5 sig_type=std_logic lab=VLOG}
N 180 50 140 50 {lab=PD}
C {lab_pin.sym} 140 50 0 0 {name=l6 sig_type=std_logic lab=PD}
N 220 80 220 120 {lab=VSS}
C {lab_pin.sym} 220 120 1 1 {name=l7 sig_type=std_logic lab=VSS}
N 220 50 260 50 {lab=VSS}
C {lab_pin.sym} 260 50 0 1 {name=l8 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} -200 -100 0 1 {name=Mfb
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
N -220 -130 -220 -170 {lab=VFB}
C {lab_pin.sym} -220 -170 3 1 {name=l9 sig_type=std_logic lab=VFB}
N -180 -100 -140 -100 {lab=VLOG}
C {lab_pin.sym} -140 -100 0 1 {name=l10 sig_type=std_logic lab=VLOG}
N -220 -70 -220 -30 {lab=PD}
C {lab_pin.sym} -220 -30 1 1 {name=l11 sig_type=std_logic lab=PD}
N -220 -100 -260 -100 {lab=VSS}
C {lab_pin.sym} -260 -100 0 0 {name=l12 sig_type=std_logic lab=VSS}
C {ipin.sym} -700 -300 0 0 {name=p_VDD lab=VDD}
N -700 -300 -670 -300 {lab=VDD}
C {lab_pin.sym} -670 -300 0 1 {name=l13 sig_type=std_logic lab=VDD}
C {ipin.sym} -700 -260 0 0 {name=p_VPR lab=VPR}
N -700 -260 -670 -260 {lab=VPR}
C {lab_pin.sym} -670 -260 0 1 {name=l14 sig_type=std_logic lab=VPR}
C {iopin.sym} -700 -220 0 0 {name=p_PD lab=PD}
N -700 -220 -670 -220 {lab=PD}
C {lab_pin.sym} -670 -220 0 1 {name=l15 sig_type=std_logic lab=PD}
C {ipin.sym} -700 -180 0 0 {name=p_VSS lab=VSS}
N -700 -180 -670 -180 {lab=VSS}
C {lab_pin.sym} -670 -180 0 1 {name=l16 sig_type=std_logic lab=VSS}
C {opin.sym} 700 -300 0 0 {name=p_VLOG lab=VLOG}
N 670 -300 700 -300 {lab=VLOG}
C {lab_pin.sym} 670 -300 0 0 {name=l17 sig_type=std_logic lab=VLOG}
C {iopin.sym} 700 -260 0 0 {name=p_VFB lab=VFB}
N 670 -260 700 -260 {lab=VFB}
C {lab_pin.sym} 670 -260 0 0 {name=l18 sig_type=std_logic lab=VFB}
