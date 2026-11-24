v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {tb_cmp_onoff  -  block 5 testbench, GF180MCU-D} -400 -700 0 0 0.6 0.6 {layer=4}
C {cmp_onoff.sym} 0 0 0 0 {name=x1}
N -150 -40 -200 -40 {lab=VDD}
C {lab_pin.sym} -200 -40 0 0 {name=l1 sig_type=std_logic lab=VDD}
N -150 -20 -200 -20 {lab=vdiff}
C {lab_pin.sym} -200 -20 0 0 {name=l2 sig_type=std_logic lab=vdiff}
N -150 0 -200 0 {lab=von}
C {lab_pin.sym} -200 0 0 0 {name=l3 sig_type=std_logic lab=von}
N -150 20 -200 20 {lab=voff}
C {lab_pin.sym} -200 20 0 0 {name=l4 sig_type=std_logic lab=voff}
N -150 40 -200 40 {lab=0}
C {lab_pin.sym} -200 40 0 0 {name=l5 sig_type=std_logic lab=0}
N 150 -10 200 -10 {lab=on}
C {lab_pin.sym} 200 -10 0 1 {name=l6 sig_type=std_logic lab=on}
N 150 10 200 10 {lab=off}
C {lab_pin.sym} 200 10 0 1 {name=l7 sig_type=std_logic lab=off}
C {vsource.sym} -650 0 0 0 {name=V1
value=3.3 savecurrent=false}
N -650 -30 -650 -70 {lab=VDD}
C {lab_pin.sym} -650 -70 3 1 {name=l8 sig_type=std_logic lab=VDD}
N -650 30 -650 70 {lab=0}
C {lab_pin.sym} -650 70 1 1 {name=l9 sig_type=std_logic lab=0}
C {vsource.sym} -500 150 0 0 {name=Vdiff
value=0.76}
N -500 120 -500 80 {lab=vdiff}
C {lab_pin.sym} -500 80 3 1 {name=l10 sig_type=std_logic lab=vdiff}
N -500 180 -500 220 {lab=0}
C {lab_pin.sym} -500 220 1 1 {name=l11 sig_type=std_logic lab=0}
C {vsource.sym} -350 150 0 0 {name=Von
value=2.5}
N -350 120 -350 80 {lab=von}
C {lab_pin.sym} -350 80 3 1 {name=l12 sig_type=std_logic lab=von}
N -350 180 -350 220 {lab=0}
C {lab_pin.sym} -350 220 1 1 {name=l13 sig_type=std_logic lab=0}
C {vsource.sym} -200 150 0 0 {name=Voff
value=2.25}
N -200 120 -200 80 {lab=voff}
C {lab_pin.sym} -200 80 3 1 {name=l14 sig_type=std_logic lab=voff}
N -200 180 -200 220 {lab=0}
C {lab_pin.sym} -200 220 1 1 {name=l15 sig_type=std_logic lab=0}
C {gnd.sym} -650 120 0 0 {name=l0 lab=0}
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
.control
save all
* 1: ON trip vs Von
foreach v 2.3 2.4 2.5 2.6 2.7
  alter Von dc=$v
  dc Vdiff 0 3.3 0.002
  meas dc trip_on find v(vdiff) when v(on)=1.65 cross=1
end
plot v(on) title 'ON vs Vdiff (last Von)'
write tb_cmp_onoff.raw
set appendwrite
* 2: OFF trip vs Voff
alter Von dc=2.5
foreach v 2.0 2.1 2.2 2.25 2.3
  alter Voff dc=$v
  dc Vdiff 0 3.3 0.002
  meas dc trip_off find v(vdiff) when v(off)=1.65 cross=1
end
plot v(off) title 'OFF vs Vdiff (last Voff)'
* 3: nominal pair, edge steepness
alter Voff dc=2.25
dc Vdiff 0 3.3 0.001
let gon = deriv(v(on))
meas dc trip_on find v(vdiff) when v(on)=1.65 cross=1
meas dc trip_off find v(vdiff) when v(off)=1.65 cross=1
meas dc slope_on find gon when v(on)=1.65 cross=1
write tb_cmp_onoff.raw
.endc
"}
