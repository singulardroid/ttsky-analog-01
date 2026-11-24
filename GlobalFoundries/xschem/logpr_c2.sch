v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {logpr_c2  -  log photoreceptor with loop compensation: Cc 10 fF (VLOG-PD) + Cg 100 fF (VLOG-VSS)} -400 -700 0 0 0.6 0.6 {layer=4}
T {Uncompensated the loop peaks 9.5 dB at 100 pA (ringing, wrong-polarity events). Cc + Cg: < 0.3 dB from 10 pA to 10 nA.} -400 -640 0 0 0.3 0.3 {}
T {Cg sets the noise floor (kT/C at VLOG): 20 fF -> 2.4 % contrast rms, 100 fF -> 1.3 %; latency at 1 nA 3 us -> 6 us.} -400 -600 0 0 0.3 0.3 {}
C {logpr.sym} 0 0 0 0 {name=x1}
N -150 -30 -200 -30 {lab=VDD}
C {lab_pin.sym} -200 -30 0 0 {name=l1 sig_type=std_logic lab=VDD}
N -150 -10 -200 -10 {lab=VPR}
C {lab_pin.sym} -200 -10 0 0 {name=l2 sig_type=std_logic lab=VPR}
N -150 10 -200 10 {lab=PD}
C {lab_pin.sym} -200 10 0 0 {name=l3 sig_type=std_logic lab=PD}
N -150 30 -200 30 {lab=VSS}
C {lab_pin.sym} -200 30 0 0 {name=l4 sig_type=std_logic lab=VSS}
N 150 -10 200 -10 {lab=VLOG}
C {lab_pin.sym} 200 -10 0 1 {name=l5 sig_type=std_logic lab=VLOG}
N 150 10 200 10 {lab=VFB}
C {lab_pin.sym} 200 10 0 1 {name=l6 sig_type=std_logic lab=VFB}
C {capa.sym} 450 -100 0 0 {name=Cc
value=10f m=1}
N 450 -130 450 -170 {lab=VLOG}
C {lab_pin.sym} 450 -170 3 1 {name=l7 sig_type=std_logic lab=VLOG}
N 450 -70 450 -30 {lab=PD}
C {lab_pin.sym} 450 -30 1 1 {name=l8 sig_type=std_logic lab=PD}
C {capa.sym} 450 150 0 0 {name=Cg
value=100f m=1}
N 450 120 450 80 {lab=VLOG}
C {lab_pin.sym} 450 80 3 1 {name=l9 sig_type=std_logic lab=VLOG}
N 450 180 450 220 {lab=VSS}
C {lab_pin.sym} 450 220 1 1 {name=l10 sig_type=std_logic lab=VSS}
C {ipin.sym} -600 -300 0 0 {name=p_VDD lab=VDD}
N -600 -300 -570 -300 {lab=VDD}
C {lab_pin.sym} -570 -300 0 1 {name=l11 sig_type=std_logic lab=VDD}
C {ipin.sym} -600 -260 0 0 {name=p_VPR lab=VPR}
N -600 -260 -570 -260 {lab=VPR}
C {lab_pin.sym} -570 -260 0 1 {name=l12 sig_type=std_logic lab=VPR}
C {iopin.sym} -600 -220 0 0 {name=p_PD lab=PD}
N -600 -220 -570 -220 {lab=PD}
C {lab_pin.sym} -570 -220 0 1 {name=l13 sig_type=std_logic lab=PD}
C {ipin.sym} -600 -180 0 0 {name=p_VSS lab=VSS}
N -600 -180 -570 -180 {lab=VSS}
C {lab_pin.sym} -570 -180 0 1 {name=l14 sig_type=std_logic lab=VSS}
C {opin.sym} 800 -300 0 0 {name=p_VLOG lab=VLOG}
N 770 -300 800 -300 {lab=VLOG}
C {lab_pin.sym} 770 -300 0 0 {name=l15 sig_type=std_logic lab=VLOG}
C {iopin.sym} 800 -260 0 0 {name=p_VFB lab=VFB}
N 770 -260 800 -260 {lab=VFB}
C {lab_pin.sym} 770 -260 0 0 {name=l16 sig_type=std_logic lab=VFB}
