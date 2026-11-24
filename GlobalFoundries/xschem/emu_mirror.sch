v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {emu_mirror  -  block 1 (IPH/100) + Mk1 diode (m=10): one per tile, EMU_SRC is the gate line of all sinks} -400 -700 0 0 0.6 0.6 {layer=4}
C {photo_emul.sym} -300 0 0 0 {name=x1}
N -450 -20 -500 -20 {lab=VDD}
C {lab_pin.sym} -500 -20 0 0 {name=l1 sig_type=std_logic lab=VDD}
N -450 0 -500 0 {lab=IPH}
C {lab_pin.sym} -500 0 0 0 {name=l2 sig_type=std_logic lab=IPH}
N -450 20 -500 20 {lab=VSS}
C {lab_pin.sym} -500 20 0 0 {name=l3 sig_type=std_logic lab=VSS}
N -150 0 -100 0 {lab=EMU_SRC}
C {lab_pin.sym} -100 0 0 1 {name=l4 sig_type=std_logic lab=EMU_SRC}
C {symbols/nfet_03v3.sym} 300 100 0 1 {name=Mk1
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
N 280 70 280 30 {lab=EMU_SRC}
C {lab_pin.sym} 280 30 3 1 {name=l5 sig_type=std_logic lab=EMU_SRC}
N 320 100 360 100 {lab=EMU_SRC}
C {lab_pin.sym} 360 100 0 1 {name=l6 sig_type=std_logic lab=EMU_SRC}
N 280 130 280 170 {lab=VSS}
C {lab_pin.sym} 280 170 1 1 {name=l7 sig_type=std_logic lab=VSS}
N 280 100 240 100 {lab=VSS}
C {lab_pin.sym} 240 100 0 0 {name=l8 sig_type=std_logic lab=VSS}
C {ipin.sym} -800 -300 0 0 {name=p_VDD lab=VDD}
N -800 -300 -770 -300 {lab=VDD}
C {lab_pin.sym} -770 -300 0 1 {name=l9 sig_type=std_logic lab=VDD}
C {ipin.sym} -800 -260 0 0 {name=p_IPH lab=IPH}
N -800 -260 -770 -260 {lab=IPH}
C {lab_pin.sym} -770 -260 0 1 {name=l10 sig_type=std_logic lab=IPH}
C {ipin.sym} -800 -220 0 0 {name=p_VSS lab=VSS}
N -800 -220 -770 -220 {lab=VSS}
C {lab_pin.sym} -770 -220 0 1 {name=l11 sig_type=std_logic lab=VSS}
C {opin.sym} 700 -300 0 0 {name=p_EMU_SRC lab=EMU_SRC}
N 670 -300 700 -300 {lab=EMU_SRC}
C {lab_pin.sym} 670 -300 0 0 {name=l12 sig_type=std_logic lab=EMU_SRC}
