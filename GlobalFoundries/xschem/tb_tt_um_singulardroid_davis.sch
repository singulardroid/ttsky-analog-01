v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {tb_tt_um_singulardroid_davis  -  whole tile: +50 % emulator step on all 27 pixels; group 0 (A0..A3) on uo_out; monitor A0 VDIFF} -400 -700 0 0 0.6 0.6 {layer=4}
C {tt_um_singulardroid_davis.sym} 0 0 0 0 {name=x1}
N -150 -60 -200 -60 {lab=VDPWR}
C {lab_pin.sym} -200 -60 0 0 {name=l1 sig_type=std_logic lab=VDPWR}
N -150 -40 -200 -40 {lab=0}
C {lab_pin.sym} -200 -40 0 0 {name=l2 sig_type=std_logic lab=0}
N -150 -20 -200 -20 {lab=ui7,ui6,ui5,ui4,ui3,ui2,ui1,ui0}
C {lab_pin.sym} -200 -20 0 0 {name=l3 sig_type=std_logic lab=ui7,ui6,ui5,ui4,ui3,ui2,ui1,ui0}
N -150 0 -200 0 {lab=uioi7,uioi6,uioi5,uioi4,uioi3,uioi2,uioi1,uioi0}
C {lab_pin.sym} -200 0 0 0 {name=l4 sig_type=std_logic lab=uioi7,uioi6,uioi5,uioi4,uioi3,uioi2,uioi1,uioi0}
N -150 20 -200 20 {lab=VDPWR}
C {lab_pin.sym} -200 20 0 0 {name=l5 sig_type=std_logic lab=VDPWR}
N -150 40 -200 40 {lab=0}
C {lab_pin.sym} -200 40 0 0 {name=l6 sig_type=std_logic lab=0}
N -150 60 -200 60 {lab=VDPWR}
C {lab_pin.sym} -200 60 0 0 {name=l7 sig_type=std_logic lab=VDPWR}
N 150 -30 200 -30 {lab=uo7,uo6,uo5,uo4,uo3,uo2,uo1,uo0}
C {lab_pin.sym} 200 -30 0 1 {name=l8 sig_type=std_logic lab=uo7,uo6,uo5,uo4,uo3,uo2,uo1,uo0}
N 150 -10 200 -10 {lab=uioo7,uioo6,uioo5,uioo4,uioo3,uioo2,uioo1,uioo0}
C {lab_pin.sym} 200 -10 0 1 {name=l9 sig_type=std_logic lab=uioo7,uioo6,uioo5,uioo4,uioo3,uioo2,uioo1,uioo0}
N 150 10 200 10 {lab=uiooe7,uiooe6,uiooe5,uiooe4,uiooe3,uiooe2,uiooe1,uiooe0}
C {lab_pin.sym} 200 10 0 1 {name=l10 sig_type=std_logic lab=uiooe7,uiooe6,uiooe5,uiooe4,uiooe3,uiooe2,uiooe1,uiooe0}
N 150 30 200 30 {lab=ua7,ua6,ua5,ua4,ua3,ua2,ua1,ua0}
C {lab_pin.sym} 200 30 0 1 {name=l11 sig_type=std_logic lab=ua7,ua6,ua5,ua4,ua3,ua2,ua1,ua0}
C {vsource.sym} -1500 -500 0 0 {name=V1
value=3.3 savecurrent=false}
N -1500 -530 -1500 -570 {lab=VDPWR}
C {lab_pin.sym} -1500 -570 3 1 {name=l12 sig_type=std_logic lab=VDPWR}
N -1500 -470 -1500 -430 {lab=0}
C {lab_pin.sym} -1500 -430 1 1 {name=l13 sig_type=std_logic lab=0}
C {gnd.sym} -1500 -440 0 0 {name=l0 lab=0}
C {vsource.sym} -1390 -500 0 0 {name=Vrst
value="pulse(0 3.3 0 10n 10n 200u 400u)"}
N -1390 -530 -1390 -570 {lab=ui0}
C {lab_pin.sym} -1390 -570 3 1 {name=l14 sig_type=std_logic lab=ui0}
N -1390 -470 -1390 -430 {lab=0}
C {lab_pin.sym} -1390 -430 1 1 {name=l15 sig_type=std_logic lab=0}
C {gnd.sym} -1390 -440 0 0 {name=l0 lab=0}
C {vsource.sym} -1280 -500 0 0 {name=Vrstb
value=0}
N -1280 -530 -1280 -570 {lab=ui1}
C {lab_pin.sym} -1280 -570 3 1 {name=l16 sig_type=std_logic lab=ui1}
N -1280 -470 -1280 -430 {lab=0}
C {lab_pin.sym} -1280 -430 1 1 {name=l17 sig_type=std_logic lab=0}
C {gnd.sym} -1280 -440 0 0 {name=l0 lab=0}
C {vsource.sym} -1170 -500 0 0 {name=Vtxb
value=0}
N -1170 -530 -1170 -570 {lab=ui2}
C {lab_pin.sym} -1170 -570 3 1 {name=l18 sig_type=std_logic lab=ui2}
N -1170 -470 -1170 -430 {lab=0}
C {lab_pin.sym} -1170 -430 1 1 {name=l19 sig_type=std_logic lab=0}
C {gnd.sym} -1170 -440 0 0 {name=l0 lab=0}
C {vsource.sym} -1060 -500 0 0 {name=Vsel
value=0}
N -1060 -530 -1060 -570 {lab=ui3}
C {lab_pin.sym} -1060 -570 3 1 {name=l20 sig_type=std_logic lab=ui3}
N -1060 -470 -1060 -430 {lab=0}
C {lab_pin.sym} -1060 -430 1 1 {name=l21 sig_type=std_logic lab=0}
C {gnd.sym} -1060 -440 0 0 {name=l0 lab=0}
C {vsource.sym} -950 -500 0 0 {name=Vemu
value=3.3}
N -950 -530 -950 -570 {lab=ui4}
C {lab_pin.sym} -950 -570 3 1 {name=l22 sig_type=std_logic lab=ui4}
N -950 -470 -950 -430 {lab=0}
C {lab_pin.sym} -950 -430 1 1 {name=l23 sig_type=std_logic lab=0}
C {gnd.sym} -950 -440 0 0 {name=l0 lab=0}
C {vsource.sym} -840 -500 0 0 {name=Vstep
value="pwl(0 0 500u 0 500.05u 3.3 700u 3.3 700.05u 0)"}
N -840 -530 -840 -570 {lab=ui5}
C {lab_pin.sym} -840 -570 3 1 {name=l24 sig_type=std_logic lab=ui5}
N -840 -470 -840 -430 {lab=0}
C {lab_pin.sym} -840 -430 1 1 {name=l25 sig_type=std_logic lab=0}
C {gnd.sym} -840 -440 0 0 {name=l0 lab=0}
C {vsource.sym} -730 -500 0 0 {name=Vs0
value=0}
N -730 -530 -730 -570 {lab=ui6}
C {lab_pin.sym} -730 -570 3 1 {name=l26 sig_type=std_logic lab=ui6}
N -730 -470 -730 -430 {lab=0}
C {lab_pin.sym} -730 -430 1 1 {name=l27 sig_type=std_logic lab=0}
C {gnd.sym} -730 -440 0 0 {name=l0 lab=0}
C {vsource.sym} -620 -500 0 0 {name=Vs1
value=3.3}
N -620 -530 -620 -570 {lab=ui7}
C {lab_pin.sym} -620 -570 3 1 {name=l28 sig_type=std_logic lab=ui7}
N -620 -470 -620 -430 {lab=0}
C {lab_pin.sym} -620 -430 1 1 {name=l29 sig_type=std_logic lab=0}
C {gnd.sym} -620 -440 0 0 {name=l0 lab=0}
C {vsource.sym} -510 -500 0 0 {name=Vs2
value=0}
N -510 -530 -510 -570 {lab=uioi0}
C {lab_pin.sym} -510 -570 3 1 {name=l30 sig_type=std_logic lab=uioi0}
N -510 -470 -510 -430 {lab=0}
C {lab_pin.sym} -510 -430 1 1 {name=l31 sig_type=std_logic lab=0}
C {gnd.sym} -510 -440 0 0 {name=l0 lab=0}
C {vsource.sym} -1500 -200 0 0 {name=Vs3
value=0}
N -1500 -230 -1500 -270 {lab=uioi1}
C {lab_pin.sym} -1500 -270 3 1 {name=l32 sig_type=std_logic lab=uioi1}
N -1500 -170 -1500 -130 {lab=0}
C {lab_pin.sym} -1500 -130 1 1 {name=l33 sig_type=std_logic lab=0}
C {gnd.sym} -1500 -140 0 0 {name=l0 lab=0}
C {vsource.sym} -1390 -200 0 0 {name=Vs4
value=0}
N -1390 -230 -1390 -270 {lab=uioi2}
C {lab_pin.sym} -1390 -270 3 1 {name=l34 sig_type=std_logic lab=uioi2}
N -1390 -170 -1390 -130 {lab=0}
C {lab_pin.sym} -1390 -130 1 1 {name=l35 sig_type=std_logic lab=0}
C {gnd.sym} -1390 -140 0 0 {name=l0 lab=0}
C {vsource.sym} -1280 -200 0 0 {name=Vg0
value=0}
N -1280 -230 -1280 -270 {lab=uioi3}
C {lab_pin.sym} -1280 -270 3 1 {name=l36 sig_type=std_logic lab=uioi3}
N -1280 -170 -1280 -130 {lab=0}
C {lab_pin.sym} -1280 -130 1 1 {name=l37 sig_type=std_logic lab=0}
C {gnd.sym} -1280 -140 0 0 {name=l0 lab=0}
C {vsource.sym} -1170 -200 0 0 {name=Vg1
value=0}
N -1170 -230 -1170 -270 {lab=uioi4}
C {lab_pin.sym} -1170 -270 3 1 {name=l38 sig_type=std_logic lab=uioi4}
N -1170 -170 -1170 -130 {lab=0}
C {lab_pin.sym} -1170 -130 1 1 {name=l39 sig_type=std_logic lab=0}
C {gnd.sym} -1170 -140 0 0 {name=l0 lab=0}
C {vsource.sym} -1060 -200 0 0 {name=Vg2
value=0}
N -1060 -230 -1060 -270 {lab=uioi5}
C {lab_pin.sym} -1060 -270 3 1 {name=l40 sig_type=std_logic lab=uioi5}
N -1060 -170 -1060 -130 {lab=0}
C {lab_pin.sym} -1060 -130 1 1 {name=l41 sig_type=std_logic lab=0}
C {gnd.sym} -1060 -140 0 0 {name=l0 lab=0}
C {vsource.sym} -950 -200 0 0 {name=Vaz
value="pulse(0 3.3 0 10n 10n 202u 400u)"}
N -950 -230 -950 -270 {lab=uioi6}
C {lab_pin.sym} -950 -270 3 1 {name=l42 sig_type=std_logic lab=uioi6}
N -950 -170 -950 -130 {lab=0}
C {lab_pin.sym} -950 -130 1 1 {name=l43 sig_type=std_logic lab=0}
C {gnd.sym} -950 -140 0 0 {name=l0 lab=0}
C {vsource.sym} -840 -200 0 0 {name=Veven
value="pulse(3.3 0 0 10n 10n 203u 400u)"}
N -840 -230 -840 -270 {lab=uioi7}
C {lab_pin.sym} -840 -270 3 1 {name=l44 sig_type=std_logic lab=uioi7}
N -840 -170 -840 -130 {lab=0}
C {lab_pin.sym} -840 -130 1 1 {name=l45 sig_type=std_logic lab=0}
C {gnd.sym} -840 -140 0 0 {name=l0 lab=0}
C {vsource.sym} -730 -200 0 0 {name=Von
value=2.43}
N -730 -230 -730 -270 {lab=ua3}
C {lab_pin.sym} -730 -270 3 1 {name=l46 sig_type=std_logic lab=ua3}
N -730 -170 -730 -130 {lab=0}
C {lab_pin.sym} -730 -130 1 1 {name=l47 sig_type=std_logic lab=0}
C {gnd.sym} -730 -140 0 0 {name=l0 lab=0}
C {vsource.sym} -620 -200 0 0 {name=Voff
value=2.25}
N -620 -230 -620 -270 {lab=ua4}
C {lab_pin.sym} -620 -270 3 1 {name=l48 sig_type=std_logic lab=ua4}
N -620 -170 -620 -130 {lab=0}
C {lab_pin.sym} -620 -130 1 1 {name=l49 sig_type=std_logic lab=0}
C {gnd.sym} -620 -140 0 0 {name=l0 lab=0}
C {vsource.sym} -510 -200 0 0 {name=Vpr
value=2.7}
N -510 -230 -510 -270 {lab=ua5}
C {lab_pin.sym} -510 -270 3 1 {name=l50 sig_type=std_logic lab=ua5}
N -510 -170 -510 -130 {lab=0}
C {lab_pin.sym} -510 -130 1 1 {name=l51 sig_type=std_logic lab=0}
C {gnd.sym} -510 -140 0 0 {name=l0 lab=0}
C {isource.sym} -1500 400 0 0 {name=Iph
value=10u}
N -1500 370 -1500 330 {lab=VDPWR}
C {lab_pin.sym} -1500 330 3 1 {name=l52 sig_type=std_logic lab=VDPWR}
N -1500 430 -1500 470 {lab=ua0}
C {lab_pin.sym} -1500 470 1 1 {name=l53 sig_type=std_logic lab=ua0}
C {isource.sym} -1350 400 0 0 {name=Ibias
value=1u}
N -1350 370 -1350 330 {lab=VDPWR}
C {lab_pin.sym} -1350 330 3 1 {name=l54 sig_type=std_logic lab=VDPWR}
N -1350 430 -1350 470 {lab=ua2}
C {lab_pin.sym} -1350 470 1 1 {name=l55 sig_type=std_logic lab=ua2}
C {res.sym} 400 300 0 0 {name=Ramon
value=500 m=1}
N 400 270 400 230 {lab=ua1}
C {lab_pin.sym} 400 230 3 1 {name=l56 sig_type=std_logic lab=ua1}
N 400 330 400 370 {lab=amon_pad}
C {lab_pin.sym} 400 370 1 1 {name=l57 sig_type=std_logic lab=amon_pad}
C {capa.sym} 550 300 0 0 {name=Camon
value=5p m=1}
N 550 270 550 230 {lab=amon_pad}
C {lab_pin.sym} 550 230 3 1 {name=l58 sig_type=std_logic lab=amon_pad}
N 550 330 550 370 {lab=0}
C {lab_pin.sym} 550 370 1 1 {name=l59 sig_type=std_logic lab=0}
T {RST every 400 us (200 us high: lets VLOG settle at start). STEP 500-700 us = +50 % on all pixels. VON/VOFF are set for A/B here; for C events use 0.32 / 0.50 V.} -1500 750 0 0 0.3 0.3 {}
C {code_shown.sym} -650 500 0 0 {name=MODELS only_toplevel=false
format="tcleval( @value )"
value="
.option klu
.include $::180MCU_MODELS/design.ngspice
.lib $::180MCU_MODELS/sm141064.ngspice typical
.lib $::180MCU_MODELS/sm141064.ngspice diode_typical
.lib $::180MCU_MODELS/sm141064.ngspice moscap_typical
"}
C {code_shown.sym} 600 -650 0 0 {name=CONTROL only_toplevel=false
value="
.ic v(x1.xa0.x4.x)=0 v(x1.xb0.x4.x)=0 v(x1.xc0.x)=0 v(x1.xa1.x4.x)=0 v(x1.xb1.x4.x)=0 v(x1.xc1.x)=0 v(x1.xa2.x4.x)=0 v(x1.xb2.x4.x)=0 v(x1.xc2.x)=0 v(x1.xa3.x4.x)=0 v(x1.xb3.x4.x)=0 v(x1.xc3.x)=0 v(x1.xa4.x4.x)=0 v(x1.xb4.x4.x)=0 v(x1.xc4.x)=0 v(x1.xa5.x4.x)=0 v(x1.xb5.x4.x)=0 v(x1.xc5.x)=0 v(x1.xa6.x4.x)=0 v(x1.xb6.x4.x)=0 v(x1.xc6.x)=0 v(x1.xa7.x4.x)=0 v(x1.xb7.x4.x)=0 v(x1.xc7.x)=0 v(x1.xa8.x4.x)=0 v(x1.xb8.x4.x)=0 v(x1.xc8.x)=0
.control
save all
tran 0.5u 1000u
meas tran vdb find v(x1.vdb) at=450u
meas tran amon find v(amon_pad) at=450u
meas tran on_a0 when v(uo0)=1.65 rise=1
meas tran off_a0 when v(uo1)=1.65 rise=1
meas tran on_a1 when v(uo2)=1.65 rise=1
meas tran on_b0 when v(x1.on_b0)=1.65 rise=1
meas tran off_b0 when v(x1.off_b0)=1.65 rise=1
let iv = -i(v1)
meas tran idd avg iv from=400u to=450u
plot v(uo0) v(uo1)+4 v(uo2)+8 v(uo3)+12 title 'group 0: ON0 OFF0 ON1 OFF1 (A0, A1)'
plot v(x1.vdiff_a0) v(amon_pad) title 'A0 VDIFF and AMON'
write tb_tt_um_singulardroid_davis.raw
.endc
"}
