v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {amux4  -  4:1 analog monitor mux.  S1 S0 = 00 IN0, 01 IN1, 10 IN2, 11 IN3} -400 -700 0 0 0.6 0.6 {layer=4}
C {inv.sym} -350 -350 0 0 {name=xs0}
N -500 -370 -550 -370 {lab=VDD}
C {lab_pin.sym} -550 -370 0 0 {name=l1 sig_type=std_logic lab=VDD}
N -500 -350 -550 -350 {lab=S0}
C {lab_pin.sym} -550 -350 0 0 {name=l2 sig_type=std_logic lab=S0}
N -500 -330 -550 -330 {lab=VSS}
C {lab_pin.sym} -550 -330 0 0 {name=l3 sig_type=std_logic lab=VSS}
N -200 -350 -150 -350 {lab=S0B}
C {lab_pin.sym} -150 -350 0 1 {name=l4 sig_type=std_logic lab=S0B}
C {inv.sym} 250 -350 0 0 {name=xs1}
N 100 -370 50 -370 {lab=VDD}
C {lab_pin.sym} 50 -370 0 0 {name=l5 sig_type=std_logic lab=VDD}
N 100 -350 50 -350 {lab=S1}
C {lab_pin.sym} 50 -350 0 0 {name=l6 sig_type=std_logic lab=S1}
N 100 -330 50 -330 {lab=VSS}
C {lab_pin.sym} 50 -330 0 0 {name=l7 sig_type=std_logic lab=VSS}
N 400 -350 450 -350 {lab=S1B}
C {lab_pin.sym} 450 -350 0 1 {name=l8 sig_type=std_logic lab=S1B}
C {tgate.sym} -350 -100 0 0 {name=xa}
N -500 -140 -550 -140 {lab=VDD}
C {lab_pin.sym} -550 -140 0 0 {name=l9 sig_type=std_logic lab=VDD}
N -500 -120 -550 -120 {lab=IN0}
C {lab_pin.sym} -550 -120 0 0 {name=l10 sig_type=std_logic lab=IN0}
N -500 -100 -550 -100 {lab=S0B}
C {lab_pin.sym} -550 -100 0 0 {name=l11 sig_type=std_logic lab=S0B}
N -500 -80 -550 -80 {lab=S0}
C {lab_pin.sym} -550 -80 0 0 {name=l12 sig_type=std_logic lab=S0}
N -500 -60 -550 -60 {lab=VSS}
C {lab_pin.sym} -550 -60 0 0 {name=l13 sig_type=std_logic lab=VSS}
N -200 -100 -150 -100 {lab=m01}
C {lab_pin.sym} -150 -100 0 1 {name=l14 sig_type=std_logic lab=m01}
C {tgate.sym} -350 100 0 0 {name=xb}
N -500 60 -550 60 {lab=VDD}
C {lab_pin.sym} -550 60 0 0 {name=l15 sig_type=std_logic lab=VDD}
N -500 80 -550 80 {lab=IN1}
C {lab_pin.sym} -550 80 0 0 {name=l16 sig_type=std_logic lab=IN1}
N -500 100 -550 100 {lab=S0}
C {lab_pin.sym} -550 100 0 0 {name=l17 sig_type=std_logic lab=S0}
N -500 120 -550 120 {lab=S0B}
C {lab_pin.sym} -550 120 0 0 {name=l18 sig_type=std_logic lab=S0B}
N -500 140 -550 140 {lab=VSS}
C {lab_pin.sym} -550 140 0 0 {name=l19 sig_type=std_logic lab=VSS}
N -200 100 -150 100 {lab=m01}
C {lab_pin.sym} -150 100 0 1 {name=l20 sig_type=std_logic lab=m01}
C {tgate.sym} -350 300 0 0 {name=xc}
N -500 260 -550 260 {lab=VDD}
C {lab_pin.sym} -550 260 0 0 {name=l21 sig_type=std_logic lab=VDD}
N -500 280 -550 280 {lab=IN2}
C {lab_pin.sym} -550 280 0 0 {name=l22 sig_type=std_logic lab=IN2}
N -500 300 -550 300 {lab=S0B}
C {lab_pin.sym} -550 300 0 0 {name=l23 sig_type=std_logic lab=S0B}
N -500 320 -550 320 {lab=S0}
C {lab_pin.sym} -550 320 0 0 {name=l24 sig_type=std_logic lab=S0}
N -500 340 -550 340 {lab=VSS}
C {lab_pin.sym} -550 340 0 0 {name=l25 sig_type=std_logic lab=VSS}
N -200 300 -150 300 {lab=m23}
C {lab_pin.sym} -150 300 0 1 {name=l26 sig_type=std_logic lab=m23}
C {tgate.sym} -350 500 0 0 {name=xd}
N -500 460 -550 460 {lab=VDD}
C {lab_pin.sym} -550 460 0 0 {name=l27 sig_type=std_logic lab=VDD}
N -500 480 -550 480 {lab=IN3}
C {lab_pin.sym} -550 480 0 0 {name=l28 sig_type=std_logic lab=IN3}
N -500 500 -550 500 {lab=S0}
C {lab_pin.sym} -550 500 0 0 {name=l29 sig_type=std_logic lab=S0}
N -500 520 -550 520 {lab=S0B}
C {lab_pin.sym} -550 520 0 0 {name=l30 sig_type=std_logic lab=S0B}
N -500 540 -550 540 {lab=VSS}
C {lab_pin.sym} -550 540 0 0 {name=l31 sig_type=std_logic lab=VSS}
N -200 500 -150 500 {lab=m23}
C {lab_pin.sym} -150 500 0 1 {name=l32 sig_type=std_logic lab=m23}
C {tgate.sym} 250 0 0 0 {name=xe}
N 100 -40 50 -40 {lab=VDD}
C {lab_pin.sym} 50 -40 0 0 {name=l33 sig_type=std_logic lab=VDD}
N 100 -20 50 -20 {lab=m01}
C {lab_pin.sym} 50 -20 0 0 {name=l34 sig_type=std_logic lab=m01}
N 100 0 50 0 {lab=S1B}
C {lab_pin.sym} 50 0 0 0 {name=l35 sig_type=std_logic lab=S1B}
N 100 20 50 20 {lab=S1}
C {lab_pin.sym} 50 20 0 0 {name=l36 sig_type=std_logic lab=S1}
N 100 40 50 40 {lab=VSS}
C {lab_pin.sym} 50 40 0 0 {name=l37 sig_type=std_logic lab=VSS}
N 400 0 450 0 {lab=OUT}
C {lab_pin.sym} 450 0 0 1 {name=l38 sig_type=std_logic lab=OUT}
C {tgate.sym} 250 200 0 0 {name=xf}
N 100 160 50 160 {lab=VDD}
C {lab_pin.sym} 50 160 0 0 {name=l39 sig_type=std_logic lab=VDD}
N 100 180 50 180 {lab=m23}
C {lab_pin.sym} 50 180 0 0 {name=l40 sig_type=std_logic lab=m23}
N 100 200 50 200 {lab=S1}
C {lab_pin.sym} 50 200 0 0 {name=l41 sig_type=std_logic lab=S1}
N 100 220 50 220 {lab=S1B}
C {lab_pin.sym} 50 220 0 0 {name=l42 sig_type=std_logic lab=S1B}
N 100 240 50 240 {lab=VSS}
C {lab_pin.sym} 50 240 0 0 {name=l43 sig_type=std_logic lab=VSS}
N 400 200 450 200 {lab=OUT}
C {lab_pin.sym} 450 200 0 1 {name=l44 sig_type=std_logic lab=OUT}
C {ipin.sym} -1000 -400 0 0 {name=p_VDD lab=VDD}
N -1000 -400 -970 -400 {lab=VDD}
C {lab_pin.sym} -970 -400 0 1 {name=l45 sig_type=std_logic lab=VDD}
C {ipin.sym} -1000 -360 0 0 {name=p_IN0 lab=IN0}
N -1000 -360 -970 -360 {lab=IN0}
C {lab_pin.sym} -970 -360 0 1 {name=l46 sig_type=std_logic lab=IN0}
C {ipin.sym} -1000 -320 0 0 {name=p_IN1 lab=IN1}
N -1000 -320 -970 -320 {lab=IN1}
C {lab_pin.sym} -970 -320 0 1 {name=l47 sig_type=std_logic lab=IN1}
C {ipin.sym} -1000 -280 0 0 {name=p_IN2 lab=IN2}
N -1000 -280 -970 -280 {lab=IN2}
C {lab_pin.sym} -970 -280 0 1 {name=l48 sig_type=std_logic lab=IN2}
C {ipin.sym} -1000 -240 0 0 {name=p_IN3 lab=IN3}
N -1000 -240 -970 -240 {lab=IN3}
C {lab_pin.sym} -970 -240 0 1 {name=l49 sig_type=std_logic lab=IN3}
C {ipin.sym} -1000 -200 0 0 {name=p_S0 lab=S0}
N -1000 -200 -970 -200 {lab=S0}
C {lab_pin.sym} -970 -200 0 1 {name=l50 sig_type=std_logic lab=S0}
C {ipin.sym} -1000 -160 0 0 {name=p_S1 lab=S1}
N -1000 -160 -970 -160 {lab=S1}
C {lab_pin.sym} -970 -160 0 1 {name=l51 sig_type=std_logic lab=S1}
C {ipin.sym} -1000 -120 0 0 {name=p_VSS lab=VSS}
N -1000 -120 -970 -120 {lab=VSS}
C {lab_pin.sym} -970 -120 0 1 {name=l52 sig_type=std_logic lab=VSS}
C {iopin.sym} 900 -400 0 0 {name=p_OUT lab=OUT}
N 870 -400 900 -400 {lab=OUT}
C {lab_pin.sym} 870 -400 0 0 {name=l53 sig_type=std_logic lab=OUT}
