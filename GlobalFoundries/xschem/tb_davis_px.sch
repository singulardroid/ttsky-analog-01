v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {tb_davis_px  -  schematic 6 testbench: emulator events, real-photodiode events, APS frame} -400 -700 0 0 0.6 0.6 {layer=4}
C {davis_px.sym} 0 0 0 0 {name=x1}
N -150 -150 -200 -150 {lab=VDD}
C {lab_pin.sym} -200 -150 0 0 {name=l1 sig_type=std_logic lab=VDD}
N -150 -130 -200 -130 {lab=iph}
C {lab_pin.sym} -200 -130 0 0 {name=l2 sig_type=std_logic lab=iph}
N -150 -110 -200 -110 {lab=emu_en}
C {lab_pin.sym} -200 -110 0 0 {name=l3 sig_type=std_logic lab=emu_en}
N -150 -90 -200 -90 {lab=vpr}
C {lab_pin.sym} -200 -90 0 0 {name=l4 sig_type=std_logic lab=vpr}
N -150 -70 -200 -70 {lab=vdb}
C {lab_pin.sym} -200 -70 0 0 {name=l5 sig_type=std_logic lab=vdb}
N -150 -50 -200 -50 {lab=von}
C {lab_pin.sym} -200 -50 0 0 {name=l6 sig_type=std_logic lab=von}
N -150 -30 -200 -30 {lab=voff}
C {lab_pin.sym} -200 -30 0 0 {name=l7 sig_type=std_logic lab=voff}
N -150 -10 -200 -10 {lab=ib_sf}
C {lab_pin.sym} -200 -10 0 0 {name=l8 sig_type=std_logic lab=ib_sf}
N -150 10 -200 10 {lab=ib_buf}
C {lab_pin.sym} -200 10 0 0 {name=l9 sig_type=std_logic lab=ib_buf}
N -150 30 -200 30 {lab=rst}
C {lab_pin.sym} -200 30 0 0 {name=l10 sig_type=std_logic lab=rst}
N -150 50 -200 50 {lab=rst_b}
C {lab_pin.sym} -200 50 0 0 {name=l11 sig_type=std_logic lab=rst_b}
N -150 70 -200 70 {lab=tx_b}
C {lab_pin.sym} -200 70 0 0 {name=l12 sig_type=std_logic lab=tx_b}
N -150 90 -200 90 {lab=sel}
C {lab_pin.sym} -200 90 0 0 {name=l13 sig_type=std_logic lab=sel}
N -150 110 -200 110 {lab=s0}
C {lab_pin.sym} -200 110 0 0 {name=l14 sig_type=std_logic lab=s0}
N -150 130 -200 130 {lab=s1}
C {lab_pin.sym} -200 130 0 0 {name=l15 sig_type=std_logic lab=s1}
N -150 150 -200 150 {lab=0}
C {lab_pin.sym} -200 150 0 0 {name=l16 sig_type=std_logic lab=0}
N 150 -30 200 -30 {lab=on}
C {lab_pin.sym} 200 -30 0 1 {name=l17 sig_type=std_logic lab=on}
N 150 -10 200 -10 {lab=off}
C {lab_pin.sym} 200 -10 0 1 {name=l18 sig_type=std_logic lab=off}
N 150 10 200 10 {lab=amon}
C {lab_pin.sym} 200 10 0 1 {name=l19 sig_type=std_logic lab=amon}
N 150 30 200 30 {lab=pd}
C {lab_pin.sym} 200 30 0 1 {name=l20 sig_type=std_logic lab=pd}
C {vsource.sym} -1300 -500 0 0 {name=V1
value=3.3 savecurrent=false}
N -1300 -530 -1300 -570 {lab=VDD}
C {lab_pin.sym} -1300 -570 3 1 {name=l21 sig_type=std_logic lab=VDD}
N -1300 -470 -1300 -430 {lab=0}
C {lab_pin.sym} -1300 -430 1 1 {name=l22 sig_type=std_logic lab=0}
C {gnd.sym} -1300 -440 0 0 {name=l0 lab=0}
C {vsource.sym} -1190 -500 0 0 {name=Vemu
value=3.3}
N -1190 -530 -1190 -570 {lab=emu_en}
C {lab_pin.sym} -1190 -570 3 1 {name=l23 sig_type=std_logic lab=emu_en}
N -1190 -470 -1190 -430 {lab=0}
C {lab_pin.sym} -1190 -430 1 1 {name=l24 sig_type=std_logic lab=0}
C {gnd.sym} -1190 -440 0 0 {name=l0 lab=0}
C {vsource.sym} -1080 -500 0 0 {name=Vpr
value=2.7}
N -1080 -530 -1080 -570 {lab=vpr}
C {lab_pin.sym} -1080 -570 3 1 {name=l25 sig_type=std_logic lab=vpr}
N -1080 -470 -1080 -430 {lab=0}
C {lab_pin.sym} -1080 -430 1 1 {name=l26 sig_type=std_logic lab=0}
C {gnd.sym} -1080 -440 0 0 {name=l0 lab=0}
C {vsource.sym} -970 -500 0 0 {name=Vdb
value=2.35}
N -970 -530 -970 -570 {lab=vdb}
C {lab_pin.sym} -970 -570 3 1 {name=l27 sig_type=std_logic lab=vdb}
N -970 -470 -970 -430 {lab=0}
C {lab_pin.sym} -970 -430 1 1 {name=l28 sig_type=std_logic lab=0}
C {gnd.sym} -970 -440 0 0 {name=l0 lab=0}
C {vsource.sym} -860 -500 0 0 {name=Von
value=2.5}
N -860 -530 -860 -570 {lab=von}
C {lab_pin.sym} -860 -570 3 1 {name=l29 sig_type=std_logic lab=von}
N -860 -470 -860 -430 {lab=0}
C {lab_pin.sym} -860 -430 1 1 {name=l30 sig_type=std_logic lab=0}
C {gnd.sym} -860 -440 0 0 {name=l0 lab=0}
C {vsource.sym} -750 -500 0 0 {name=Voff
value=2.25}
N -750 -530 -750 -570 {lab=voff}
C {lab_pin.sym} -750 -570 3 1 {name=l31 sig_type=std_logic lab=voff}
N -750 -470 -750 -430 {lab=0}
C {lab_pin.sym} -750 -430 1 1 {name=l32 sig_type=std_logic lab=0}
C {gnd.sym} -750 -440 0 0 {name=l0 lab=0}
C {vsource.sym} -1300 -200 0 0 {name=Vrst
value="pulse(0 3.3 0 10n 10n 2u 100u)"}
N -1300 -230 -1300 -270 {lab=rst}
C {lab_pin.sym} -1300 -270 3 1 {name=l33 sig_type=std_logic lab=rst}
N -1300 -170 -1300 -130 {lab=0}
C {lab_pin.sym} -1300 -130 1 1 {name=l34 sig_type=std_logic lab=0}
C {gnd.sym} -1300 -140 0 0 {name=l0 lab=0}
C {vsource.sym} -1190 -200 0 0 {name=Vrstb
value="pwl(0 0 20u 0 20.01u 0)"}
N -1190 -230 -1190 -270 {lab=rst_b}
C {lab_pin.sym} -1190 -270 3 1 {name=l35 sig_type=std_logic lab=rst_b}
N -1190 -170 -1190 -130 {lab=0}
C {lab_pin.sym} -1190 -130 1 1 {name=l36 sig_type=std_logic lab=0}
C {gnd.sym} -1190 -140 0 0 {name=l0 lab=0}
C {vsource.sym} -1080 -200 0 0 {name=Vtxb
value="pwl(0 0 24u 0 24.01u 0)"}
N -1080 -230 -1080 -270 {lab=tx_b}
C {lab_pin.sym} -1080 -270 3 1 {name=l37 sig_type=std_logic lab=tx_b}
N -1080 -170 -1080 -130 {lab=0}
C {lab_pin.sym} -1080 -130 1 1 {name=l38 sig_type=std_logic lab=0}
C {gnd.sym} -1080 -140 0 0 {name=l0 lab=0}
C {vsource.sym} -970 -200 0 0 {name=Vsel
value=0}
N -970 -230 -970 -270 {lab=sel}
C {lab_pin.sym} -970 -270 3 1 {name=l39 sig_type=std_logic lab=sel}
N -970 -170 -970 -130 {lab=0}
C {lab_pin.sym} -970 -130 1 1 {name=l40 sig_type=std_logic lab=0}
C {gnd.sym} -970 -140 0 0 {name=l0 lab=0}
C {vsource.sym} -860 -200 0 0 {name=Vs0
value=0}
N -860 -230 -860 -270 {lab=s0}
C {lab_pin.sym} -860 -270 3 1 {name=l41 sig_type=std_logic lab=s0}
N -860 -170 -860 -130 {lab=0}
C {lab_pin.sym} -860 -130 1 1 {name=l42 sig_type=std_logic lab=0}
C {gnd.sym} -860 -140 0 0 {name=l0 lab=0}
C {vsource.sym} -750 -200 0 0 {name=Vs1
value=3.3}
N -750 -230 -750 -270 {lab=s1}
C {lab_pin.sym} -750 -270 3 1 {name=l43 sig_type=std_logic lab=s1}
N -750 -170 -750 -130 {lab=0}
C {lab_pin.sym} -750 -130 1 1 {name=l44 sig_type=std_logic lab=0}
C {gnd.sym} -750 -140 0 0 {name=l0 lab=0}
C {isource.sym} -1300 300 0 0 {name=Iph
value="dc 10u pulse(10u 15u 150u 1u 1u 200u 1)"}
N -1300 270 -1300 230 {lab=VDD}
C {lab_pin.sym} -1300 230 3 1 {name=l45 sig_type=std_logic lab=VDD}
N -1300 330 -1300 370 {lab=iph_n}
C {lab_pin.sym} -1300 370 1 1 {name=l46 sig_type=std_logic lab=iph_n}
C {res.sym} -1300 450 0 0 {name=Rph
value=500 m=1}
N -1300 420 -1300 380 {lab=iph_n}
C {lab_pin.sym} -1300 380 3 1 {name=l47 sig_type=std_logic lab=iph_n}
N -1300 480 -1300 520 {lab=iph}
C {lab_pin.sym} -1300 520 1 1 {name=l48 sig_type=std_logic lab=iph}
C {isource.sym} -1150 300 0 0 {name=Isf
value=100n}
N -1150 270 -1150 230 {lab=VDD}
C {lab_pin.sym} -1150 230 3 1 {name=l49 sig_type=std_logic lab=VDD}
N -1150 330 -1150 370 {lab=ib_sf}
C {lab_pin.sym} -1150 370 1 1 {name=l50 sig_type=std_logic lab=ib_sf}
C {isource.sym} -1000 300 0 0 {name=Ibuf
value=10u}
N -1000 270 -1000 230 {lab=VDD}
C {lab_pin.sym} -1000 230 3 1 {name=l51 sig_type=std_logic lab=VDD}
N -1000 330 -1000 370 {lab=ib_buf}
C {lab_pin.sym} -1000 370 1 1 {name=l52 sig_type=std_logic lab=ib_buf}
C {isource.sym} -850 300 0 0 {name=Ilight
value="dc 0 pulse(0 0 150u 1u 1u 200u 1)"}
N -850 270 -850 230 {lab=pd}
C {lab_pin.sym} -850 230 3 1 {name=l53 sig_type=std_logic lab=pd}
N -850 330 -850 370 {lab=0}
C {lab_pin.sym} -850 370 1 1 {name=l54 sig_type=std_logic lab=0}
C {res.sym} 400 300 0 0 {name=Ramon
value=500 m=1}
N 400 270 400 230 {lab=amon}
C {lab_pin.sym} 400 230 3 1 {name=l55 sig_type=std_logic lab=amon}
N 400 330 400 370 {lab=amon_pad}
C {lab_pin.sym} 400 370 1 1 {name=l56 sig_type=std_logic lab=amon_pad}
C {capa.sym} 550 300 0 0 {name=Camon
value=5p m=1}
N 550 270 550 230 {lab=amon_pad}
C {lab_pin.sym} 550 230 3 1 {name=l57 sig_type=std_logic lab=amon_pad}
N 550 330 550 370 {lab=0}
C {lab_pin.sym} 550 370 1 1 {name=l58 sig_type=std_logic lab=0}
T {Iph = pin current into ua[0]: 10 uA -> 10 nA at PD; +50 % step at 150 us, back at 350 us. RST: 2 us reset every 100 us (stands in for the event handshake).} -1300 650 0 0 0.3 0.3 {}
T {Ilight = light on the real photodiode (run 2, EMU_EN = 0).} -1300 690 0 0 0.3 0.3 {}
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
.ic v(x1.x4.x)=0
.control
save all
* ---- run 1: emulator drives PD, DVS only (RST_B low), monitor = VDIFF
tran 0.2u 500u
plot v(x1.vlog) title 'VLOG (log of IPH/1000)'
plot v(x1.vdiff) v(amon_pad) title 'VDIFF in the pixel and on the AMON pin'
plot v(on) v(off)+4 title 'ON / OFF (OFF shifted +4 V)'
meas tran vlog_lo find v(x1.vlog) at=140u
meas tran vlog_hi find v(x1.vlog) at=340u
meas tran vsf     find v(x1.vsf) at=140u
meas tran vdiff_p find v(x1.vdiff) at=140u
meas tran amon_p  find v(amon_pad) at=140u
meas tran vdiff_on find v(x1.vdiff) at=190u
meas tran t_on  when v(on)=1.65 rise=1
meas tran t_off when v(off)=1.65 rise=1
meas tran vdiff_120 find v(x1.vdiff) at=120u
meas tran vdiff_199 find v(x1.vdiff) at=199u
meas tran vdiff_345 find v(x1.vdiff) at=345u
meas tran vdiff_360 find v(x1.vdiff) at=360u
meas tran on_max_pre max v(on) from=3u to=149u
meas tran off_max_pre max v(off) from=3u to=149u
write tb_davis_px.raw
set appendwrite
* ---- run 2: emulator off, light on the photodiode 10 -> 15 nA
alter Vemu dc=0
alter Iph dc=0
alter @Iph[pulse] = [ 0 0 150u 1u 1u 200u 1 ]
alter Ilight dc=10n
alter @Ilight[pulse] = [ 10n 15n 150u 1u 1u 200u 1 ]
tran 0.2u 500u
meas tran pd_vlog_lo find v(x1.vlog) at=140u
meas tran pd_vlog_hi find v(x1.vlog) at=340u
meas tran pd_t_on  when v(on)=1.65 rise=1
meas tran pd_t_off when v(off)=1.65 rise=1
write tb_davis_px.raw
* ---- run 3: APS frame on the emulator current, monitor = COL
alter Vemu dc=3.3
alter Ilight dc=0
alter @Ilight[pulse] = [ 0 0 150u 1u 1u 200u 1 ]
alter Iph dc=10u
alter @Iph[pulse] = [ 10u 10u 150u 1u 1u 200u 1 ]
alter Vs0 dc=3.3
alter Vsel dc=3.3
alter @Vrstb[pwl] = [ 0 0 20u 0 20.01u 3.3 ]
alter @Vtxb[pwl] = [ 0 0 24u 0 24.01u 3.3 ]
tran 0.1u 50u
plot v(x1.vint) v(x1.vs) v(amon_pad) title 'APS: vint, vs, COL on the AMON pin'
meas tran aps_rst find v(amon_pad) at=19u
meas tran aps_sig find v(amon_pad) at=40u
meas tran vs_rst find v(x1.vs) at=19u
meas tran vs_sig find v(x1.vs) at=40u
let swing = aps_rst-aps_sig
print swing
write tb_davis_px.raw
.endc
"}
