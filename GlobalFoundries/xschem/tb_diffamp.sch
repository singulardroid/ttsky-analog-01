v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {tb_diffamp  -  block 4 testbench, GF180MCU-D  (Vdb = 2.35 V -> ~0.5 uA)} -400 -700 0 0 0.6 0.6 {layer=4}
C {diffamp.sym} 0 0 0 0 {name=x1}
N -150 -40 -200 -40 {lab=VDD}
C {lab_pin.sym} -200 -40 0 0 {name=l1 sig_type=std_logic lab=VDD}
N -150 -20 -200 -20 {lab=vin}
C {lab_pin.sym} -200 -20 0 0 {name=l2 sig_type=std_logic lab=vin}
N -150 0 -200 0 {lab=vdb}
C {lab_pin.sym} -200 0 0 0 {name=l3 sig_type=std_logic lab=vdb}
N -150 20 -200 20 {lab=rst}
C {lab_pin.sym} -200 20 0 0 {name=l4 sig_type=std_logic lab=rst}
N -150 40 -200 40 {lab=0}
C {lab_pin.sym} -200 40 0 0 {name=l5 sig_type=std_logic lab=0}
N 150 0 200 0 {lab=vout}
C {lab_pin.sym} 200 0 0 1 {name=l6 sig_type=std_logic lab=vout}
C {vsource.sym} -650 0 0 0 {name=V1
value=3.3 savecurrent=false}
N -650 -30 -650 -70 {lab=VDD}
C {lab_pin.sym} -650 -70 3 1 {name=l7 sig_type=std_logic lab=VDD}
N -650 30 -650 70 {lab=0}
C {lab_pin.sym} -650 70 1 1 {name=l8 sig_type=std_logic lab=0}
C {vsource.sym} -500 150 0 0 {name=Vdb
value=2.35}
N -500 120 -500 80 {lab=vdb}
C {lab_pin.sym} -500 80 3 1 {name=l9 sig_type=std_logic lab=vdb}
N -500 180 -500 220 {lab=0}
C {lab_pin.sym} -500 220 1 1 {name=l10 sig_type=std_logic lab=0}
C {vsource.sym} -350 150 0 0 {name=Vrst
value="pwl(0 3.3 1u 3.3 1.01u 0 20u 0 20.01u 3.3 21u 3.3 21.01u 0 30u 0)"}
N -350 120 -350 80 {lab=rst}
C {lab_pin.sym} -350 80 3 1 {name=l11 sig_type=std_logic lab=rst}
N -350 180 -350 220 {lab=0}
C {lab_pin.sym} -350 220 1 1 {name=l12 sig_type=std_logic lab=0}
C {vsource.sym} -200 150 0 0 {name=Vin
value="pwl(0 0.9 5u 0.9 5.01u 0.91 15u 0.91 15.01u 0.89 25u 0.89 25.01u 0.9 30u 0.9)"}
N -200 120 -200 80 {lab=vin}
C {lab_pin.sym} -200 80 3 1 {name=l13 sig_type=std_logic lab=vin}
N -200 180 -200 220 {lab=0}
C {lab_pin.sym} -200 220 1 1 {name=l14 sig_type=std_logic lab=0}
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
.ic v(x1.x)=0
.control
save all
tran 5n 30u
plot v(vin) title 'input: +10 / -20 / +10 mV steps'
plot v(vout) v(x1.x) title 'Vdiff (out) and node X'
meas tran v_park find v(vout) at=0.9u
meas tran v_rel  find v(vout) at=4u
meas tran v_s1   find v(vout) at=14.9u
meas tran v_s2   find v(vout) at=19.9u
meas tran v_rel2 find v(vout) at=24u
let g1 = (v_s1-v_rel)/0.01
let g2 = (v_s2-v_s1)/(-0.02)
print g1 g2
write tb_diffamp.raw
.endc
"}
