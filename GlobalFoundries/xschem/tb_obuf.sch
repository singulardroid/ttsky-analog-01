v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {tb_obuf  -  pin driver into 500 ohm + 5 pF, Ibias 10 uA} -400 -700 0 0 0.6 0.6 {layer=4}
C {obuf.sym} 0 0 0 0 {name=x1}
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
value="dc 0.8 pulse(0.8 0.9 1u 1n 1n 5u 10u)"}
N -400 70 -400 30 {lab=vin}
C {lab_pin.sym} -400 30 3 1 {name=l8 sig_type=std_logic lab=vin}
N -400 130 -400 170 {lab=0}
C {lab_pin.sym} -400 170 1 1 {name=l9 sig_type=std_logic lab=0}
C {isource.sym} -250 -150 0 0 {name=Ibias
value=10u}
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
dc Vin 0 3.3 0.01
let err = v(vout)-v(vin)
plot v(vout) v(vin) title 'follower DC transfer'
meas dc err_02 find err at=0.2
meas dc err_08 find err at=0.8
meas dc err_15 find err at=1.5
meas dc err_20 find err at=2.0
meas dc err_23 find err at=2.3
write tb_obuf.raw
set appendwrite
tran 5n 12u
plot v(vin) v(vpin) title '100 mV step into the pin model'
meas tran t_rise trig v(vpin) val=0.81 rise=1 targ v(vpin) val=0.89 rise=1
meas tran t_fall trig v(vpin) val=0.89 fall=1 targ v(vpin) val=0.81 fall=1
write tb_obuf.raw
.endc
"}
