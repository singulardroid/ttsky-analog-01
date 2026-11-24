v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {obuf  -  pin driver: PMOS-input OTA in unity gain (range ~0.15 .. 2.1 V)} -400 -700 0 0 0.6 0.6 {layer=4}
T {Why not block 2: an NMOS follower shifts down ~0.9 V, so VDIFF (0.76 V) and VSF (~0.5 V) would hit ground. TT gives only a passive switch per analog pin - no amplifier.} -400 -640 0 0 0.3 0.3 {}
T {IBIAS: current INTO the pin (diode Mb1). Ibias = tail current = slew Ibias/C_pin.} -400 -600 0 0 0.3 0.3 {}
C {symbols/nfet_03v3.sym} -450 250 0 1 {name=Mb1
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
N -470 220 -470 180 {lab=IBIAS}
C {lab_pin.sym} -470 180 3 1 {name=l1 sig_type=std_logic lab=IBIAS}
N -430 250 -390 250 {lab=IBIAS}
C {lab_pin.sym} -390 250 0 1 {name=l2 sig_type=std_logic lab=IBIAS}
N -470 280 -470 320 {lab=VSS}
C {lab_pin.sym} -470 320 1 1 {name=l3 sig_type=std_logic lab=VSS}
N -470 250 -510 250 {lab=VSS}
C {lab_pin.sym} -510 250 0 0 {name=l4 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} -200 250 0 0 {name=Mb2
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
N -180 220 -180 180 {lab=pb}
C {lab_pin.sym} -180 180 3 1 {name=l5 sig_type=std_logic lab=pb}
N -220 250 -260 250 {lab=IBIAS}
C {lab_pin.sym} -260 250 0 0 {name=l6 sig_type=std_logic lab=IBIAS}
N -180 280 -180 320 {lab=VSS}
C {lab_pin.sym} -180 320 1 1 {name=l7 sig_type=std_logic lab=VSS}
N -180 250 -140 250 {lab=VSS}
C {lab_pin.sym} -140 250 0 1 {name=l8 sig_type=std_logic lab=VSS}
C {symbols/pfet_03v3.sym} -200 -300 0 1 {name=Mpb
L=1u
W=4u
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
N -220 -330 -220 -370 {lab=VDD}
C {lab_pin.sym} -220 -370 3 1 {name=l9 sig_type=std_logic lab=VDD}
N -180 -300 -140 -300 {lab=pb}
C {lab_pin.sym} -140 -300 0 1 {name=l10 sig_type=std_logic lab=pb}
N -220 -270 -220 -230 {lab=pb}
C {lab_pin.sym} -220 -230 1 1 {name=l11 sig_type=std_logic lab=pb}
N -220 -300 -260 -300 {lab=VDD}
C {lab_pin.sym} -260 -300 0 0 {name=l12 sig_type=std_logic lab=VDD}
C {symbols/pfet_03v3.sym} 150 -300 0 0 {name=Mt
L=1u
W=4u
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
N 170 -330 170 -370 {lab=VDD}
C {lab_pin.sym} 170 -370 3 1 {name=l13 sig_type=std_logic lab=VDD}
N 130 -300 90 -300 {lab=pb}
C {lab_pin.sym} 90 -300 0 0 {name=l14 sig_type=std_logic lab=pb}
N 170 -270 170 -230 {lab=tail}
C {lab_pin.sym} 170 -230 1 1 {name=l15 sig_type=std_logic lab=tail}
N 170 -300 210 -300 {lab=VDD}
C {lab_pin.sym} 210 -300 0 1 {name=l16 sig_type=std_logic lab=VDD}
C {symbols/pfet_03v3.sym} 0 -80 0 0 {name=Mi1
L=1u
W=8u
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
N 20 -110 20 -150 {lab=tail}
C {lab_pin.sym} 20 -150 3 1 {name=l17 sig_type=std_logic lab=tail}
N -20 -80 -60 -80 {lab=VIN}
C {lab_pin.sym} -60 -80 0 0 {name=l18 sig_type=std_logic lab=VIN}
N 20 -50 20 -10 {lab=n1}
C {lab_pin.sym} 20 -10 1 1 {name=l19 sig_type=std_logic lab=n1}
N 20 -80 60 -80 {lab=VDD}
C {lab_pin.sym} 60 -80 0 1 {name=l20 sig_type=std_logic lab=VDD}
C {symbols/pfet_03v3.sym} 350 -80 0 1 {name=Mi2
L=1u
W=8u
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
N 330 -110 330 -150 {lab=tail}
C {lab_pin.sym} 330 -150 3 1 {name=l21 sig_type=std_logic lab=tail}
N 370 -80 410 -80 {lab=VOUT}
C {lab_pin.sym} 410 -80 0 1 {name=l22 sig_type=std_logic lab=VOUT}
N 330 -50 330 -10 {lab=VOUT}
C {lab_pin.sym} 330 -10 1 1 {name=l23 sig_type=std_logic lab=VOUT}
N 330 -80 290 -80 {lab=VDD}
C {lab_pin.sym} 290 -80 0 0 {name=l24 sig_type=std_logic lab=VDD}
C {symbols/nfet_03v3.sym} 0 250 0 0 {name=Mm1
L=1u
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
N 20 220 20 180 {lab=n1}
C {lab_pin.sym} 20 180 3 1 {name=l25 sig_type=std_logic lab=n1}
N -20 250 -60 250 {lab=n1}
C {lab_pin.sym} -60 250 0 0 {name=l26 sig_type=std_logic lab=n1}
N 20 280 20 320 {lab=VSS}
C {lab_pin.sym} 20 320 1 1 {name=l27 sig_type=std_logic lab=VSS}
N 20 250 60 250 {lab=VSS}
C {lab_pin.sym} 60 250 0 1 {name=l28 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} 350 250 0 1 {name=Mm2
L=1u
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
N 330 220 330 180 {lab=VOUT}
C {lab_pin.sym} 330 180 3 1 {name=l29 sig_type=std_logic lab=VOUT}
N 370 250 410 250 {lab=n1}
C {lab_pin.sym} 410 250 0 1 {name=l30 sig_type=std_logic lab=n1}
N 330 280 330 320 {lab=VSS}
C {lab_pin.sym} 330 320 1 1 {name=l31 sig_type=std_logic lab=VSS}
N 330 250 290 250 {lab=VSS}
C {lab_pin.sym} 290 250 0 0 {name=l32 sig_type=std_logic lab=VSS}
C {ipin.sym} -900 -300 0 0 {name=p_VDD lab=VDD}
N -900 -300 -870 -300 {lab=VDD}
C {lab_pin.sym} -870 -300 0 1 {name=l33 sig_type=std_logic lab=VDD}
C {ipin.sym} -900 -260 0 0 {name=p_VIN lab=VIN}
N -900 -260 -870 -260 {lab=VIN}
C {lab_pin.sym} -870 -260 0 1 {name=l34 sig_type=std_logic lab=VIN}
C {ipin.sym} -900 -220 0 0 {name=p_IBIAS lab=IBIAS}
N -900 -220 -870 -220 {lab=IBIAS}
C {lab_pin.sym} -870 -220 0 1 {name=l35 sig_type=std_logic lab=IBIAS}
C {ipin.sym} -900 -180 0 0 {name=p_VSS lab=VSS}
N -900 -180 -870 -180 {lab=VSS}
C {lab_pin.sym} -870 -180 0 1 {name=l36 sig_type=std_logic lab=VSS}
C {opin.sym} 800 -300 0 0 {name=p_VOUT lab=VOUT}
N 770 -300 800 -300 {lab=VOUT}
C {lab_pin.sym} 770 -300 0 0 {name=l37 sig_type=std_logic lab=VOUT}
