v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {Block 4  diffamp  -  switched-capacitor differencing amp (GF180MCU-D)} -400 -700 0 0 0.6 0.6 {layer=4}
T {C1/C2 = 200f/20f ideal here. On Tiny Tapeout GF180 there is no MIM (needs Metal 5): both become metal finger (MOM) caps, values from extraction.} -400 -640 0 0 0.3 0.3 {}
C {symbols/pfet_03v3.sym} 250 -250 0 0 {name=Mdp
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
N 270 -280 270 -320 {lab=VDD}
C {lab_pin.sym} 270 -320 3 1 {name=l1 sig_type=std_logic lab=VDD}
N 230 -250 190 -250 {lab=VDB}
C {lab_pin.sym} 190 -250 0 0 {name=l2 sig_type=std_logic lab=VDB}
N 270 -220 270 -180 {lab=VOUT}
C {lab_pin.sym} 270 -180 1 1 {name=l3 sig_type=std_logic lab=VOUT}
N 270 -250 310 -250 {lab=VDD}
C {lab_pin.sym} 310 -250 0 1 {name=l4 sig_type=std_logic lab=VDD}
C {symbols/nfet_03v3.sym} 250 50 0 0 {name=Mdn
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
N 270 20 270 -20 {lab=VOUT}
C {lab_pin.sym} 270 -20 3 1 {name=l5 sig_type=std_logic lab=VOUT}
N 230 50 190 50 {lab=X}
C {lab_pin.sym} 190 50 0 0 {name=l6 sig_type=std_logic lab=X}
N 270 80 270 120 {lab=VSS}
C {lab_pin.sym} 270 120 1 1 {name=l7 sig_type=std_logic lab=VSS}
N 270 50 310 50 {lab=VSS}
C {lab_pin.sym} 310 50 0 1 {name=l8 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} -100 -250 0 0 {name=Mr
L=0.5u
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
N -80 -280 -80 -320 {lab=X}
C {lab_pin.sym} -80 -320 3 1 {name=l9 sig_type=std_logic lab=X}
N -120 -250 -160 -250 {lab=RST}
C {lab_pin.sym} -160 -250 0 0 {name=l10 sig_type=std_logic lab=RST}
N -80 -220 -80 -180 {lab=VOUT}
C {lab_pin.sym} -80 -180 1 1 {name=l11 sig_type=std_logic lab=VOUT}
N -80 -250 -40 -250 {lab=VSS}
C {lab_pin.sym} -40 -250 0 1 {name=l12 sig_type=std_logic lab=VSS}
C {capa.sym} -350 50 0 0 {name=C1
value=200f m=1}
N -350 20 -350 -20 {lab=VIN}
C {lab_pin.sym} -350 -20 3 1 {name=l13 sig_type=std_logic lab=VIN}
N -350 80 -350 120 {lab=X}
C {lab_pin.sym} -350 120 1 1 {name=l14 sig_type=std_logic lab=X}
C {capa.sym} -100 50 0 0 {name=C2
value=20f m=1}
N -100 20 -100 -20 {lab=X}
C {lab_pin.sym} -100 -20 3 1 {name=l15 sig_type=std_logic lab=X}
N -100 80 -100 120 {lab=VOUT}
C {lab_pin.sym} -100 120 1 1 {name=l16 sig_type=std_logic lab=VOUT}
C {ipin.sym} -700 -300 0 0 {name=p_VDD lab=VDD}
N -700 -300 -670 -300 {lab=VDD}
C {lab_pin.sym} -670 -300 0 1 {name=l17 sig_type=std_logic lab=VDD}
C {ipin.sym} -700 -260 0 0 {name=p_VIN lab=VIN}
N -700 -260 -670 -260 {lab=VIN}
C {lab_pin.sym} -670 -260 0 1 {name=l18 sig_type=std_logic lab=VIN}
C {ipin.sym} -700 -220 0 0 {name=p_VDB lab=VDB}
N -700 -220 -670 -220 {lab=VDB}
C {lab_pin.sym} -670 -220 0 1 {name=l19 sig_type=std_logic lab=VDB}
C {ipin.sym} -700 -180 0 0 {name=p_RST lab=RST}
N -700 -180 -670 -180 {lab=RST}
C {lab_pin.sym} -670 -180 0 1 {name=l20 sig_type=std_logic lab=RST}
C {ipin.sym} -700 -140 0 0 {name=p_VSS lab=VSS}
N -700 -140 -670 -140 {lab=VSS}
C {lab_pin.sym} -670 -140 0 1 {name=l21 sig_type=std_logic lab=VSS}
C {opin.sym} 700 -300 0 0 {name=p_VOUT lab=VOUT}
N 670 -300 700 -300 {lab=VOUT}
C {lab_pin.sym} 670 -300 0 0 {name=l22 sig_type=std_logic lab=VOUT}
