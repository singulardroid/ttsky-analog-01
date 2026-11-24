v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {tb_sf_buf  -  block 2 testbench, GF180MCU-D} -400 -700 0 0 0.6 0.6 {layer=4}
C {sf_buf.sym} 0 0 0 0 {name=x1}
N -150 -30 -200 -30 {lab=VDD}
C {lab_pin.sym} -200 -30 0 0 {name=l1 sig_type=std_logic lab=VDD}
N -150 -10 -200 -10 {lab=vin}
C {lab_pin.sym} -200 -10 0 0 {name=l2 sig_type=std_logic lab=vin}
N -150 10 -200 10 {lab=ibias}
C {lab_pin.sym} -200 10 0 0 {name=l3 sig_type=std_logic lab=ibias}
N -150 30 -200 30 {lab=0}
C {lab_pin.sym} -200 30 0 0 {name=l4 sig_type=std_logic lab=0}
N 150 0 200 0 {lab=vout}
C {lab_pin.sym} 200 0 0 1 {name=l5 sig_type=std_logic lab=vout}
C {vsource.sym} -550 0 0 0 {name=V1
value=3.3 savecurrent=false}
N -550 -30 -550 -70 {lab=VDD}
C {lab_pin.sym} -550 -70 3 1 {name=l6 sig_type=std_logic lab=VDD}
N -550 30 -550 70 {lab=0}
C {lab_pin.sym} -550 70 1 1 {name=l7 sig_type=std_logic lab=0}
C {vsource.sym} -400 100 0 0 {name=Vin
value="dc 1.65 pulse(1.65 1.7 1u 1n 1n 5u 10u)"}
N -400 70 -400 30 {lab=vin}
C {lab_pin.sym} -400 30 3 1 {name=l8 sig_type=std_logic lab=vin}
N -400 130 -400 170 {lab=0}
C {lab_pin.sym} -400 170 1 1 {name=l9 sig_type=std_logic lab=0}
C {isource.sym} -250 -150 0 0 {name=Ibias
value=1u}
N -250 -180 -250 -220 {lab=VDD}
C {lab_pin.sym} -250 -220 3 1 {name=l10 sig_type=std_logic lab=VDD}
N -250 -120 -250 -80 {lab=ibias}
C {lab_pin.sym} -250 -80 1 1 {name=l11 sig_type=std_logic lab=ibias}
C {res.sym} 300 50 0 0 {name=Rsw
value=500 m=1}
N 300 20 300 -20 {lab=vout}
C {lab_pin.sym} 300 -20 3 1 {name=l12 sig_type=std_logic lab=vout}
N 300 80 300 120 {lab=vpin}
C {lab_pin.sym} 300 120 1 1 {name=l13 sig_type=std_logic lab=vpin}
C {capa.sym} 450 50 0 0 {name=Cload
value=5p m=1}
N 450 20 450 -20 {lab=vpin}
C {lab_pin.sym} 450 -20 3 1 {name=l14 sig_type=std_logic lab=vpin}
N 450 80 450 120 {lab=0}
C {lab_pin.sym} 450 120 1 1 {name=l15 sig_type=std_logic lab=0}
C {gnd.sym} -550 120 0 0 {name=l0 lab=0}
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
* 1: DC transfer, gain = slope, shift = Vin - Vout
dc Vin 0 3.3 0.01
let gain = deriv(v(vout))
plot v(vout) v(vin) title 'source follower DC transfer'
meas dc g_165 find gain at=1.65
meas dc vout_165 find v(vout) at=1.65
meas dc vout_1v0 find v(vout) at=1.0
write tb_sf_buf.raw
set appendwrite
* 2/3: 50 mV step into 500 ohm + 5 pF at 1 uA and 10 uA
foreach ib 1u 10u
  alter Ibias dc=$ib
  tran 10n 12u
  plot v(vin) v(vpin) title 'step response'
  meas tran va find v(vpin) at=0.9u
  meas tran vb find v(vpin) at=5.9u
  let lo = va+0.1*(vb-va)
  let hi = va+0.9*(vb-va)
  meas tran t_rise trig v(vpin) val=$&lo rise=1 targ v(vpin) val=$&hi rise=1
  meas tran t_fall trig v(vpin) val=$&hi fall=1 targ v(vpin) val=$&lo fall=1
  write tb_sf_buf.raw
end
.endc
"}
