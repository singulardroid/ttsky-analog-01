v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {emu_sink  -  per-pixel emulator sink: Mk2 (m=2, IPH/500) behind Men (EMU_EN), Mks (IPH/1000) with source switch Msw (STEP = +50 %)} -400 -700 0 0 0.6 0.6 {layer=4}
C {symbols/nfet_03v3.sym} -300 100 0 0 {name=Mk2
L=1u
W=1u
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
N -280 70 -280 30 {lab=e}
C {lab_pin.sym} -280 30 3 1 {name=l1 sig_type=std_logic lab=e}
N -320 100 -360 100 {lab=EMU_SRC}
C {lab_pin.sym} -360 100 0 0 {name=l2 sig_type=std_logic lab=EMU_SRC}
N -280 130 -280 170 {lab=VSS}
C {lab_pin.sym} -280 170 1 1 {name=l3 sig_type=std_logic lab=VSS}
N -280 100 -240 100 {lab=VSS}
C {lab_pin.sym} -240 100 0 1 {name=l4 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} -300 -150 0 0 {name=Men
L=0.5u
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
N -280 -180 -280 -220 {lab=PD}
C {lab_pin.sym} -280 -220 3 1 {name=l5 sig_type=std_logic lab=PD}
N -320 -150 -360 -150 {lab=EMU_EN}
C {lab_pin.sym} -360 -150 0 0 {name=l6 sig_type=std_logic lab=EMU_EN}
N -280 -120 -280 -80 {lab=e}
C {lab_pin.sym} -280 -80 1 1 {name=l7 sig_type=std_logic lab=e}
N -280 -150 -240 -150 {lab=VSS}
C {lab_pin.sym} -240 -150 0 1 {name=l8 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} 100 100 0 0 {name=Mks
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
N 120 70 120 30 {lab=PD}
C {lab_pin.sym} 120 30 3 1 {name=l9 sig_type=std_logic lab=PD}
N 80 100 40 100 {lab=EMU_SRC}
C {lab_pin.sym} 40 100 0 0 {name=l10 sig_type=std_logic lab=EMU_SRC}
N 120 130 120 170 {lab=ss}
C {lab_pin.sym} 120 170 1 1 {name=l11 sig_type=std_logic lab=ss}
N 120 100 160 100 {lab=VSS}
C {lab_pin.sym} 160 100 0 1 {name=l12 sig_type=std_logic lab=VSS}
C {symbols/nfet_03v3.sym} 100 400 0 0 {name=Msw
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
model=nfet_03v3
spiceprefix=X}
N 120 370 120 330 {lab=ss}
C {lab_pin.sym} 120 330 3 1 {name=l13 sig_type=std_logic lab=ss}
N 80 400 40 400 {lab=STEP}
C {lab_pin.sym} 40 400 0 0 {name=l14 sig_type=std_logic lab=STEP}
N 120 430 120 470 {lab=VSS}
C {lab_pin.sym} 120 470 1 1 {name=l15 sig_type=std_logic lab=VSS}
N 120 400 160 400 {lab=VSS}
C {lab_pin.sym} 160 400 0 1 {name=l16 sig_type=std_logic lab=VSS}
C {iopin.sym} -800 -300 0 0 {name=p_PD lab=PD}
N -800 -300 -770 -300 {lab=PD}
C {lab_pin.sym} -770 -300 0 1 {name=l17 sig_type=std_logic lab=PD}
C {ipin.sym} -800 -260 0 0 {name=p_EMU_SRC lab=EMU_SRC}
N -800 -260 -770 -260 {lab=EMU_SRC}
C {lab_pin.sym} -770 -260 0 1 {name=l18 sig_type=std_logic lab=EMU_SRC}
C {ipin.sym} -800 -220 0 0 {name=p_EMU_EN lab=EMU_EN}
N -800 -220 -770 -220 {lab=EMU_EN}
C {lab_pin.sym} -770 -220 0 1 {name=l19 sig_type=std_logic lab=EMU_EN}
C {ipin.sym} -800 -180 0 0 {name=p_STEP lab=STEP}
N -800 -180 -770 -180 {lab=STEP}
C {lab_pin.sym} -770 -180 0 1 {name=l20 sig_type=std_logic lab=STEP}
C {ipin.sym} -800 -140 0 0 {name=p_VSS lab=VSS}
N -800 -140 -770 -140 {lab=VSS}
C {lab_pin.sym} -770 -140 0 1 {name=l21 sig_type=std_logic lab=VSS}
