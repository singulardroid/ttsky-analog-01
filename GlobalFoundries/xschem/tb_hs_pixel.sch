v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {tb_hs_pixel  -  pixel C: +50 % step at 400 us, -33 % at 600 us, 1 nA; board ack = RST 1 us after each event} -400 -700 0 0 0.6 0.6 {layer=4}
C {hs_pixel.sym} 0 0 0 0 {name=x1}
N -150 -130 -200 -130 {lab=VDD}
C {lab_pin.sym} -200 -130 0 0 {name=l1 sig_type=std_logic lab=VDD}
N -150 -110 -200 -110 {lab=pd}
C {lab_pin.sym} -200 -110 0 0 {name=l2 sig_type=std_logic lab=pd}
N -150 -90 -200 -90 {lab=vpr}
C {lab_pin.sym} -200 -90 0 0 {name=l3 sig_type=std_logic lab=vpr}
N -150 -70 -200 -70 {lab=VDB}
C {lab_pin.sym} -200 -70 0 0 {name=l4 sig_type=std_logic lab=VDB}
N -150 -50 -200 -50 {lab=von}
C {lab_pin.sym} -200 -50 0 0 {name=l5 sig_type=std_logic lab=von}
N -150 -30 -200 -30 {lab=voff}
C {lab_pin.sym} -200 -30 0 0 {name=l6 sig_type=std_logic lab=voff}
N -150 -10 -200 -10 {lab=IB_SF}
C {lab_pin.sym} -200 -10 0 0 {name=l7 sig_type=std_logic lab=IB_SF}
N -150 10 -200 10 {lab=rst}
C {lab_pin.sym} -200 10 0 0 {name=l8 sig_type=std_logic lab=rst}
N -150 30 -200 30 {lab=az}
C {lab_pin.sym} -200 30 0 0 {name=l9 sig_type=std_logic lab=az}
N -150 50 -200 50 {lab=even}
C {lab_pin.sym} -200 50 0 0 {name=l10 sig_type=std_logic lab=even}
N -150 70 -200 70 {lab=rstb}
C {lab_pin.sym} -200 70 0 0 {name=l11 sig_type=std_logic lab=rstb}
N -150 90 -200 90 {lab=txb}
C {lab_pin.sym} -200 90 0 0 {name=l12 sig_type=std_logic lab=txb}
N -150 110 -200 110 {lab=0}
C {lab_pin.sym} -200 110 0 0 {name=l13 sig_type=std_logic lab=0}
N -150 130 -200 130 {lab=0}
C {lab_pin.sym} -200 130 0 0 {name=l14 sig_type=std_logic lab=0}
N 150 -50 200 -50 {lab=on}
C {lab_pin.sym} 200 -50 0 1 {name=l15 sig_type=std_logic lab=on}
N 150 -30 200 -30 {lab=off}
C {lab_pin.sym} 200 -30 0 1 {name=l16 sig_type=std_logic lab=off}
N 150 -10 200 -10 {lab=vlog}
C {lab_pin.sym} 200 -10 0 1 {name=l17 sig_type=std_logic lab=vlog}
N 150 10 200 10 {lab=vsf}
C {lab_pin.sym} 200 10 0 1 {name=l18 sig_type=std_logic lab=vsf}
N 150 30 200 30 {lab=vdiff}
C {lab_pin.sym} 200 30 0 1 {name=l19 sig_type=std_logic lab=vdiff}
N 150 50 200 50 {lab=col}
C {lab_pin.sym} 200 50 0 1 {name=l20 sig_type=std_logic lab=col}
C {biasgen.sym} -900 300 0 0 {name=xbg}
N -1050 280 -1100 280 {lab=VDD}
C {lab_pin.sym} -1100 280 0 0 {name=l21 sig_type=std_logic lab=VDD}
N -1050 300 -1100 300 {lab=ibias}
C {lab_pin.sym} -1100 300 0 0 {name=l22 sig_type=std_logic lab=ibias}
N -1050 320 -1100 320 {lab=0}
C {lab_pin.sym} -1100 320 0 0 {name=l23 sig_type=std_logic lab=0}
N -750 280 -700 280 {lab=VDB}
C {lab_pin.sym} -700 280 0 1 {name=l24 sig_type=std_logic lab=VDB}
N -750 300 -700 300 {lab=IB_SF}
C {lab_pin.sym} -700 300 0 1 {name=l25 sig_type=std_logic lab=IB_SF}
N -750 320 -700 320 {lab=IB_BUF}
C {lab_pin.sym} -700 320 0 1 {name=l26 sig_type=std_logic lab=IB_BUF}
C {symbols/nfet_03v3.sym} -400 350 0 0 {name=Mdum
L=1u
W=2u
nf=1
m=27
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=nfet_03v3
spiceprefix=X}
N -380 320 -380 280 {lab=IB_SF}
C {lab_pin.sym} -380 280 3 1 {name=l27 sig_type=std_logic lab=IB_SF}
N -420 350 -460 350 {lab=IB_SF}
C {lab_pin.sym} -460 350 0 0 {name=l28 sig_type=std_logic lab=IB_SF}
N -380 380 -380 420 {lab=0}
C {lab_pin.sym} -380 420 1 1 {name=l29 sig_type=std_logic lab=0}
N -380 350 -340 350 {lab=0}
C {lab_pin.sym} -340 350 0 1 {name=l30 sig_type=std_logic lab=0}
T {Mdum = the other 27 pixels' SF diodes on IB_SF (biasgen Mpsf m=28)} -500 480 0 0 0.3 0.3 {}
C {symbols/nfet_03v3.sym} -150 350 0 0 {name=Mbufl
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
N -130 320 -130 280 {lab=IB_BUF}
C {lab_pin.sym} -130 280 3 1 {name=l31 sig_type=std_logic lab=IB_BUF}
N -170 350 -210 350 {lab=IB_BUF}
C {lab_pin.sym} -210 350 0 0 {name=l32 sig_type=std_logic lab=IB_BUF}
N -130 380 -130 420 {lab=0}
C {lab_pin.sym} -130 420 1 1 {name=l33 sig_type=std_logic lab=0}
N -130 350 -90 350 {lab=0}
C {lab_pin.sym} -90 350 0 1 {name=l34 sig_type=std_logic lab=0}
C {vsource.sym} -1500 -400 0 0 {name=V1
value=3.3 savecurrent=false}
N -1500 -430 -1500 -470 {lab=VDD}
C {lab_pin.sym} -1500 -470 3 1 {name=l35 sig_type=std_logic lab=VDD}
N -1500 -370 -1500 -330 {lab=0}
C {lab_pin.sym} -1500 -330 1 1 {name=l36 sig_type=std_logic lab=0}
C {gnd.sym} -1500 -340 0 0 {name=l0 lab=0}
C {vsource.sym} -1370 -400 0 0 {name=Vpr
value=2.7}
N -1370 -430 -1370 -470 {lab=vpr}
C {lab_pin.sym} -1370 -470 3 1 {name=l37 sig_type=std_logic lab=vpr}
N -1370 -370 -1370 -330 {lab=0}
C {lab_pin.sym} -1370 -330 1 1 {name=l38 sig_type=std_logic lab=0}
C {gnd.sym} -1370 -340 0 0 {name=l0 lab=0}
C {vsource.sym} -1240 -400 0 0 {name=Von
value=0.32}
N -1240 -430 -1240 -470 {lab=von}
C {lab_pin.sym} -1240 -470 3 1 {name=l39 sig_type=std_logic lab=von}
N -1240 -370 -1240 -330 {lab=0}
C {lab_pin.sym} -1240 -330 1 1 {name=l40 sig_type=std_logic lab=0}
C {gnd.sym} -1240 -340 0 0 {name=l0 lab=0}
C {vsource.sym} -1110 -400 0 0 {name=Voff
value=0.5}
N -1110 -430 -1110 -470 {lab=voff}
C {lab_pin.sym} -1110 -470 3 1 {name=l41 sig_type=std_logic lab=voff}
N -1110 -370 -1110 -330 {lab=0}
C {lab_pin.sym} -1110 -330 1 1 {name=l42 sig_type=std_logic lab=0}
C {gnd.sym} -1110 -340 0 0 {name=l0 lab=0}
C {vsource.sym} -980 -400 0 0 {name=Vrstb
value=0}
N -980 -430 -980 -470 {lab=rstb}
C {lab_pin.sym} -980 -470 3 1 {name=l43 sig_type=std_logic lab=rstb}
N -980 -370 -980 -330 {lab=0}
C {lab_pin.sym} -980 -330 1 1 {name=l44 sig_type=std_logic lab=0}
C {gnd.sym} -980 -340 0 0 {name=l0 lab=0}
C {vsource.sym} -850 -400 0 0 {name=Vtxb
value=0}
N -850 -430 -850 -470 {lab=txb}
C {lab_pin.sym} -850 -470 3 1 {name=l45 sig_type=std_logic lab=txb}
N -850 -370 -850 -330 {lab=0}
C {lab_pin.sym} -850 -330 1 1 {name=l46 sig_type=std_logic lab=0}
C {gnd.sym} -850 -340 0 0 {name=l0 lab=0}
C {isource.sym} -1500 -150 0 0 {name=Ibias
value=1u}
N -1500 -180 -1500 -220 {lab=0}
C {lab_pin.sym} -1500 -220 3 1 {name=l47 sig_type=std_logic lab=0}
N -1500 -120 -1500 -80 {lab=ibias}
C {lab_pin.sym} -1500 -80 1 1 {name=l48 sig_type=std_logic lab=ibias}
C {isource.sym} 500 300 0 0 {name=Ilight
value="pwl(0 1n 400u 1n 401u 1.5n 600u 1.5n 601u 1n 800u 1n)"}
N 500 270 500 230 {lab=pd}
C {lab_pin.sym} 500 230 3 1 {name=l49 sig_type=std_logic lab=pd}
N 500 330 500 370 {lab=0}
C {lab_pin.sym} 500 370 1 1 {name=l50 sig_type=std_logic lab=0}
C {code_shown.sym} -1500 100 0 0 {name=ACK only_toplevel=false
value="* behavioural board acknowledge: an ON/OFF edge -> RST pulse (~1 us) after a monostable; RST held high for t < 400 us
Vinit init 0 PWL(0 3.3 400u 3.3 400.01u 0)
Bev ev 0 V = 1.65 * (1 + tanh((max(v(on), v(off)) - 1.65) / 0.04))
Bchg cap 0 I = -(3.3 - v(cap)) * 5e-2 * (1 + tanh((v(ev) - 1.65) / 0.1))
Ccap cap 0 1p
Rdis cap 0 1.443meg
Brst rst 0 V = 1.65 * (1 + tanh((max(v(cap), v(init)) - 1.65) / 0.1))
* pixel C: AZ follows RST and releases 3 us later; EVEN low from RST until 2 us after AZ
Bchg2 cap2 0 I = -(3.3 - v(cap2)) * 5e-2 * (1 + tanh((v(rst) - 1.65) / 0.1))
Ccap2 cap2 0 1p
Rdis2 cap2 0 4.329meg
Baz az 0 V = 1.65 * (1 + tanh((v(cap2) - 1.65) / 0.1))
Bchg3 cap3 0 I = -(3.3 - v(cap3)) * 5e-2 * (1 + tanh((max(v(az), v(rst)) - 1.65) / 0.1))
Ccap3 cap3 0 1p
Rdis3 cap3 0 2.886meg
Beven even 0 V = 1.65 * (1 - tanh((v(cap3) - 1.65) / 0.1))
.ic v(cap)=0 v(cap2)=3.3 v(cap3)=3.3"}
T {All transients with uic: the operating point of pixel + behavioural ack does not converge at ss / -40 C, and the 400 us RST hold covers the start-up from zero.} -1500 650 0 0 0.3 0.3 {}
C {code_shown.sym} -650 500 0 0 {name=MODELS only_toplevel=false
format="tcleval( @value )"
value="
.option klu
.include $::180MCU_MODELS/design.ngspice
.lib $::180MCU_MODELS/sm141064.ngspice typical
.lib $::180MCU_MODELS/sm141064.ngspice diode_typical
.lib $::180MCU_MODELS/sm141064.ngspice moscap_typical
"}
C {code_shown.sym} 900 -650 0 0 {name=CONTROL only_toplevel=false
value="
.control
save all
tran 0.1u 800u uic
plot v(vlog) title 'VLOG: +50 % at 400 us, -33 % at 600 us'
plot v(vdiff) v(rst)/10 title 'VDIFF and RST/10'
plot v(on) v(off)+4 title 'ON / OFF (OFF shifted +4 V)'
meas tran t_on when v(on)=1.65 rise=1 from=401u to=600u
meas tran t_off when v(off)=1.65 rise=1 from=601u to=800u
let lat_on = t_on - 400u
let lat_off = t_off - 600u
print lat_on lat_off
meas tran vdb find v(VDB) at=390u
meas tran vdiff_park find v(vdiff) at=390u
write tb_hs_pixel.raw
.endc
"}
