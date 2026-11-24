v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {biasgen  -  bias currents from one master current: IBIAS = 1 uA INTO ua[2]} -400 -700 0 0 0.6 0.6 {layer=4}
T {Mb0 diode (m=2, 0.5 uA/unit).  Mn1 -> Mpdb diode (= diffamp load 2/2) -> VDB for 0.5 uA per pixel.} -400 -640 0 0 0.3 0.3 {}
T {Mn2 (1 uA) -> Mpb diode m=10 (0.1 uA/unit) -> Mpsf m=28 = 2.8 uA into the 27 pixel SF diodes (IB_SF, ~0.1 uA each; was m=4 for the 4-pixel tile), Mpbuf W=20 m=10 = 10 uA into obuf (IB_BUF).} -400 -600 0 0 0.3 0.3 {}
T {VPR, VON, VOFF come from pins ua[5], ua[3], ua[4] so they can be trimmed per chip and per corner.} -400 -560 0 0 0.3 0.3 {}
C {symbols/nfet_03v3.sym} -500 150 0 1 {name=Mb0
L=1u
W=2u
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
N -520 120 -520 80 {lab=IBIAS}
C {lab_pin.sym} -520 80 3 1 {name=l1 sig_type=std_logic lab=IBIAS}
N -480 150 -440 150 {lab=IBIAS}
C {lab_pin.sym} -440 150 0 1 {name=l2 sig_type=std_logic lab=IBIAS}
N -520 180 -520 220 {lab=VSS}
C {lab_pin.sym} -520 220 1 1 {name=l3 sig_type=std_logic lab=VSS}
N -520 150 -560 150 {lab=VSS}
C {lab_pin.sym} -560 150 0 0 {name=l4 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} -150 150 0 0 {name=Mn1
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
N -130 120 -130 80 {lab=VDB}
C {lab_pin.sym} -130 80 3 1 {name=l5 sig_type=std_logic lab=VDB}
N -170 150 -210 150 {lab=IBIAS}
C {lab_pin.sym} -210 150 0 0 {name=l6 sig_type=std_logic lab=IBIAS}
N -130 180 -130 220 {lab=VSS}
C {lab_pin.sym} -130 220 1 1 {name=l7 sig_type=std_logic lab=VSS}
N -130 150 -90 150 {lab=VSS}
C {lab_pin.sym} -90 150 0 1 {name=l8 sig_type=std_logic lab=VSS}
C {symbols/pfet_03v3.sym} -150 -250 0 1 {name=Mpdb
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
N -170 -280 -170 -320 {lab=VDD}
C {lab_pin.sym} -170 -320 3 1 {name=l9 sig_type=std_logic lab=VDD}
N -130 -250 -90 -250 {lab=VDB}
C {lab_pin.sym} -90 -250 0 1 {name=l10 sig_type=std_logic lab=VDB}
N -170 -220 -170 -180 {lab=VDB}
C {lab_pin.sym} -170 -180 1 1 {name=l11 sig_type=std_logic lab=VDB}
N -170 -250 -210 -250 {lab=VDD}
C {lab_pin.sym} -210 -250 0 0 {name=l12 sig_type=std_logic lab=VDD}
C {symbols/nfet_03v3.sym} 250 150 0 0 {name=Mn2
L=1u
W=2u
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
N 270 120 270 80 {lab=pb}
C {lab_pin.sym} 270 80 3 1 {name=l13 sig_type=std_logic lab=pb}
N 230 150 190 150 {lab=IBIAS}
C {lab_pin.sym} 190 150 0 0 {name=l14 sig_type=std_logic lab=IBIAS}
N 270 180 270 220 {lab=VSS}
C {lab_pin.sym} 270 220 1 1 {name=l15 sig_type=std_logic lab=VSS}
N 270 150 310 150 {lab=VSS}
C {lab_pin.sym} 310 150 0 1 {name=l16 sig_type=std_logic lab=VSS}
C {symbols/pfet_03v3.sym} 250 -250 0 1 {name=Mpb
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
N 230 -280 230 -320 {lab=VDD}
C {lab_pin.sym} 230 -320 3 1 {name=l17 sig_type=std_logic lab=VDD}
N 270 -250 310 -250 {lab=pb}
C {lab_pin.sym} 310 -250 0 1 {name=l18 sig_type=std_logic lab=pb}
N 230 -220 230 -180 {lab=pb}
C {lab_pin.sym} 230 -180 1 1 {name=l19 sig_type=std_logic lab=pb}
N 230 -250 190 -250 {lab=VDD}
C {lab_pin.sym} 190 -250 0 0 {name=l20 sig_type=std_logic lab=VDD}
C {symbols/pfet_03v3.sym} 600 -250 0 0 {name=Mpsf
L=1u
W=2u
nf=1
m=28
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=pfet_03v3
spiceprefix=X}
N 620 -280 620 -320 {lab=VDD}
C {lab_pin.sym} 620 -320 3 1 {name=l21 sig_type=std_logic lab=VDD}
N 580 -250 540 -250 {lab=pb}
C {lab_pin.sym} 540 -250 0 0 {name=l22 sig_type=std_logic lab=pb}
N 620 -220 620 -180 {lab=IB_SF}
C {lab_pin.sym} 620 -180 1 1 {name=l23 sig_type=std_logic lab=IB_SF}
N 620 -250 660 -250 {lab=VDD}
C {lab_pin.sym} 660 -250 0 1 {name=l24 sig_type=std_logic lab=VDD}
C {symbols/pfet_03v3.sym} 950 -250 0 0 {name=Mpbuf
L=1u
W=20u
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
N 970 -280 970 -320 {lab=VDD}
C {lab_pin.sym} 970 -320 3 1 {name=l25 sig_type=std_logic lab=VDD}
N 930 -250 890 -250 {lab=pb}
C {lab_pin.sym} 890 -250 0 0 {name=l26 sig_type=std_logic lab=pb}
N 970 -220 970 -180 {lab=IB_BUF}
C {lab_pin.sym} 970 -180 1 1 {name=l27 sig_type=std_logic lab=IB_BUF}
N 970 -250 1010 -250 {lab=VDD}
C {lab_pin.sym} 1010 -250 0 1 {name=l28 sig_type=std_logic lab=VDD}
C {ipin.sym} -1000 -350 0 0 {name=p_VDD lab=VDD}
N -1000 -350 -970 -350 {lab=VDD}
C {lab_pin.sym} -970 -350 0 1 {name=l29 sig_type=std_logic lab=VDD}
C {ipin.sym} -1000 -310 0 0 {name=p_IBIAS lab=IBIAS}
N -1000 -310 -970 -310 {lab=IBIAS}
C {lab_pin.sym} -970 -310 0 1 {name=l30 sig_type=std_logic lab=IBIAS}
C {ipin.sym} -1000 -270 0 0 {name=p_VSS lab=VSS}
N -1000 -270 -970 -270 {lab=VSS}
C {lab_pin.sym} -970 -270 0 1 {name=l31 sig_type=std_logic lab=VSS}
C {opin.sym} 1500 -350 0 0 {name=p_VDB lab=VDB}
N 1470 -350 1500 -350 {lab=VDB}
C {lab_pin.sym} 1470 -350 0 0 {name=l32 sig_type=std_logic lab=VDB}
C {opin.sym} 1500 -310 0 0 {name=p_IB_SF lab=IB_SF}
N 1470 -310 1500 -310 {lab=IB_SF}
C {lab_pin.sym} 1470 -310 0 0 {name=l33 sig_type=std_logic lab=IB_SF}
C {opin.sym} 1500 -270 0 0 {name=p_IB_BUF lab=IB_BUF}
N 1470 -270 1500 -270 {lab=IB_BUF}
C {lab_pin.sym} 1470 -270 0 0 {name=l34 sig_type=std_logic lab=IB_BUF}
