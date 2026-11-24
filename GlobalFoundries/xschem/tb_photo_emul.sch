v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {tb_photo_emul  -  block 1 testbench, GF180MCU-D} -400 -700 0 0 0.6 0.6 {layer=4}
C {photo_emul.sym} 0 0 0 0 {name=x1}
N -150 -20 -200 -20 {lab=VDD}
C {lab_pin.sym} -200 -20 0 0 {name=l1 sig_type=std_logic lab=VDD}
N -150 0 -200 0 {lab=iin}
C {lab_pin.sym} -200 0 0 0 {name=l2 sig_type=std_logic lab=iin}
N -150 20 -200 20 {lab=0}
C {lab_pin.sym} -200 20 0 0 {name=l3 sig_type=std_logic lab=0}
N 150 0 200 0 {lab=iout}
C {lab_pin.sym} 200 0 0 1 {name=l4 sig_type=std_logic lab=iout}
C {vsource.sym} -500 0 0 0 {name=V1
value=3.3 savecurrent=false}
N -500 -30 -500 -70 {lab=VDD}
C {lab_pin.sym} -500 -70 3 1 {name=l5 sig_type=std_logic lab=VDD}
N -500 30 -500 70 {lab=0}
C {lab_pin.sym} -500 70 1 1 {name=l6 sig_type=std_logic lab=0}
C {isource.sym} -350 -150 0 0 {name=Iin
value="dc 1u pulse(1u 10u 1u 1n 1n 5u 10u)"}
N -350 -180 -350 -220 {lab=VDD}
C {lab_pin.sym} -350 -220 3 1 {name=l7 sig_type=std_logic lab=VDD}
N -350 -120 -350 -80 {lab=net_i}
C {lab_pin.sym} -350 -80 1 1 {name=l8 sig_type=std_logic lab=net_i}
C {ammeter.sym} -350 0 0 0 {name=Vamm
savecurrent=true}
N -350 -30 -350 -70 {lab=net_i}
C {lab_pin.sym} -350 -70 3 1 {name=l9 sig_type=std_logic lab=net_i}
N -350 30 -350 70 {lab=pad}
C {lab_pin.sym} -350 70 1 1 {name=l10 sig_type=std_logic lab=pad}
C {res.sym} -350 150 0 0 {name=R1
value=500 m=1}
N -350 120 -350 80 {lab=pad}
C {lab_pin.sym} -350 80 3 1 {name=l11 sig_type=std_logic lab=pad}
N -350 180 -350 220 {lab=iin}
C {lab_pin.sym} -350 220 1 1 {name=l12 sig_type=std_logic lab=iin}
C {capa.sym} -200 150 0 0 {name=C1
value=5p m=1}
N -200 120 -200 80 {lab=pad}
C {lab_pin.sym} -200 80 3 1 {name=l13 sig_type=std_logic lab=pad}
N -200 180 -200 220 {lab=0}
C {lab_pin.sym} -200 220 1 1 {name=l14 sig_type=std_logic lab=0}
C {vsource.sym} 300 100 0 0 {name=Vout
value=1.65 savecurrent=false}
N 300 70 300 30 {lab=iout}
C {lab_pin.sym} 300 30 3 1 {name=l15 sig_type=std_logic lab=iout}
N 300 130 300 170 {lab=0}
C {lab_pin.sym} 300 170 1 1 {name=l16 sig_type=std_logic lab=0}
C {gnd.sym} -500 120 0 0 {name=l0 lab=0}
T {pin model: 500 ohm + 5 pF (TT analog path; GF180 numbers not published, SKY130 spec used)} -600 300 0 0 0.3 0.3 {}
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
.option savecurrents
.control
save all
* 1: Iin 100 nA .. 100 uA at Vout = 1.65 V (mid-rail)
dc Iin 100n 100u 100n
let ratio = abs(i(vout))/abs(i(vamm))
plot abs(i(vout)) abs(i(vamm)) xlog ylog title 'Iout and Iin vs Iin'
plot ratio xlog title 'mirror ratio Iout/Iin (ideal 0.01)'
meas dc r_100n find ratio at=100n
meas dc r_1u   find ratio at=1u
meas dc r_10u  find ratio at=10u
meas dc r_99u  find ratio at=99u
meas dc vgs_10u find v(iin) at=10u
write tb_photo_emul.raw
set appendwrite
* 2: low end 10 nA .. 1 uA
dc Iin 10n 1u 10n
let ratio_lo = abs(i(vout))/abs(i(vamm))
meas dc r_10n find ratio_lo at=10n
write tb_photo_emul.raw
* 3: Vout = 0.5 / 1.5 / 2.5 V (where the emulator output sits)
dc Iin 100n 100u 100n Vout 0.5 2.5 1.0
plot abs(i(vout)) xlog ylog title 'Iout at Vout = 0.5 / 1.5 / 2.5 V'
write tb_photo_emul.raw
* 4: leakage floor with the input off, 27 and 85 C
alter Iin dc=0
op
print abs(i(vout))
option temp=85
op
print abs(i(vout))
option temp=27
* 5: transient 1 -> 10 -> 1 uA through the pin model
alter Iin dc=1u
tran 10n 12u
plot v(pad) v(iin) title 'pad and gate node during the step'
plot abs(i(vout))*100 abs(i(vamm)) title 'Iin and 100 x Iout'
meas tran iout_lo find i(vout) at=0.9u
meas tran iout_hi find i(vout) at=5.9u
write tb_photo_emul.raw
.endc
"}
