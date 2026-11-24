v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {Block 5  cmp_onoff  -  ON / OFF comparators (GF180MCU-D)} -400 -700 0 0 0.6 0.6 {layer=4}
T {Changed vs SKY130: OFF side is now NMOS input + PMOS threshold load (like ON). A PMOS input would trip at VDD-|Vgs| ~2.4 V, far above the 0.76 V park point at 3.3 V.} -400 -640 0 0 0.3 0.3 {}
T {ON  -> HIGH when VDIFF falls below its trip (brighter).   OFF -> LOW when VDIFF rises above its trip (darker).} -400 -600 0 0 0.3 0.3 {}
C {symbols/pfet_03v3.sym} -150 -250 0 0 {name=Mpon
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
N -130 -280 -130 -320 {lab=VDD}
C {lab_pin.sym} -130 -320 3 1 {name=l1 sig_type=std_logic lab=VDD}
N -170 -250 -210 -250 {lab=VON}
C {lab_pin.sym} -210 -250 0 0 {name=l2 sig_type=std_logic lab=VON}
N -130 -220 -130 -180 {lab=ON}
C {lab_pin.sym} -130 -180 1 1 {name=l3 sig_type=std_logic lab=ON}
N -130 -250 -90 -250 {lab=VDD}
C {lab_pin.sym} -90 -250 0 1 {name=l4 sig_type=std_logic lab=VDD}
C {symbols/nfet_03v3.sym} -150 50 0 0 {name=Mon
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
N -130 20 -130 -20 {lab=ON}
C {lab_pin.sym} -130 -20 3 1 {name=l5 sig_type=std_logic lab=ON}
N -170 50 -210 50 {lab=VDIFF}
C {lab_pin.sym} -210 50 0 0 {name=l6 sig_type=std_logic lab=VDIFF}
N -130 80 -130 120 {lab=VSS}
C {lab_pin.sym} -130 120 1 1 {name=l7 sig_type=std_logic lab=VSS}
N -130 50 -90 50 {lab=VSS}
C {lab_pin.sym} -90 50 0 1 {name=l8 sig_type=std_logic lab=VSS}
C {symbols/pfet_03v3.sym} 300 -250 0 0 {name=Mpoff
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
N 320 -280 320 -320 {lab=VDD}
C {lab_pin.sym} 320 -320 3 1 {name=l9 sig_type=std_logic lab=VDD}
N 280 -250 240 -250 {lab=VOFF}
C {lab_pin.sym} 240 -250 0 0 {name=l10 sig_type=std_logic lab=VOFF}
N 320 -220 320 -180 {lab=OFF}
C {lab_pin.sym} 320 -180 1 1 {name=l11 sig_type=std_logic lab=OFF}
N 320 -250 360 -250 {lab=VDD}
C {lab_pin.sym} 360 -250 0 1 {name=l12 sig_type=std_logic lab=VDD}
C {symbols/nfet_03v3.sym} 300 50 0 0 {name=Moff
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
N 320 20 320 -20 {lab=OFF}
C {lab_pin.sym} 320 -20 3 1 {name=l13 sig_type=std_logic lab=OFF}
N 280 50 240 50 {lab=VDIFF}
C {lab_pin.sym} 240 50 0 0 {name=l14 sig_type=std_logic lab=VDIFF}
N 320 80 320 120 {lab=VSS}
C {lab_pin.sym} 320 120 1 1 {name=l15 sig_type=std_logic lab=VSS}
N 320 50 360 50 {lab=VSS}
C {lab_pin.sym} 360 50 0 1 {name=l16 sig_type=std_logic lab=VSS}
C {ipin.sym} -700 -300 0 0 {name=p_VDD lab=VDD}
N -700 -300 -670 -300 {lab=VDD}
C {lab_pin.sym} -670 -300 0 1 {name=l17 sig_type=std_logic lab=VDD}
C {ipin.sym} -700 -260 0 0 {name=p_VDIFF lab=VDIFF}
N -700 -260 -670 -260 {lab=VDIFF}
C {lab_pin.sym} -670 -260 0 1 {name=l18 sig_type=std_logic lab=VDIFF}
C {ipin.sym} -700 -220 0 0 {name=p_VON lab=VON}
N -700 -220 -670 -220 {lab=VON}
C {lab_pin.sym} -670 -220 0 1 {name=l19 sig_type=std_logic lab=VON}
C {ipin.sym} -700 -180 0 0 {name=p_VOFF lab=VOFF}
N -700 -180 -670 -180 {lab=VOFF}
C {lab_pin.sym} -670 -180 0 1 {name=l20 sig_type=std_logic lab=VOFF}
C {ipin.sym} -700 -140 0 0 {name=p_VSS lab=VSS}
N -700 -140 -670 -140 {lab=VSS}
C {lab_pin.sym} -670 -140 0 1 {name=l21 sig_type=std_logic lab=VSS}
C {opin.sym} 700 -300 0 0 {name=p_ON lab=ON}
N 670 -300 700 -300 {lab=ON}
C {lab_pin.sym} 670 -300 0 0 {name=l22 sig_type=std_logic lab=ON}
C {opin.sym} 700 -260 0 0 {name=p_OFF lab=OFF}
N 670 -260 700 -260 {lab=OFF}
C {lab_pin.sym} 670 -260 0 0 {name=l23 sig_type=std_logic lab=OFF}
