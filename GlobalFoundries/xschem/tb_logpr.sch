v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {tb_logpr  -  block 3 testbench, GF180MCU-D   (Vpr = 2.7 V -> ~1 nA in Mp)} -400 -700 0 0 0.6 0.6 {layer=4}
C {logpr.sym} 0 0 0 0 {name=x1}
N -150 -30 -200 -30 {lab=VDD}
C {lab_pin.sym} -200 -30 0 0 {name=l1 sig_type=std_logic lab=VDD}
N -150 -10 -200 -10 {lab=vpr}
C {lab_pin.sym} -200 -10 0 0 {name=l2 sig_type=std_logic lab=vpr}
N -150 10 -200 10 {lab=pd}
C {lab_pin.sym} -200 10 0 0 {name=l3 sig_type=std_logic lab=pd}
N -150 30 -200 30 {lab=0}
C {lab_pin.sym} -200 30 0 0 {name=l4 sig_type=std_logic lab=0}
N 150 -10 200 -10 {lab=vlog}
C {lab_pin.sym} 200 -10 0 1 {name=l5 sig_type=std_logic lab=vlog}
N 150 10 200 10 {lab=VDD}
C {lab_pin.sym} 200 10 0 1 {name=l6 sig_type=std_logic lab=VDD}
C {vsource.sym} -550 0 0 0 {name=V1
value=3.3 savecurrent=false}
N -550 -30 -550 -70 {lab=VDD}
C {lab_pin.sym} -550 -70 3 1 {name=l7 sig_type=std_logic lab=VDD}
N -550 30 -550 70 {lab=0}
C {lab_pin.sym} -550 70 1 1 {name=l8 sig_type=std_logic lab=0}
C {vsource.sym} -400 100 0 0 {name=Vpr
value=2.7}
N -400 70 -400 30 {lab=vpr}
C {lab_pin.sym} -400 30 3 1 {name=l9 sig_type=std_logic lab=vpr}
N -400 130 -400 170 {lab=0}
C {lab_pin.sym} -400 170 1 1 {name=l10 sig_type=std_logic lab=0}
C {isource.sym} 300 150 0 0 {name=Iph
value="dc 10n pulse(10n 20n 20u 1n 1n 40u 80u)"}
N 300 120 300 80 {lab=pd}
C {lab_pin.sym} 300 80 3 1 {name=l11 sig_type=std_logic lab=pd}
N 300 180 300 220 {lab=0}
C {lab_pin.sym} 300 220 1 1 {name=l12 sig_type=std_logic lab=0}
C {capa.sym} 450 150 0 0 {name=Cpd
value=100f m=1}
N 450 120 450 80 {lab=pd}
C {lab_pin.sym} 450 80 3 1 {name=l13 sig_type=std_logic lab=pd}
N 450 180 450 220 {lab=0}
C {lab_pin.sym} 450 220 1 1 {name=l14 sig_type=std_logic lab=0}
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
* 1: Vlog vs Iph, one point per decade (op), then a fine sweep per decade
foreach ip 100p 1n 10n 100n 1u
  alter Iph dc=$ip
  op
  print v(vlog) v(pd)
end
alter Iph dc=10n
dc Iph 1n 10n 100p
plot v(vlog) xlog title 'Vlog vs Iph, 1 - 10 nA'
write tb_logpr.raw
set appendwrite
* 2: one-octave step 10 -> 20 nA
tran 20n 100u
plot v(vlog) title 'Vlog, Iph 10 -> 20 nA at 20 us'
meas tran va find v(vlog) at=19u
meas tran vb find v(vlog) at=59u
let dv = vb-va
let v90 = va+0.9*dv
print dv
meas tran t90 when v(vlog)=$&v90 rise=1
write tb_logpr.raw
* 3: same contrast ten times darker, 1 -> 2 nA
alter @Iph[pulse] = [ 1n 2n 20u 1n 1n 40u 80u ]
alter Iph dc = 1n
tran 20n 100u
meas tran va find v(vlog) at=19u
meas tran vb find v(vlog) at=59u
let dv = vb-va
let v90 = va+0.9*dv
print dv
meas tran t90 when v(vlog)=$&v90 rise=1
write tb_logpr.raw
.endc
"}
