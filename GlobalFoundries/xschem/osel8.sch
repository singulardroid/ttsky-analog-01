v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {osel8  -  output selector: Y[7:0] = group G2 G1 G0 of 8 event lines (groups 0..6, group 7 = 0), buffered} -400 -700 0 0 0.6 0.6 {layer=4}
T {Per output bit: 8:1 transmission-gate tree (4 + 2 + 1) + two inverters as a CMOS driver for the uo_out pin.} -400 -640 0 0 0.3 0.3 {}
C {inv.sym} -1800 -900 0 0 {name=xs0}
N -1950 -920 -2000 -920 {lab=VDD}
C {lab_pin.sym} -2000 -920 0 0 {name=l1 sig_type=std_logic lab=VDD}
N -1950 -900 -2000 -900 {lab=G0}
C {lab_pin.sym} -2000 -900 0 0 {name=l2 sig_type=std_logic lab=G0}
N -1950 -880 -2000 -880 {lab=VSS}
C {lab_pin.sym} -2000 -880 0 0 {name=l3 sig_type=std_logic lab=VSS}
N -1650 -900 -1600 -900 {lab=G0B}
C {lab_pin.sym} -1600 -900 0 1 {name=l4 sig_type=std_logic lab=G0B}
C {inv.sym} -1300 -900 0 0 {name=xs1}
N -1450 -920 -1500 -920 {lab=VDD}
C {lab_pin.sym} -1500 -920 0 0 {name=l5 sig_type=std_logic lab=VDD}
N -1450 -900 -1500 -900 {lab=G1}
C {lab_pin.sym} -1500 -900 0 0 {name=l6 sig_type=std_logic lab=G1}
N -1450 -880 -1500 -880 {lab=VSS}
C {lab_pin.sym} -1500 -880 0 0 {name=l7 sig_type=std_logic lab=VSS}
N -1150 -900 -1100 -900 {lab=G1B}
C {lab_pin.sym} -1100 -900 0 1 {name=l8 sig_type=std_logic lab=G1B}
C {inv.sym} -800 -900 0 0 {name=xs2}
N -950 -920 -1000 -920 {lab=VDD}
C {lab_pin.sym} -1000 -920 0 0 {name=l9 sig_type=std_logic lab=VDD}
N -950 -900 -1000 -900 {lab=G2}
C {lab_pin.sym} -1000 -900 0 0 {name=l10 sig_type=std_logic lab=G2}
N -950 -880 -1000 -880 {lab=VSS}
C {lab_pin.sym} -1000 -880 0 0 {name=l11 sig_type=std_logic lab=VSS}
N -650 -900 -600 -900 {lab=G2B}
C {lab_pin.sym} -600 -900 0 1 {name=l12 sig_type=std_logic lab=G2B}
C {tgate.sym} -1800 -600 0 0 {name=xa0_0}
N -1950 -640 -2000 -640 {lab=VDD}
C {lab_pin.sym} -2000 -640 0 0 {name=l13 sig_type=std_logic lab=VDD}
N -1950 -620 -2000 -620 {lab=I0_0}
C {lab_pin.sym} -2000 -620 0 0 {name=l14 sig_type=std_logic lab=I0_0}
N -1950 -600 -2000 -600 {lab=G0B}
C {lab_pin.sym} -2000 -600 0 0 {name=l15 sig_type=std_logic lab=G0B}
N -1950 -580 -2000 -580 {lab=G0}
C {lab_pin.sym} -2000 -580 0 0 {name=l16 sig_type=std_logic lab=G0}
N -1950 -560 -2000 -560 {lab=VSS}
C {lab_pin.sym} -2000 -560 0 0 {name=l17 sig_type=std_logic lab=VSS}
N -1650 -600 -1600 -600 {lab=p0_0}
C {lab_pin.sym} -1600 -600 0 1 {name=l18 sig_type=std_logic lab=p0_0}
C {tgate.sym} -1800 -440 0 0 {name=xb0_0}
N -1950 -480 -2000 -480 {lab=VDD}
C {lab_pin.sym} -2000 -480 0 0 {name=l19 sig_type=std_logic lab=VDD}
N -1950 -460 -2000 -460 {lab=I1_0}
C {lab_pin.sym} -2000 -460 0 0 {name=l20 sig_type=std_logic lab=I1_0}
N -1950 -440 -2000 -440 {lab=G0}
C {lab_pin.sym} -2000 -440 0 0 {name=l21 sig_type=std_logic lab=G0}
N -1950 -420 -2000 -420 {lab=G0B}
C {lab_pin.sym} -2000 -420 0 0 {name=l22 sig_type=std_logic lab=G0B}
N -1950 -400 -2000 -400 {lab=VSS}
C {lab_pin.sym} -2000 -400 0 0 {name=l23 sig_type=std_logic lab=VSS}
N -1650 -440 -1600 -440 {lab=p0_0}
C {lab_pin.sym} -1600 -440 0 1 {name=l24 sig_type=std_logic lab=p0_0}
C {tgate.sym} -1350 -600 0 0 {name=xa0_1}
N -1500 -640 -1550 -640 {lab=VDD}
C {lab_pin.sym} -1550 -640 0 0 {name=l25 sig_type=std_logic lab=VDD}
N -1500 -620 -1550 -620 {lab=I2_0}
C {lab_pin.sym} -1550 -620 0 0 {name=l26 sig_type=std_logic lab=I2_0}
N -1500 -600 -1550 -600 {lab=G0B}
C {lab_pin.sym} -1550 -600 0 0 {name=l27 sig_type=std_logic lab=G0B}
N -1500 -580 -1550 -580 {lab=G0}
C {lab_pin.sym} -1550 -580 0 0 {name=l28 sig_type=std_logic lab=G0}
N -1500 -560 -1550 -560 {lab=VSS}
C {lab_pin.sym} -1550 -560 0 0 {name=l29 sig_type=std_logic lab=VSS}
N -1200 -600 -1150 -600 {lab=p0_1}
C {lab_pin.sym} -1150 -600 0 1 {name=l30 sig_type=std_logic lab=p0_1}
C {tgate.sym} -1350 -440 0 0 {name=xb0_1}
N -1500 -480 -1550 -480 {lab=VDD}
C {lab_pin.sym} -1550 -480 0 0 {name=l31 sig_type=std_logic lab=VDD}
N -1500 -460 -1550 -460 {lab=I3_0}
C {lab_pin.sym} -1550 -460 0 0 {name=l32 sig_type=std_logic lab=I3_0}
N -1500 -440 -1550 -440 {lab=G0}
C {lab_pin.sym} -1550 -440 0 0 {name=l33 sig_type=std_logic lab=G0}
N -1500 -420 -1550 -420 {lab=G0B}
C {lab_pin.sym} -1550 -420 0 0 {name=l34 sig_type=std_logic lab=G0B}
N -1500 -400 -1550 -400 {lab=VSS}
C {lab_pin.sym} -1550 -400 0 0 {name=l35 sig_type=std_logic lab=VSS}
N -1200 -440 -1150 -440 {lab=p0_1}
C {lab_pin.sym} -1150 -440 0 1 {name=l36 sig_type=std_logic lab=p0_1}
C {tgate.sym} -900 -600 0 0 {name=xa0_2}
N -1050 -640 -1100 -640 {lab=VDD}
C {lab_pin.sym} -1100 -640 0 0 {name=l37 sig_type=std_logic lab=VDD}
N -1050 -620 -1100 -620 {lab=I4_0}
C {lab_pin.sym} -1100 -620 0 0 {name=l38 sig_type=std_logic lab=I4_0}
N -1050 -600 -1100 -600 {lab=G0B}
C {lab_pin.sym} -1100 -600 0 0 {name=l39 sig_type=std_logic lab=G0B}
N -1050 -580 -1100 -580 {lab=G0}
C {lab_pin.sym} -1100 -580 0 0 {name=l40 sig_type=std_logic lab=G0}
N -1050 -560 -1100 -560 {lab=VSS}
C {lab_pin.sym} -1100 -560 0 0 {name=l41 sig_type=std_logic lab=VSS}
N -750 -600 -700 -600 {lab=p0_2}
C {lab_pin.sym} -700 -600 0 1 {name=l42 sig_type=std_logic lab=p0_2}
C {tgate.sym} -900 -440 0 0 {name=xb0_2}
N -1050 -480 -1100 -480 {lab=VDD}
C {lab_pin.sym} -1100 -480 0 0 {name=l43 sig_type=std_logic lab=VDD}
N -1050 -460 -1100 -460 {lab=I5_0}
C {lab_pin.sym} -1100 -460 0 0 {name=l44 sig_type=std_logic lab=I5_0}
N -1050 -440 -1100 -440 {lab=G0}
C {lab_pin.sym} -1100 -440 0 0 {name=l45 sig_type=std_logic lab=G0}
N -1050 -420 -1100 -420 {lab=G0B}
C {lab_pin.sym} -1100 -420 0 0 {name=l46 sig_type=std_logic lab=G0B}
N -1050 -400 -1100 -400 {lab=VSS}
C {lab_pin.sym} -1100 -400 0 0 {name=l47 sig_type=std_logic lab=VSS}
N -750 -440 -700 -440 {lab=p0_2}
C {lab_pin.sym} -700 -440 0 1 {name=l48 sig_type=std_logic lab=p0_2}
C {tgate.sym} -450 -600 0 0 {name=xa0_3}
N -600 -640 -650 -640 {lab=VDD}
C {lab_pin.sym} -650 -640 0 0 {name=l49 sig_type=std_logic lab=VDD}
N -600 -620 -650 -620 {lab=I6_0}
C {lab_pin.sym} -650 -620 0 0 {name=l50 sig_type=std_logic lab=I6_0}
N -600 -600 -650 -600 {lab=G0B}
C {lab_pin.sym} -650 -600 0 0 {name=l51 sig_type=std_logic lab=G0B}
N -600 -580 -650 -580 {lab=G0}
C {lab_pin.sym} -650 -580 0 0 {name=l52 sig_type=std_logic lab=G0}
N -600 -560 -650 -560 {lab=VSS}
C {lab_pin.sym} -650 -560 0 0 {name=l53 sig_type=std_logic lab=VSS}
N -300 -600 -250 -600 {lab=p0_3}
C {lab_pin.sym} -250 -600 0 1 {name=l54 sig_type=std_logic lab=p0_3}
C {tgate.sym} -450 -440 0 0 {name=xb0_3}
N -600 -480 -650 -480 {lab=VDD}
C {lab_pin.sym} -650 -480 0 0 {name=l55 sig_type=std_logic lab=VDD}
N -600 -460 -650 -460 {lab=VSS}
C {lab_pin.sym} -650 -460 0 0 {name=l56 sig_type=std_logic lab=VSS}
N -600 -440 -650 -440 {lab=G0}
C {lab_pin.sym} -650 -440 0 0 {name=l57 sig_type=std_logic lab=G0}
N -600 -420 -650 -420 {lab=G0B}
C {lab_pin.sym} -650 -420 0 0 {name=l58 sig_type=std_logic lab=G0B}
N -600 -400 -650 -400 {lab=VSS}
C {lab_pin.sym} -650 -400 0 0 {name=l59 sig_type=std_logic lab=VSS}
N -300 -440 -250 -440 {lab=p0_3}
C {lab_pin.sym} -250 -440 0 1 {name=l60 sig_type=std_logic lab=p0_3}
C {tgate.sym} 100 -600 0 0 {name=xc0_0}
N -50 -640 -100 -640 {lab=VDD}
C {lab_pin.sym} -100 -640 0 0 {name=l61 sig_type=std_logic lab=VDD}
N -50 -620 -100 -620 {lab=p0_0}
C {lab_pin.sym} -100 -620 0 0 {name=l62 sig_type=std_logic lab=p0_0}
N -50 -600 -100 -600 {lab=G1B}
C {lab_pin.sym} -100 -600 0 0 {name=l63 sig_type=std_logic lab=G1B}
N -50 -580 -100 -580 {lab=G1}
C {lab_pin.sym} -100 -580 0 0 {name=l64 sig_type=std_logic lab=G1}
N -50 -560 -100 -560 {lab=VSS}
C {lab_pin.sym} -100 -560 0 0 {name=l65 sig_type=std_logic lab=VSS}
N 250 -600 300 -600 {lab=q0_0}
C {lab_pin.sym} 300 -600 0 1 {name=l66 sig_type=std_logic lab=q0_0}
C {tgate.sym} 100 -440 0 0 {name=xd0_0}
N -50 -480 -100 -480 {lab=VDD}
C {lab_pin.sym} -100 -480 0 0 {name=l67 sig_type=std_logic lab=VDD}
N -50 -460 -100 -460 {lab=p0_1}
C {lab_pin.sym} -100 -460 0 0 {name=l68 sig_type=std_logic lab=p0_1}
N -50 -440 -100 -440 {lab=G1}
C {lab_pin.sym} -100 -440 0 0 {name=l69 sig_type=std_logic lab=G1}
N -50 -420 -100 -420 {lab=G1B}
C {lab_pin.sym} -100 -420 0 0 {name=l70 sig_type=std_logic lab=G1B}
N -50 -400 -100 -400 {lab=VSS}
C {lab_pin.sym} -100 -400 0 0 {name=l71 sig_type=std_logic lab=VSS}
N 250 -440 300 -440 {lab=q0_0}
C {lab_pin.sym} 300 -440 0 1 {name=l72 sig_type=std_logic lab=q0_0}
C {tgate.sym} 550 -600 0 0 {name=xc0_1}
N 400 -640 350 -640 {lab=VDD}
C {lab_pin.sym} 350 -640 0 0 {name=l73 sig_type=std_logic lab=VDD}
N 400 -620 350 -620 {lab=p0_2}
C {lab_pin.sym} 350 -620 0 0 {name=l74 sig_type=std_logic lab=p0_2}
N 400 -600 350 -600 {lab=G1B}
C {lab_pin.sym} 350 -600 0 0 {name=l75 sig_type=std_logic lab=G1B}
N 400 -580 350 -580 {lab=G1}
C {lab_pin.sym} 350 -580 0 0 {name=l76 sig_type=std_logic lab=G1}
N 400 -560 350 -560 {lab=VSS}
C {lab_pin.sym} 350 -560 0 0 {name=l77 sig_type=std_logic lab=VSS}
N 700 -600 750 -600 {lab=q0_1}
C {lab_pin.sym} 750 -600 0 1 {name=l78 sig_type=std_logic lab=q0_1}
C {tgate.sym} 550 -440 0 0 {name=xd0_1}
N 400 -480 350 -480 {lab=VDD}
C {lab_pin.sym} 350 -480 0 0 {name=l79 sig_type=std_logic lab=VDD}
N 400 -460 350 -460 {lab=p0_3}
C {lab_pin.sym} 350 -460 0 0 {name=l80 sig_type=std_logic lab=p0_3}
N 400 -440 350 -440 {lab=G1}
C {lab_pin.sym} 350 -440 0 0 {name=l81 sig_type=std_logic lab=G1}
N 400 -420 350 -420 {lab=G1B}
C {lab_pin.sym} 350 -420 0 0 {name=l82 sig_type=std_logic lab=G1B}
N 400 -400 350 -400 {lab=VSS}
C {lab_pin.sym} 350 -400 0 0 {name=l83 sig_type=std_logic lab=VSS}
N 700 -440 750 -440 {lab=q0_1}
C {lab_pin.sym} 750 -440 0 1 {name=l84 sig_type=std_logic lab=q0_1}
C {tgate.sym} 1100 -600 0 0 {name=xe0}
N 950 -640 900 -640 {lab=VDD}
C {lab_pin.sym} 900 -640 0 0 {name=l85 sig_type=std_logic lab=VDD}
N 950 -620 900 -620 {lab=q0_0}
C {lab_pin.sym} 900 -620 0 0 {name=l86 sig_type=std_logic lab=q0_0}
N 950 -600 900 -600 {lab=G2B}
C {lab_pin.sym} 900 -600 0 0 {name=l87 sig_type=std_logic lab=G2B}
N 950 -580 900 -580 {lab=G2}
C {lab_pin.sym} 900 -580 0 0 {name=l88 sig_type=std_logic lab=G2}
N 950 -560 900 -560 {lab=VSS}
C {lab_pin.sym} 900 -560 0 0 {name=l89 sig_type=std_logic lab=VSS}
N 1250 -600 1300 -600 {lab=r0}
C {lab_pin.sym} 1300 -600 0 1 {name=l90 sig_type=std_logic lab=r0}
C {tgate.sym} 1100 -440 0 0 {name=xf0}
N 950 -480 900 -480 {lab=VDD}
C {lab_pin.sym} 900 -480 0 0 {name=l91 sig_type=std_logic lab=VDD}
N 950 -460 900 -460 {lab=q0_1}
C {lab_pin.sym} 900 -460 0 0 {name=l92 sig_type=std_logic lab=q0_1}
N 950 -440 900 -440 {lab=G2}
C {lab_pin.sym} 900 -440 0 0 {name=l93 sig_type=std_logic lab=G2}
N 950 -420 900 -420 {lab=G2B}
C {lab_pin.sym} 900 -420 0 0 {name=l94 sig_type=std_logic lab=G2B}
N 950 -400 900 -400 {lab=VSS}
C {lab_pin.sym} 900 -400 0 0 {name=l95 sig_type=std_logic lab=VSS}
N 1250 -440 1300 -440 {lab=r0}
C {lab_pin.sym} 1300 -440 0 1 {name=l96 sig_type=std_logic lab=r0}
C {inv.sym} 1600 -600 0 0 {name=xi0}
N 1450 -620 1400 -620 {lab=VDD}
C {lab_pin.sym} 1400 -620 0 0 {name=l97 sig_type=std_logic lab=VDD}
N 1450 -600 1400 -600 {lab=r0}
C {lab_pin.sym} 1400 -600 0 0 {name=l98 sig_type=std_logic lab=r0}
N 1450 -580 1400 -580 {lab=VSS}
C {lab_pin.sym} 1400 -580 0 0 {name=l99 sig_type=std_logic lab=VSS}
N 1750 -600 1800 -600 {lab=rb0}
C {lab_pin.sym} 1800 -600 0 1 {name=l100 sig_type=std_logic lab=rb0}
C {inv.sym} 2100 -600 0 0 {name=xj0}
N 1950 -620 1900 -620 {lab=VDD}
C {lab_pin.sym} 1900 -620 0 0 {name=l101 sig_type=std_logic lab=VDD}
N 1950 -600 1900 -600 {lab=rb0}
C {lab_pin.sym} 1900 -600 0 0 {name=l102 sig_type=std_logic lab=rb0}
N 1950 -580 1900 -580 {lab=VSS}
C {lab_pin.sym} 1900 -580 0 0 {name=l103 sig_type=std_logic lab=VSS}
N 2250 -600 2300 -600 {lab=Y0}
C {lab_pin.sym} 2300 -600 0 1 {name=l104 sig_type=std_logic lab=Y0}
C {tgate.sym} -1800 -260 0 0 {name=xa1_0}
N -1950 -300 -2000 -300 {lab=VDD}
C {lab_pin.sym} -2000 -300 0 0 {name=l105 sig_type=std_logic lab=VDD}
N -1950 -280 -2000 -280 {lab=I0_1}
C {lab_pin.sym} -2000 -280 0 0 {name=l106 sig_type=std_logic lab=I0_1}
N -1950 -260 -2000 -260 {lab=G0B}
C {lab_pin.sym} -2000 -260 0 0 {name=l107 sig_type=std_logic lab=G0B}
N -1950 -240 -2000 -240 {lab=G0}
C {lab_pin.sym} -2000 -240 0 0 {name=l108 sig_type=std_logic lab=G0}
N -1950 -220 -2000 -220 {lab=VSS}
C {lab_pin.sym} -2000 -220 0 0 {name=l109 sig_type=std_logic lab=VSS}
N -1650 -260 -1600 -260 {lab=p1_0}
C {lab_pin.sym} -1600 -260 0 1 {name=l110 sig_type=std_logic lab=p1_0}
C {tgate.sym} -1800 -100 0 0 {name=xb1_0}
N -1950 -140 -2000 -140 {lab=VDD}
C {lab_pin.sym} -2000 -140 0 0 {name=l111 sig_type=std_logic lab=VDD}
N -1950 -120 -2000 -120 {lab=I1_1}
C {lab_pin.sym} -2000 -120 0 0 {name=l112 sig_type=std_logic lab=I1_1}
N -1950 -100 -2000 -100 {lab=G0}
C {lab_pin.sym} -2000 -100 0 0 {name=l113 sig_type=std_logic lab=G0}
N -1950 -80 -2000 -80 {lab=G0B}
C {lab_pin.sym} -2000 -80 0 0 {name=l114 sig_type=std_logic lab=G0B}
N -1950 -60 -2000 -60 {lab=VSS}
C {lab_pin.sym} -2000 -60 0 0 {name=l115 sig_type=std_logic lab=VSS}
N -1650 -100 -1600 -100 {lab=p1_0}
C {lab_pin.sym} -1600 -100 0 1 {name=l116 sig_type=std_logic lab=p1_0}
C {tgate.sym} -1350 -260 0 0 {name=xa1_1}
N -1500 -300 -1550 -300 {lab=VDD}
C {lab_pin.sym} -1550 -300 0 0 {name=l117 sig_type=std_logic lab=VDD}
N -1500 -280 -1550 -280 {lab=I2_1}
C {lab_pin.sym} -1550 -280 0 0 {name=l118 sig_type=std_logic lab=I2_1}
N -1500 -260 -1550 -260 {lab=G0B}
C {lab_pin.sym} -1550 -260 0 0 {name=l119 sig_type=std_logic lab=G0B}
N -1500 -240 -1550 -240 {lab=G0}
C {lab_pin.sym} -1550 -240 0 0 {name=l120 sig_type=std_logic lab=G0}
N -1500 -220 -1550 -220 {lab=VSS}
C {lab_pin.sym} -1550 -220 0 0 {name=l121 sig_type=std_logic lab=VSS}
N -1200 -260 -1150 -260 {lab=p1_1}
C {lab_pin.sym} -1150 -260 0 1 {name=l122 sig_type=std_logic lab=p1_1}
C {tgate.sym} -1350 -100 0 0 {name=xb1_1}
N -1500 -140 -1550 -140 {lab=VDD}
C {lab_pin.sym} -1550 -140 0 0 {name=l123 sig_type=std_logic lab=VDD}
N -1500 -120 -1550 -120 {lab=I3_1}
C {lab_pin.sym} -1550 -120 0 0 {name=l124 sig_type=std_logic lab=I3_1}
N -1500 -100 -1550 -100 {lab=G0}
C {lab_pin.sym} -1550 -100 0 0 {name=l125 sig_type=std_logic lab=G0}
N -1500 -80 -1550 -80 {lab=G0B}
C {lab_pin.sym} -1550 -80 0 0 {name=l126 sig_type=std_logic lab=G0B}
N -1500 -60 -1550 -60 {lab=VSS}
C {lab_pin.sym} -1550 -60 0 0 {name=l127 sig_type=std_logic lab=VSS}
N -1200 -100 -1150 -100 {lab=p1_1}
C {lab_pin.sym} -1150 -100 0 1 {name=l128 sig_type=std_logic lab=p1_1}
C {tgate.sym} -900 -260 0 0 {name=xa1_2}
N -1050 -300 -1100 -300 {lab=VDD}
C {lab_pin.sym} -1100 -300 0 0 {name=l129 sig_type=std_logic lab=VDD}
N -1050 -280 -1100 -280 {lab=I4_1}
C {lab_pin.sym} -1100 -280 0 0 {name=l130 sig_type=std_logic lab=I4_1}
N -1050 -260 -1100 -260 {lab=G0B}
C {lab_pin.sym} -1100 -260 0 0 {name=l131 sig_type=std_logic lab=G0B}
N -1050 -240 -1100 -240 {lab=G0}
C {lab_pin.sym} -1100 -240 0 0 {name=l132 sig_type=std_logic lab=G0}
N -1050 -220 -1100 -220 {lab=VSS}
C {lab_pin.sym} -1100 -220 0 0 {name=l133 sig_type=std_logic lab=VSS}
N -750 -260 -700 -260 {lab=p1_2}
C {lab_pin.sym} -700 -260 0 1 {name=l134 sig_type=std_logic lab=p1_2}
C {tgate.sym} -900 -100 0 0 {name=xb1_2}
N -1050 -140 -1100 -140 {lab=VDD}
C {lab_pin.sym} -1100 -140 0 0 {name=l135 sig_type=std_logic lab=VDD}
N -1050 -120 -1100 -120 {lab=I5_1}
C {lab_pin.sym} -1100 -120 0 0 {name=l136 sig_type=std_logic lab=I5_1}
N -1050 -100 -1100 -100 {lab=G0}
C {lab_pin.sym} -1100 -100 0 0 {name=l137 sig_type=std_logic lab=G0}
N -1050 -80 -1100 -80 {lab=G0B}
C {lab_pin.sym} -1100 -80 0 0 {name=l138 sig_type=std_logic lab=G0B}
N -1050 -60 -1100 -60 {lab=VSS}
C {lab_pin.sym} -1100 -60 0 0 {name=l139 sig_type=std_logic lab=VSS}
N -750 -100 -700 -100 {lab=p1_2}
C {lab_pin.sym} -700 -100 0 1 {name=l140 sig_type=std_logic lab=p1_2}
C {tgate.sym} -450 -260 0 0 {name=xa1_3}
N -600 -300 -650 -300 {lab=VDD}
C {lab_pin.sym} -650 -300 0 0 {name=l141 sig_type=std_logic lab=VDD}
N -600 -280 -650 -280 {lab=I6_1}
C {lab_pin.sym} -650 -280 0 0 {name=l142 sig_type=std_logic lab=I6_1}
N -600 -260 -650 -260 {lab=G0B}
C {lab_pin.sym} -650 -260 0 0 {name=l143 sig_type=std_logic lab=G0B}
N -600 -240 -650 -240 {lab=G0}
C {lab_pin.sym} -650 -240 0 0 {name=l144 sig_type=std_logic lab=G0}
N -600 -220 -650 -220 {lab=VSS}
C {lab_pin.sym} -650 -220 0 0 {name=l145 sig_type=std_logic lab=VSS}
N -300 -260 -250 -260 {lab=p1_3}
C {lab_pin.sym} -250 -260 0 1 {name=l146 sig_type=std_logic lab=p1_3}
C {tgate.sym} -450 -100 0 0 {name=xb1_3}
N -600 -140 -650 -140 {lab=VDD}
C {lab_pin.sym} -650 -140 0 0 {name=l147 sig_type=std_logic lab=VDD}
N -600 -120 -650 -120 {lab=VSS}
C {lab_pin.sym} -650 -120 0 0 {name=l148 sig_type=std_logic lab=VSS}
N -600 -100 -650 -100 {lab=G0}
C {lab_pin.sym} -650 -100 0 0 {name=l149 sig_type=std_logic lab=G0}
N -600 -80 -650 -80 {lab=G0B}
C {lab_pin.sym} -650 -80 0 0 {name=l150 sig_type=std_logic lab=G0B}
N -600 -60 -650 -60 {lab=VSS}
C {lab_pin.sym} -650 -60 0 0 {name=l151 sig_type=std_logic lab=VSS}
N -300 -100 -250 -100 {lab=p1_3}
C {lab_pin.sym} -250 -100 0 1 {name=l152 sig_type=std_logic lab=p1_3}
C {tgate.sym} 100 -260 0 0 {name=xc1_0}
N -50 -300 -100 -300 {lab=VDD}
C {lab_pin.sym} -100 -300 0 0 {name=l153 sig_type=std_logic lab=VDD}
N -50 -280 -100 -280 {lab=p1_0}
C {lab_pin.sym} -100 -280 0 0 {name=l154 sig_type=std_logic lab=p1_0}
N -50 -260 -100 -260 {lab=G1B}
C {lab_pin.sym} -100 -260 0 0 {name=l155 sig_type=std_logic lab=G1B}
N -50 -240 -100 -240 {lab=G1}
C {lab_pin.sym} -100 -240 0 0 {name=l156 sig_type=std_logic lab=G1}
N -50 -220 -100 -220 {lab=VSS}
C {lab_pin.sym} -100 -220 0 0 {name=l157 sig_type=std_logic lab=VSS}
N 250 -260 300 -260 {lab=q1_0}
C {lab_pin.sym} 300 -260 0 1 {name=l158 sig_type=std_logic lab=q1_0}
C {tgate.sym} 100 -100 0 0 {name=xd1_0}
N -50 -140 -100 -140 {lab=VDD}
C {lab_pin.sym} -100 -140 0 0 {name=l159 sig_type=std_logic lab=VDD}
N -50 -120 -100 -120 {lab=p1_1}
C {lab_pin.sym} -100 -120 0 0 {name=l160 sig_type=std_logic lab=p1_1}
N -50 -100 -100 -100 {lab=G1}
C {lab_pin.sym} -100 -100 0 0 {name=l161 sig_type=std_logic lab=G1}
N -50 -80 -100 -80 {lab=G1B}
C {lab_pin.sym} -100 -80 0 0 {name=l162 sig_type=std_logic lab=G1B}
N -50 -60 -100 -60 {lab=VSS}
C {lab_pin.sym} -100 -60 0 0 {name=l163 sig_type=std_logic lab=VSS}
N 250 -100 300 -100 {lab=q1_0}
C {lab_pin.sym} 300 -100 0 1 {name=l164 sig_type=std_logic lab=q1_0}
C {tgate.sym} 550 -260 0 0 {name=xc1_1}
N 400 -300 350 -300 {lab=VDD}
C {lab_pin.sym} 350 -300 0 0 {name=l165 sig_type=std_logic lab=VDD}
N 400 -280 350 -280 {lab=p1_2}
C {lab_pin.sym} 350 -280 0 0 {name=l166 sig_type=std_logic lab=p1_2}
N 400 -260 350 -260 {lab=G1B}
C {lab_pin.sym} 350 -260 0 0 {name=l167 sig_type=std_logic lab=G1B}
N 400 -240 350 -240 {lab=G1}
C {lab_pin.sym} 350 -240 0 0 {name=l168 sig_type=std_logic lab=G1}
N 400 -220 350 -220 {lab=VSS}
C {lab_pin.sym} 350 -220 0 0 {name=l169 sig_type=std_logic lab=VSS}
N 700 -260 750 -260 {lab=q1_1}
C {lab_pin.sym} 750 -260 0 1 {name=l170 sig_type=std_logic lab=q1_1}
C {tgate.sym} 550 -100 0 0 {name=xd1_1}
N 400 -140 350 -140 {lab=VDD}
C {lab_pin.sym} 350 -140 0 0 {name=l171 sig_type=std_logic lab=VDD}
N 400 -120 350 -120 {lab=p1_3}
C {lab_pin.sym} 350 -120 0 0 {name=l172 sig_type=std_logic lab=p1_3}
N 400 -100 350 -100 {lab=G1}
C {lab_pin.sym} 350 -100 0 0 {name=l173 sig_type=std_logic lab=G1}
N 400 -80 350 -80 {lab=G1B}
C {lab_pin.sym} 350 -80 0 0 {name=l174 sig_type=std_logic lab=G1B}
N 400 -60 350 -60 {lab=VSS}
C {lab_pin.sym} 350 -60 0 0 {name=l175 sig_type=std_logic lab=VSS}
N 700 -100 750 -100 {lab=q1_1}
C {lab_pin.sym} 750 -100 0 1 {name=l176 sig_type=std_logic lab=q1_1}
C {tgate.sym} 1100 -260 0 0 {name=xe1}
N 950 -300 900 -300 {lab=VDD}
C {lab_pin.sym} 900 -300 0 0 {name=l177 sig_type=std_logic lab=VDD}
N 950 -280 900 -280 {lab=q1_0}
C {lab_pin.sym} 900 -280 0 0 {name=l178 sig_type=std_logic lab=q1_0}
N 950 -260 900 -260 {lab=G2B}
C {lab_pin.sym} 900 -260 0 0 {name=l179 sig_type=std_logic lab=G2B}
N 950 -240 900 -240 {lab=G2}
C {lab_pin.sym} 900 -240 0 0 {name=l180 sig_type=std_logic lab=G2}
N 950 -220 900 -220 {lab=VSS}
C {lab_pin.sym} 900 -220 0 0 {name=l181 sig_type=std_logic lab=VSS}
N 1250 -260 1300 -260 {lab=r1}
C {lab_pin.sym} 1300 -260 0 1 {name=l182 sig_type=std_logic lab=r1}
C {tgate.sym} 1100 -100 0 0 {name=xf1}
N 950 -140 900 -140 {lab=VDD}
C {lab_pin.sym} 900 -140 0 0 {name=l183 sig_type=std_logic lab=VDD}
N 950 -120 900 -120 {lab=q1_1}
C {lab_pin.sym} 900 -120 0 0 {name=l184 sig_type=std_logic lab=q1_1}
N 950 -100 900 -100 {lab=G2}
C {lab_pin.sym} 900 -100 0 0 {name=l185 sig_type=std_logic lab=G2}
N 950 -80 900 -80 {lab=G2B}
C {lab_pin.sym} 900 -80 0 0 {name=l186 sig_type=std_logic lab=G2B}
N 950 -60 900 -60 {lab=VSS}
C {lab_pin.sym} 900 -60 0 0 {name=l187 sig_type=std_logic lab=VSS}
N 1250 -100 1300 -100 {lab=r1}
C {lab_pin.sym} 1300 -100 0 1 {name=l188 sig_type=std_logic lab=r1}
C {inv.sym} 1600 -260 0 0 {name=xi1}
N 1450 -280 1400 -280 {lab=VDD}
C {lab_pin.sym} 1400 -280 0 0 {name=l189 sig_type=std_logic lab=VDD}
N 1450 -260 1400 -260 {lab=r1}
C {lab_pin.sym} 1400 -260 0 0 {name=l190 sig_type=std_logic lab=r1}
N 1450 -240 1400 -240 {lab=VSS}
C {lab_pin.sym} 1400 -240 0 0 {name=l191 sig_type=std_logic lab=VSS}
N 1750 -260 1800 -260 {lab=rb1}
C {lab_pin.sym} 1800 -260 0 1 {name=l192 sig_type=std_logic lab=rb1}
C {inv.sym} 2100 -260 0 0 {name=xj1}
N 1950 -280 1900 -280 {lab=VDD}
C {lab_pin.sym} 1900 -280 0 0 {name=l193 sig_type=std_logic lab=VDD}
N 1950 -260 1900 -260 {lab=rb1}
C {lab_pin.sym} 1900 -260 0 0 {name=l194 sig_type=std_logic lab=rb1}
N 1950 -240 1900 -240 {lab=VSS}
C {lab_pin.sym} 1900 -240 0 0 {name=l195 sig_type=std_logic lab=VSS}
N 2250 -260 2300 -260 {lab=Y1}
C {lab_pin.sym} 2300 -260 0 1 {name=l196 sig_type=std_logic lab=Y1}
C {tgate.sym} -1800 80 0 0 {name=xa2_0}
N -1950 40 -2000 40 {lab=VDD}
C {lab_pin.sym} -2000 40 0 0 {name=l197 sig_type=std_logic lab=VDD}
N -1950 60 -2000 60 {lab=I0_2}
C {lab_pin.sym} -2000 60 0 0 {name=l198 sig_type=std_logic lab=I0_2}
N -1950 80 -2000 80 {lab=G0B}
C {lab_pin.sym} -2000 80 0 0 {name=l199 sig_type=std_logic lab=G0B}
N -1950 100 -2000 100 {lab=G0}
C {lab_pin.sym} -2000 100 0 0 {name=l200 sig_type=std_logic lab=G0}
N -1950 120 -2000 120 {lab=VSS}
C {lab_pin.sym} -2000 120 0 0 {name=l201 sig_type=std_logic lab=VSS}
N -1650 80 -1600 80 {lab=p2_0}
C {lab_pin.sym} -1600 80 0 1 {name=l202 sig_type=std_logic lab=p2_0}
C {tgate.sym} -1800 240 0 0 {name=xb2_0}
N -1950 200 -2000 200 {lab=VDD}
C {lab_pin.sym} -2000 200 0 0 {name=l203 sig_type=std_logic lab=VDD}
N -1950 220 -2000 220 {lab=I1_2}
C {lab_pin.sym} -2000 220 0 0 {name=l204 sig_type=std_logic lab=I1_2}
N -1950 240 -2000 240 {lab=G0}
C {lab_pin.sym} -2000 240 0 0 {name=l205 sig_type=std_logic lab=G0}
N -1950 260 -2000 260 {lab=G0B}
C {lab_pin.sym} -2000 260 0 0 {name=l206 sig_type=std_logic lab=G0B}
N -1950 280 -2000 280 {lab=VSS}
C {lab_pin.sym} -2000 280 0 0 {name=l207 sig_type=std_logic lab=VSS}
N -1650 240 -1600 240 {lab=p2_0}
C {lab_pin.sym} -1600 240 0 1 {name=l208 sig_type=std_logic lab=p2_0}
C {tgate.sym} -1350 80 0 0 {name=xa2_1}
N -1500 40 -1550 40 {lab=VDD}
C {lab_pin.sym} -1550 40 0 0 {name=l209 sig_type=std_logic lab=VDD}
N -1500 60 -1550 60 {lab=I2_2}
C {lab_pin.sym} -1550 60 0 0 {name=l210 sig_type=std_logic lab=I2_2}
N -1500 80 -1550 80 {lab=G0B}
C {lab_pin.sym} -1550 80 0 0 {name=l211 sig_type=std_logic lab=G0B}
N -1500 100 -1550 100 {lab=G0}
C {lab_pin.sym} -1550 100 0 0 {name=l212 sig_type=std_logic lab=G0}
N -1500 120 -1550 120 {lab=VSS}
C {lab_pin.sym} -1550 120 0 0 {name=l213 sig_type=std_logic lab=VSS}
N -1200 80 -1150 80 {lab=p2_1}
C {lab_pin.sym} -1150 80 0 1 {name=l214 sig_type=std_logic lab=p2_1}
C {tgate.sym} -1350 240 0 0 {name=xb2_1}
N -1500 200 -1550 200 {lab=VDD}
C {lab_pin.sym} -1550 200 0 0 {name=l215 sig_type=std_logic lab=VDD}
N -1500 220 -1550 220 {lab=I3_2}
C {lab_pin.sym} -1550 220 0 0 {name=l216 sig_type=std_logic lab=I3_2}
N -1500 240 -1550 240 {lab=G0}
C {lab_pin.sym} -1550 240 0 0 {name=l217 sig_type=std_logic lab=G0}
N -1500 260 -1550 260 {lab=G0B}
C {lab_pin.sym} -1550 260 0 0 {name=l218 sig_type=std_logic lab=G0B}
N -1500 280 -1550 280 {lab=VSS}
C {lab_pin.sym} -1550 280 0 0 {name=l219 sig_type=std_logic lab=VSS}
N -1200 240 -1150 240 {lab=p2_1}
C {lab_pin.sym} -1150 240 0 1 {name=l220 sig_type=std_logic lab=p2_1}
C {tgate.sym} -900 80 0 0 {name=xa2_2}
N -1050 40 -1100 40 {lab=VDD}
C {lab_pin.sym} -1100 40 0 0 {name=l221 sig_type=std_logic lab=VDD}
N -1050 60 -1100 60 {lab=I4_2}
C {lab_pin.sym} -1100 60 0 0 {name=l222 sig_type=std_logic lab=I4_2}
N -1050 80 -1100 80 {lab=G0B}
C {lab_pin.sym} -1100 80 0 0 {name=l223 sig_type=std_logic lab=G0B}
N -1050 100 -1100 100 {lab=G0}
C {lab_pin.sym} -1100 100 0 0 {name=l224 sig_type=std_logic lab=G0}
N -1050 120 -1100 120 {lab=VSS}
C {lab_pin.sym} -1100 120 0 0 {name=l225 sig_type=std_logic lab=VSS}
N -750 80 -700 80 {lab=p2_2}
C {lab_pin.sym} -700 80 0 1 {name=l226 sig_type=std_logic lab=p2_2}
C {tgate.sym} -900 240 0 0 {name=xb2_2}
N -1050 200 -1100 200 {lab=VDD}
C {lab_pin.sym} -1100 200 0 0 {name=l227 sig_type=std_logic lab=VDD}
N -1050 220 -1100 220 {lab=I5_2}
C {lab_pin.sym} -1100 220 0 0 {name=l228 sig_type=std_logic lab=I5_2}
N -1050 240 -1100 240 {lab=G0}
C {lab_pin.sym} -1100 240 0 0 {name=l229 sig_type=std_logic lab=G0}
N -1050 260 -1100 260 {lab=G0B}
C {lab_pin.sym} -1100 260 0 0 {name=l230 sig_type=std_logic lab=G0B}
N -1050 280 -1100 280 {lab=VSS}
C {lab_pin.sym} -1100 280 0 0 {name=l231 sig_type=std_logic lab=VSS}
N -750 240 -700 240 {lab=p2_2}
C {lab_pin.sym} -700 240 0 1 {name=l232 sig_type=std_logic lab=p2_2}
C {tgate.sym} -450 80 0 0 {name=xa2_3}
N -600 40 -650 40 {lab=VDD}
C {lab_pin.sym} -650 40 0 0 {name=l233 sig_type=std_logic lab=VDD}
N -600 60 -650 60 {lab=I6_2}
C {lab_pin.sym} -650 60 0 0 {name=l234 sig_type=std_logic lab=I6_2}
N -600 80 -650 80 {lab=G0B}
C {lab_pin.sym} -650 80 0 0 {name=l235 sig_type=std_logic lab=G0B}
N -600 100 -650 100 {lab=G0}
C {lab_pin.sym} -650 100 0 0 {name=l236 sig_type=std_logic lab=G0}
N -600 120 -650 120 {lab=VSS}
C {lab_pin.sym} -650 120 0 0 {name=l237 sig_type=std_logic lab=VSS}
N -300 80 -250 80 {lab=p2_3}
C {lab_pin.sym} -250 80 0 1 {name=l238 sig_type=std_logic lab=p2_3}
C {tgate.sym} -450 240 0 0 {name=xb2_3}
N -600 200 -650 200 {lab=VDD}
C {lab_pin.sym} -650 200 0 0 {name=l239 sig_type=std_logic lab=VDD}
N -600 220 -650 220 {lab=VSS}
C {lab_pin.sym} -650 220 0 0 {name=l240 sig_type=std_logic lab=VSS}
N -600 240 -650 240 {lab=G0}
C {lab_pin.sym} -650 240 0 0 {name=l241 sig_type=std_logic lab=G0}
N -600 260 -650 260 {lab=G0B}
C {lab_pin.sym} -650 260 0 0 {name=l242 sig_type=std_logic lab=G0B}
N -600 280 -650 280 {lab=VSS}
C {lab_pin.sym} -650 280 0 0 {name=l243 sig_type=std_logic lab=VSS}
N -300 240 -250 240 {lab=p2_3}
C {lab_pin.sym} -250 240 0 1 {name=l244 sig_type=std_logic lab=p2_3}
C {tgate.sym} 100 80 0 0 {name=xc2_0}
N -50 40 -100 40 {lab=VDD}
C {lab_pin.sym} -100 40 0 0 {name=l245 sig_type=std_logic lab=VDD}
N -50 60 -100 60 {lab=p2_0}
C {lab_pin.sym} -100 60 0 0 {name=l246 sig_type=std_logic lab=p2_0}
N -50 80 -100 80 {lab=G1B}
C {lab_pin.sym} -100 80 0 0 {name=l247 sig_type=std_logic lab=G1B}
N -50 100 -100 100 {lab=G1}
C {lab_pin.sym} -100 100 0 0 {name=l248 sig_type=std_logic lab=G1}
N -50 120 -100 120 {lab=VSS}
C {lab_pin.sym} -100 120 0 0 {name=l249 sig_type=std_logic lab=VSS}
N 250 80 300 80 {lab=q2_0}
C {lab_pin.sym} 300 80 0 1 {name=l250 sig_type=std_logic lab=q2_0}
C {tgate.sym} 100 240 0 0 {name=xd2_0}
N -50 200 -100 200 {lab=VDD}
C {lab_pin.sym} -100 200 0 0 {name=l251 sig_type=std_logic lab=VDD}
N -50 220 -100 220 {lab=p2_1}
C {lab_pin.sym} -100 220 0 0 {name=l252 sig_type=std_logic lab=p2_1}
N -50 240 -100 240 {lab=G1}
C {lab_pin.sym} -100 240 0 0 {name=l253 sig_type=std_logic lab=G1}
N -50 260 -100 260 {lab=G1B}
C {lab_pin.sym} -100 260 0 0 {name=l254 sig_type=std_logic lab=G1B}
N -50 280 -100 280 {lab=VSS}
C {lab_pin.sym} -100 280 0 0 {name=l255 sig_type=std_logic lab=VSS}
N 250 240 300 240 {lab=q2_0}
C {lab_pin.sym} 300 240 0 1 {name=l256 sig_type=std_logic lab=q2_0}
C {tgate.sym} 550 80 0 0 {name=xc2_1}
N 400 40 350 40 {lab=VDD}
C {lab_pin.sym} 350 40 0 0 {name=l257 sig_type=std_logic lab=VDD}
N 400 60 350 60 {lab=p2_2}
C {lab_pin.sym} 350 60 0 0 {name=l258 sig_type=std_logic lab=p2_2}
N 400 80 350 80 {lab=G1B}
C {lab_pin.sym} 350 80 0 0 {name=l259 sig_type=std_logic lab=G1B}
N 400 100 350 100 {lab=G1}
C {lab_pin.sym} 350 100 0 0 {name=l260 sig_type=std_logic lab=G1}
N 400 120 350 120 {lab=VSS}
C {lab_pin.sym} 350 120 0 0 {name=l261 sig_type=std_logic lab=VSS}
N 700 80 750 80 {lab=q2_1}
C {lab_pin.sym} 750 80 0 1 {name=l262 sig_type=std_logic lab=q2_1}
C {tgate.sym} 550 240 0 0 {name=xd2_1}
N 400 200 350 200 {lab=VDD}
C {lab_pin.sym} 350 200 0 0 {name=l263 sig_type=std_logic lab=VDD}
N 400 220 350 220 {lab=p2_3}
C {lab_pin.sym} 350 220 0 0 {name=l264 sig_type=std_logic lab=p2_3}
N 400 240 350 240 {lab=G1}
C {lab_pin.sym} 350 240 0 0 {name=l265 sig_type=std_logic lab=G1}
N 400 260 350 260 {lab=G1B}
C {lab_pin.sym} 350 260 0 0 {name=l266 sig_type=std_logic lab=G1B}
N 400 280 350 280 {lab=VSS}
C {lab_pin.sym} 350 280 0 0 {name=l267 sig_type=std_logic lab=VSS}
N 700 240 750 240 {lab=q2_1}
C {lab_pin.sym} 750 240 0 1 {name=l268 sig_type=std_logic lab=q2_1}
C {tgate.sym} 1100 80 0 0 {name=xe2}
N 950 40 900 40 {lab=VDD}
C {lab_pin.sym} 900 40 0 0 {name=l269 sig_type=std_logic lab=VDD}
N 950 60 900 60 {lab=q2_0}
C {lab_pin.sym} 900 60 0 0 {name=l270 sig_type=std_logic lab=q2_0}
N 950 80 900 80 {lab=G2B}
C {lab_pin.sym} 900 80 0 0 {name=l271 sig_type=std_logic lab=G2B}
N 950 100 900 100 {lab=G2}
C {lab_pin.sym} 900 100 0 0 {name=l272 sig_type=std_logic lab=G2}
N 950 120 900 120 {lab=VSS}
C {lab_pin.sym} 900 120 0 0 {name=l273 sig_type=std_logic lab=VSS}
N 1250 80 1300 80 {lab=r2}
C {lab_pin.sym} 1300 80 0 1 {name=l274 sig_type=std_logic lab=r2}
C {tgate.sym} 1100 240 0 0 {name=xf2}
N 950 200 900 200 {lab=VDD}
C {lab_pin.sym} 900 200 0 0 {name=l275 sig_type=std_logic lab=VDD}
N 950 220 900 220 {lab=q2_1}
C {lab_pin.sym} 900 220 0 0 {name=l276 sig_type=std_logic lab=q2_1}
N 950 240 900 240 {lab=G2}
C {lab_pin.sym} 900 240 0 0 {name=l277 sig_type=std_logic lab=G2}
N 950 260 900 260 {lab=G2B}
C {lab_pin.sym} 900 260 0 0 {name=l278 sig_type=std_logic lab=G2B}
N 950 280 900 280 {lab=VSS}
C {lab_pin.sym} 900 280 0 0 {name=l279 sig_type=std_logic lab=VSS}
N 1250 240 1300 240 {lab=r2}
C {lab_pin.sym} 1300 240 0 1 {name=l280 sig_type=std_logic lab=r2}
C {inv.sym} 1600 80 0 0 {name=xi2}
N 1450 60 1400 60 {lab=VDD}
C {lab_pin.sym} 1400 60 0 0 {name=l281 sig_type=std_logic lab=VDD}
N 1450 80 1400 80 {lab=r2}
C {lab_pin.sym} 1400 80 0 0 {name=l282 sig_type=std_logic lab=r2}
N 1450 100 1400 100 {lab=VSS}
C {lab_pin.sym} 1400 100 0 0 {name=l283 sig_type=std_logic lab=VSS}
N 1750 80 1800 80 {lab=rb2}
C {lab_pin.sym} 1800 80 0 1 {name=l284 sig_type=std_logic lab=rb2}
C {inv.sym} 2100 80 0 0 {name=xj2}
N 1950 60 1900 60 {lab=VDD}
C {lab_pin.sym} 1900 60 0 0 {name=l285 sig_type=std_logic lab=VDD}
N 1950 80 1900 80 {lab=rb2}
C {lab_pin.sym} 1900 80 0 0 {name=l286 sig_type=std_logic lab=rb2}
N 1950 100 1900 100 {lab=VSS}
C {lab_pin.sym} 1900 100 0 0 {name=l287 sig_type=std_logic lab=VSS}
N 2250 80 2300 80 {lab=Y2}
C {lab_pin.sym} 2300 80 0 1 {name=l288 sig_type=std_logic lab=Y2}
C {tgate.sym} -1800 420 0 0 {name=xa3_0}
N -1950 380 -2000 380 {lab=VDD}
C {lab_pin.sym} -2000 380 0 0 {name=l289 sig_type=std_logic lab=VDD}
N -1950 400 -2000 400 {lab=I0_3}
C {lab_pin.sym} -2000 400 0 0 {name=l290 sig_type=std_logic lab=I0_3}
N -1950 420 -2000 420 {lab=G0B}
C {lab_pin.sym} -2000 420 0 0 {name=l291 sig_type=std_logic lab=G0B}
N -1950 440 -2000 440 {lab=G0}
C {lab_pin.sym} -2000 440 0 0 {name=l292 sig_type=std_logic lab=G0}
N -1950 460 -2000 460 {lab=VSS}
C {lab_pin.sym} -2000 460 0 0 {name=l293 sig_type=std_logic lab=VSS}
N -1650 420 -1600 420 {lab=p3_0}
C {lab_pin.sym} -1600 420 0 1 {name=l294 sig_type=std_logic lab=p3_0}
C {tgate.sym} -1800 580 0 0 {name=xb3_0}
N -1950 540 -2000 540 {lab=VDD}
C {lab_pin.sym} -2000 540 0 0 {name=l295 sig_type=std_logic lab=VDD}
N -1950 560 -2000 560 {lab=I1_3}
C {lab_pin.sym} -2000 560 0 0 {name=l296 sig_type=std_logic lab=I1_3}
N -1950 580 -2000 580 {lab=G0}
C {lab_pin.sym} -2000 580 0 0 {name=l297 sig_type=std_logic lab=G0}
N -1950 600 -2000 600 {lab=G0B}
C {lab_pin.sym} -2000 600 0 0 {name=l298 sig_type=std_logic lab=G0B}
N -1950 620 -2000 620 {lab=VSS}
C {lab_pin.sym} -2000 620 0 0 {name=l299 sig_type=std_logic lab=VSS}
N -1650 580 -1600 580 {lab=p3_0}
C {lab_pin.sym} -1600 580 0 1 {name=l300 sig_type=std_logic lab=p3_0}
C {tgate.sym} -1350 420 0 0 {name=xa3_1}
N -1500 380 -1550 380 {lab=VDD}
C {lab_pin.sym} -1550 380 0 0 {name=l301 sig_type=std_logic lab=VDD}
N -1500 400 -1550 400 {lab=I2_3}
C {lab_pin.sym} -1550 400 0 0 {name=l302 sig_type=std_logic lab=I2_3}
N -1500 420 -1550 420 {lab=G0B}
C {lab_pin.sym} -1550 420 0 0 {name=l303 sig_type=std_logic lab=G0B}
N -1500 440 -1550 440 {lab=G0}
C {lab_pin.sym} -1550 440 0 0 {name=l304 sig_type=std_logic lab=G0}
N -1500 460 -1550 460 {lab=VSS}
C {lab_pin.sym} -1550 460 0 0 {name=l305 sig_type=std_logic lab=VSS}
N -1200 420 -1150 420 {lab=p3_1}
C {lab_pin.sym} -1150 420 0 1 {name=l306 sig_type=std_logic lab=p3_1}
C {tgate.sym} -1350 580 0 0 {name=xb3_1}
N -1500 540 -1550 540 {lab=VDD}
C {lab_pin.sym} -1550 540 0 0 {name=l307 sig_type=std_logic lab=VDD}
N -1500 560 -1550 560 {lab=I3_3}
C {lab_pin.sym} -1550 560 0 0 {name=l308 sig_type=std_logic lab=I3_3}
N -1500 580 -1550 580 {lab=G0}
C {lab_pin.sym} -1550 580 0 0 {name=l309 sig_type=std_logic lab=G0}
N -1500 600 -1550 600 {lab=G0B}
C {lab_pin.sym} -1550 600 0 0 {name=l310 sig_type=std_logic lab=G0B}
N -1500 620 -1550 620 {lab=VSS}
C {lab_pin.sym} -1550 620 0 0 {name=l311 sig_type=std_logic lab=VSS}
N -1200 580 -1150 580 {lab=p3_1}
C {lab_pin.sym} -1150 580 0 1 {name=l312 sig_type=std_logic lab=p3_1}
C {tgate.sym} -900 420 0 0 {name=xa3_2}
N -1050 380 -1100 380 {lab=VDD}
C {lab_pin.sym} -1100 380 0 0 {name=l313 sig_type=std_logic lab=VDD}
N -1050 400 -1100 400 {lab=I4_3}
C {lab_pin.sym} -1100 400 0 0 {name=l314 sig_type=std_logic lab=I4_3}
N -1050 420 -1100 420 {lab=G0B}
C {lab_pin.sym} -1100 420 0 0 {name=l315 sig_type=std_logic lab=G0B}
N -1050 440 -1100 440 {lab=G0}
C {lab_pin.sym} -1100 440 0 0 {name=l316 sig_type=std_logic lab=G0}
N -1050 460 -1100 460 {lab=VSS}
C {lab_pin.sym} -1100 460 0 0 {name=l317 sig_type=std_logic lab=VSS}
N -750 420 -700 420 {lab=p3_2}
C {lab_pin.sym} -700 420 0 1 {name=l318 sig_type=std_logic lab=p3_2}
C {tgate.sym} -900 580 0 0 {name=xb3_2}
N -1050 540 -1100 540 {lab=VDD}
C {lab_pin.sym} -1100 540 0 0 {name=l319 sig_type=std_logic lab=VDD}
N -1050 560 -1100 560 {lab=I5_3}
C {lab_pin.sym} -1100 560 0 0 {name=l320 sig_type=std_logic lab=I5_3}
N -1050 580 -1100 580 {lab=G0}
C {lab_pin.sym} -1100 580 0 0 {name=l321 sig_type=std_logic lab=G0}
N -1050 600 -1100 600 {lab=G0B}
C {lab_pin.sym} -1100 600 0 0 {name=l322 sig_type=std_logic lab=G0B}
N -1050 620 -1100 620 {lab=VSS}
C {lab_pin.sym} -1100 620 0 0 {name=l323 sig_type=std_logic lab=VSS}
N -750 580 -700 580 {lab=p3_2}
C {lab_pin.sym} -700 580 0 1 {name=l324 sig_type=std_logic lab=p3_2}
C {tgate.sym} -450 420 0 0 {name=xa3_3}
N -600 380 -650 380 {lab=VDD}
C {lab_pin.sym} -650 380 0 0 {name=l325 sig_type=std_logic lab=VDD}
N -600 400 -650 400 {lab=I6_3}
C {lab_pin.sym} -650 400 0 0 {name=l326 sig_type=std_logic lab=I6_3}
N -600 420 -650 420 {lab=G0B}
C {lab_pin.sym} -650 420 0 0 {name=l327 sig_type=std_logic lab=G0B}
N -600 440 -650 440 {lab=G0}
C {lab_pin.sym} -650 440 0 0 {name=l328 sig_type=std_logic lab=G0}
N -600 460 -650 460 {lab=VSS}
C {lab_pin.sym} -650 460 0 0 {name=l329 sig_type=std_logic lab=VSS}
N -300 420 -250 420 {lab=p3_3}
C {lab_pin.sym} -250 420 0 1 {name=l330 sig_type=std_logic lab=p3_3}
C {tgate.sym} -450 580 0 0 {name=xb3_3}
N -600 540 -650 540 {lab=VDD}
C {lab_pin.sym} -650 540 0 0 {name=l331 sig_type=std_logic lab=VDD}
N -600 560 -650 560 {lab=VSS}
C {lab_pin.sym} -650 560 0 0 {name=l332 sig_type=std_logic lab=VSS}
N -600 580 -650 580 {lab=G0}
C {lab_pin.sym} -650 580 0 0 {name=l333 sig_type=std_logic lab=G0}
N -600 600 -650 600 {lab=G0B}
C {lab_pin.sym} -650 600 0 0 {name=l334 sig_type=std_logic lab=G0B}
N -600 620 -650 620 {lab=VSS}
C {lab_pin.sym} -650 620 0 0 {name=l335 sig_type=std_logic lab=VSS}
N -300 580 -250 580 {lab=p3_3}
C {lab_pin.sym} -250 580 0 1 {name=l336 sig_type=std_logic lab=p3_3}
C {tgate.sym} 100 420 0 0 {name=xc3_0}
N -50 380 -100 380 {lab=VDD}
C {lab_pin.sym} -100 380 0 0 {name=l337 sig_type=std_logic lab=VDD}
N -50 400 -100 400 {lab=p3_0}
C {lab_pin.sym} -100 400 0 0 {name=l338 sig_type=std_logic lab=p3_0}
N -50 420 -100 420 {lab=G1B}
C {lab_pin.sym} -100 420 0 0 {name=l339 sig_type=std_logic lab=G1B}
N -50 440 -100 440 {lab=G1}
C {lab_pin.sym} -100 440 0 0 {name=l340 sig_type=std_logic lab=G1}
N -50 460 -100 460 {lab=VSS}
C {lab_pin.sym} -100 460 0 0 {name=l341 sig_type=std_logic lab=VSS}
N 250 420 300 420 {lab=q3_0}
C {lab_pin.sym} 300 420 0 1 {name=l342 sig_type=std_logic lab=q3_0}
C {tgate.sym} 100 580 0 0 {name=xd3_0}
N -50 540 -100 540 {lab=VDD}
C {lab_pin.sym} -100 540 0 0 {name=l343 sig_type=std_logic lab=VDD}
N -50 560 -100 560 {lab=p3_1}
C {lab_pin.sym} -100 560 0 0 {name=l344 sig_type=std_logic lab=p3_1}
N -50 580 -100 580 {lab=G1}
C {lab_pin.sym} -100 580 0 0 {name=l345 sig_type=std_logic lab=G1}
N -50 600 -100 600 {lab=G1B}
C {lab_pin.sym} -100 600 0 0 {name=l346 sig_type=std_logic lab=G1B}
N -50 620 -100 620 {lab=VSS}
C {lab_pin.sym} -100 620 0 0 {name=l347 sig_type=std_logic lab=VSS}
N 250 580 300 580 {lab=q3_0}
C {lab_pin.sym} 300 580 0 1 {name=l348 sig_type=std_logic lab=q3_0}
C {tgate.sym} 550 420 0 0 {name=xc3_1}
N 400 380 350 380 {lab=VDD}
C {lab_pin.sym} 350 380 0 0 {name=l349 sig_type=std_logic lab=VDD}
N 400 400 350 400 {lab=p3_2}
C {lab_pin.sym} 350 400 0 0 {name=l350 sig_type=std_logic lab=p3_2}
N 400 420 350 420 {lab=G1B}
C {lab_pin.sym} 350 420 0 0 {name=l351 sig_type=std_logic lab=G1B}
N 400 440 350 440 {lab=G1}
C {lab_pin.sym} 350 440 0 0 {name=l352 sig_type=std_logic lab=G1}
N 400 460 350 460 {lab=VSS}
C {lab_pin.sym} 350 460 0 0 {name=l353 sig_type=std_logic lab=VSS}
N 700 420 750 420 {lab=q3_1}
C {lab_pin.sym} 750 420 0 1 {name=l354 sig_type=std_logic lab=q3_1}
C {tgate.sym} 550 580 0 0 {name=xd3_1}
N 400 540 350 540 {lab=VDD}
C {lab_pin.sym} 350 540 0 0 {name=l355 sig_type=std_logic lab=VDD}
N 400 560 350 560 {lab=p3_3}
C {lab_pin.sym} 350 560 0 0 {name=l356 sig_type=std_logic lab=p3_3}
N 400 580 350 580 {lab=G1}
C {lab_pin.sym} 350 580 0 0 {name=l357 sig_type=std_logic lab=G1}
N 400 600 350 600 {lab=G1B}
C {lab_pin.sym} 350 600 0 0 {name=l358 sig_type=std_logic lab=G1B}
N 400 620 350 620 {lab=VSS}
C {lab_pin.sym} 350 620 0 0 {name=l359 sig_type=std_logic lab=VSS}
N 700 580 750 580 {lab=q3_1}
C {lab_pin.sym} 750 580 0 1 {name=l360 sig_type=std_logic lab=q3_1}
C {tgate.sym} 1100 420 0 0 {name=xe3}
N 950 380 900 380 {lab=VDD}
C {lab_pin.sym} 900 380 0 0 {name=l361 sig_type=std_logic lab=VDD}
N 950 400 900 400 {lab=q3_0}
C {lab_pin.sym} 900 400 0 0 {name=l362 sig_type=std_logic lab=q3_0}
N 950 420 900 420 {lab=G2B}
C {lab_pin.sym} 900 420 0 0 {name=l363 sig_type=std_logic lab=G2B}
N 950 440 900 440 {lab=G2}
C {lab_pin.sym} 900 440 0 0 {name=l364 sig_type=std_logic lab=G2}
N 950 460 900 460 {lab=VSS}
C {lab_pin.sym} 900 460 0 0 {name=l365 sig_type=std_logic lab=VSS}
N 1250 420 1300 420 {lab=r3}
C {lab_pin.sym} 1300 420 0 1 {name=l366 sig_type=std_logic lab=r3}
C {tgate.sym} 1100 580 0 0 {name=xf3}
N 950 540 900 540 {lab=VDD}
C {lab_pin.sym} 900 540 0 0 {name=l367 sig_type=std_logic lab=VDD}
N 950 560 900 560 {lab=q3_1}
C {lab_pin.sym} 900 560 0 0 {name=l368 sig_type=std_logic lab=q3_1}
N 950 580 900 580 {lab=G2}
C {lab_pin.sym} 900 580 0 0 {name=l369 sig_type=std_logic lab=G2}
N 950 600 900 600 {lab=G2B}
C {lab_pin.sym} 900 600 0 0 {name=l370 sig_type=std_logic lab=G2B}
N 950 620 900 620 {lab=VSS}
C {lab_pin.sym} 900 620 0 0 {name=l371 sig_type=std_logic lab=VSS}
N 1250 580 1300 580 {lab=r3}
C {lab_pin.sym} 1300 580 0 1 {name=l372 sig_type=std_logic lab=r3}
C {inv.sym} 1600 420 0 0 {name=xi3}
N 1450 400 1400 400 {lab=VDD}
C {lab_pin.sym} 1400 400 0 0 {name=l373 sig_type=std_logic lab=VDD}
N 1450 420 1400 420 {lab=r3}
C {lab_pin.sym} 1400 420 0 0 {name=l374 sig_type=std_logic lab=r3}
N 1450 440 1400 440 {lab=VSS}
C {lab_pin.sym} 1400 440 0 0 {name=l375 sig_type=std_logic lab=VSS}
N 1750 420 1800 420 {lab=rb3}
C {lab_pin.sym} 1800 420 0 1 {name=l376 sig_type=std_logic lab=rb3}
C {inv.sym} 2100 420 0 0 {name=xj3}
N 1950 400 1900 400 {lab=VDD}
C {lab_pin.sym} 1900 400 0 0 {name=l377 sig_type=std_logic lab=VDD}
N 1950 420 1900 420 {lab=rb3}
C {lab_pin.sym} 1900 420 0 0 {name=l378 sig_type=std_logic lab=rb3}
N 1950 440 1900 440 {lab=VSS}
C {lab_pin.sym} 1900 440 0 0 {name=l379 sig_type=std_logic lab=VSS}
N 2250 420 2300 420 {lab=Y3}
C {lab_pin.sym} 2300 420 0 1 {name=l380 sig_type=std_logic lab=Y3}
C {tgate.sym} -1800 760 0 0 {name=xa4_0}
N -1950 720 -2000 720 {lab=VDD}
C {lab_pin.sym} -2000 720 0 0 {name=l381 sig_type=std_logic lab=VDD}
N -1950 740 -2000 740 {lab=I0_4}
C {lab_pin.sym} -2000 740 0 0 {name=l382 sig_type=std_logic lab=I0_4}
N -1950 760 -2000 760 {lab=G0B}
C {lab_pin.sym} -2000 760 0 0 {name=l383 sig_type=std_logic lab=G0B}
N -1950 780 -2000 780 {lab=G0}
C {lab_pin.sym} -2000 780 0 0 {name=l384 sig_type=std_logic lab=G0}
N -1950 800 -2000 800 {lab=VSS}
C {lab_pin.sym} -2000 800 0 0 {name=l385 sig_type=std_logic lab=VSS}
N -1650 760 -1600 760 {lab=p4_0}
C {lab_pin.sym} -1600 760 0 1 {name=l386 sig_type=std_logic lab=p4_0}
C {tgate.sym} -1800 920 0 0 {name=xb4_0}
N -1950 880 -2000 880 {lab=VDD}
C {lab_pin.sym} -2000 880 0 0 {name=l387 sig_type=std_logic lab=VDD}
N -1950 900 -2000 900 {lab=I1_4}
C {lab_pin.sym} -2000 900 0 0 {name=l388 sig_type=std_logic lab=I1_4}
N -1950 920 -2000 920 {lab=G0}
C {lab_pin.sym} -2000 920 0 0 {name=l389 sig_type=std_logic lab=G0}
N -1950 940 -2000 940 {lab=G0B}
C {lab_pin.sym} -2000 940 0 0 {name=l390 sig_type=std_logic lab=G0B}
N -1950 960 -2000 960 {lab=VSS}
C {lab_pin.sym} -2000 960 0 0 {name=l391 sig_type=std_logic lab=VSS}
N -1650 920 -1600 920 {lab=p4_0}
C {lab_pin.sym} -1600 920 0 1 {name=l392 sig_type=std_logic lab=p4_0}
C {tgate.sym} -1350 760 0 0 {name=xa4_1}
N -1500 720 -1550 720 {lab=VDD}
C {lab_pin.sym} -1550 720 0 0 {name=l393 sig_type=std_logic lab=VDD}
N -1500 740 -1550 740 {lab=I2_4}
C {lab_pin.sym} -1550 740 0 0 {name=l394 sig_type=std_logic lab=I2_4}
N -1500 760 -1550 760 {lab=G0B}
C {lab_pin.sym} -1550 760 0 0 {name=l395 sig_type=std_logic lab=G0B}
N -1500 780 -1550 780 {lab=G0}
C {lab_pin.sym} -1550 780 0 0 {name=l396 sig_type=std_logic lab=G0}
N -1500 800 -1550 800 {lab=VSS}
C {lab_pin.sym} -1550 800 0 0 {name=l397 sig_type=std_logic lab=VSS}
N -1200 760 -1150 760 {lab=p4_1}
C {lab_pin.sym} -1150 760 0 1 {name=l398 sig_type=std_logic lab=p4_1}
C {tgate.sym} -1350 920 0 0 {name=xb4_1}
N -1500 880 -1550 880 {lab=VDD}
C {lab_pin.sym} -1550 880 0 0 {name=l399 sig_type=std_logic lab=VDD}
N -1500 900 -1550 900 {lab=I3_4}
C {lab_pin.sym} -1550 900 0 0 {name=l400 sig_type=std_logic lab=I3_4}
N -1500 920 -1550 920 {lab=G0}
C {lab_pin.sym} -1550 920 0 0 {name=l401 sig_type=std_logic lab=G0}
N -1500 940 -1550 940 {lab=G0B}
C {lab_pin.sym} -1550 940 0 0 {name=l402 sig_type=std_logic lab=G0B}
N -1500 960 -1550 960 {lab=VSS}
C {lab_pin.sym} -1550 960 0 0 {name=l403 sig_type=std_logic lab=VSS}
N -1200 920 -1150 920 {lab=p4_1}
C {lab_pin.sym} -1150 920 0 1 {name=l404 sig_type=std_logic lab=p4_1}
C {tgate.sym} -900 760 0 0 {name=xa4_2}
N -1050 720 -1100 720 {lab=VDD}
C {lab_pin.sym} -1100 720 0 0 {name=l405 sig_type=std_logic lab=VDD}
N -1050 740 -1100 740 {lab=I4_4}
C {lab_pin.sym} -1100 740 0 0 {name=l406 sig_type=std_logic lab=I4_4}
N -1050 760 -1100 760 {lab=G0B}
C {lab_pin.sym} -1100 760 0 0 {name=l407 sig_type=std_logic lab=G0B}
N -1050 780 -1100 780 {lab=G0}
C {lab_pin.sym} -1100 780 0 0 {name=l408 sig_type=std_logic lab=G0}
N -1050 800 -1100 800 {lab=VSS}
C {lab_pin.sym} -1100 800 0 0 {name=l409 sig_type=std_logic lab=VSS}
N -750 760 -700 760 {lab=p4_2}
C {lab_pin.sym} -700 760 0 1 {name=l410 sig_type=std_logic lab=p4_2}
C {tgate.sym} -900 920 0 0 {name=xb4_2}
N -1050 880 -1100 880 {lab=VDD}
C {lab_pin.sym} -1100 880 0 0 {name=l411 sig_type=std_logic lab=VDD}
N -1050 900 -1100 900 {lab=I5_4}
C {lab_pin.sym} -1100 900 0 0 {name=l412 sig_type=std_logic lab=I5_4}
N -1050 920 -1100 920 {lab=G0}
C {lab_pin.sym} -1100 920 0 0 {name=l413 sig_type=std_logic lab=G0}
N -1050 940 -1100 940 {lab=G0B}
C {lab_pin.sym} -1100 940 0 0 {name=l414 sig_type=std_logic lab=G0B}
N -1050 960 -1100 960 {lab=VSS}
C {lab_pin.sym} -1100 960 0 0 {name=l415 sig_type=std_logic lab=VSS}
N -750 920 -700 920 {lab=p4_2}
C {lab_pin.sym} -700 920 0 1 {name=l416 sig_type=std_logic lab=p4_2}
C {tgate.sym} -450 760 0 0 {name=xa4_3}
N -600 720 -650 720 {lab=VDD}
C {lab_pin.sym} -650 720 0 0 {name=l417 sig_type=std_logic lab=VDD}
N -600 740 -650 740 {lab=I6_4}
C {lab_pin.sym} -650 740 0 0 {name=l418 sig_type=std_logic lab=I6_4}
N -600 760 -650 760 {lab=G0B}
C {lab_pin.sym} -650 760 0 0 {name=l419 sig_type=std_logic lab=G0B}
N -600 780 -650 780 {lab=G0}
C {lab_pin.sym} -650 780 0 0 {name=l420 sig_type=std_logic lab=G0}
N -600 800 -650 800 {lab=VSS}
C {lab_pin.sym} -650 800 0 0 {name=l421 sig_type=std_logic lab=VSS}
N -300 760 -250 760 {lab=p4_3}
C {lab_pin.sym} -250 760 0 1 {name=l422 sig_type=std_logic lab=p4_3}
C {tgate.sym} -450 920 0 0 {name=xb4_3}
N -600 880 -650 880 {lab=VDD}
C {lab_pin.sym} -650 880 0 0 {name=l423 sig_type=std_logic lab=VDD}
N -600 900 -650 900 {lab=VSS}
C {lab_pin.sym} -650 900 0 0 {name=l424 sig_type=std_logic lab=VSS}
N -600 920 -650 920 {lab=G0}
C {lab_pin.sym} -650 920 0 0 {name=l425 sig_type=std_logic lab=G0}
N -600 940 -650 940 {lab=G0B}
C {lab_pin.sym} -650 940 0 0 {name=l426 sig_type=std_logic lab=G0B}
N -600 960 -650 960 {lab=VSS}
C {lab_pin.sym} -650 960 0 0 {name=l427 sig_type=std_logic lab=VSS}
N -300 920 -250 920 {lab=p4_3}
C {lab_pin.sym} -250 920 0 1 {name=l428 sig_type=std_logic lab=p4_3}
C {tgate.sym} 100 760 0 0 {name=xc4_0}
N -50 720 -100 720 {lab=VDD}
C {lab_pin.sym} -100 720 0 0 {name=l429 sig_type=std_logic lab=VDD}
N -50 740 -100 740 {lab=p4_0}
C {lab_pin.sym} -100 740 0 0 {name=l430 sig_type=std_logic lab=p4_0}
N -50 760 -100 760 {lab=G1B}
C {lab_pin.sym} -100 760 0 0 {name=l431 sig_type=std_logic lab=G1B}
N -50 780 -100 780 {lab=G1}
C {lab_pin.sym} -100 780 0 0 {name=l432 sig_type=std_logic lab=G1}
N -50 800 -100 800 {lab=VSS}
C {lab_pin.sym} -100 800 0 0 {name=l433 sig_type=std_logic lab=VSS}
N 250 760 300 760 {lab=q4_0}
C {lab_pin.sym} 300 760 0 1 {name=l434 sig_type=std_logic lab=q4_0}
C {tgate.sym} 100 920 0 0 {name=xd4_0}
N -50 880 -100 880 {lab=VDD}
C {lab_pin.sym} -100 880 0 0 {name=l435 sig_type=std_logic lab=VDD}
N -50 900 -100 900 {lab=p4_1}
C {lab_pin.sym} -100 900 0 0 {name=l436 sig_type=std_logic lab=p4_1}
N -50 920 -100 920 {lab=G1}
C {lab_pin.sym} -100 920 0 0 {name=l437 sig_type=std_logic lab=G1}
N -50 940 -100 940 {lab=G1B}
C {lab_pin.sym} -100 940 0 0 {name=l438 sig_type=std_logic lab=G1B}
N -50 960 -100 960 {lab=VSS}
C {lab_pin.sym} -100 960 0 0 {name=l439 sig_type=std_logic lab=VSS}
N 250 920 300 920 {lab=q4_0}
C {lab_pin.sym} 300 920 0 1 {name=l440 sig_type=std_logic lab=q4_0}
C {tgate.sym} 550 760 0 0 {name=xc4_1}
N 400 720 350 720 {lab=VDD}
C {lab_pin.sym} 350 720 0 0 {name=l441 sig_type=std_logic lab=VDD}
N 400 740 350 740 {lab=p4_2}
C {lab_pin.sym} 350 740 0 0 {name=l442 sig_type=std_logic lab=p4_2}
N 400 760 350 760 {lab=G1B}
C {lab_pin.sym} 350 760 0 0 {name=l443 sig_type=std_logic lab=G1B}
N 400 780 350 780 {lab=G1}
C {lab_pin.sym} 350 780 0 0 {name=l444 sig_type=std_logic lab=G1}
N 400 800 350 800 {lab=VSS}
C {lab_pin.sym} 350 800 0 0 {name=l445 sig_type=std_logic lab=VSS}
N 700 760 750 760 {lab=q4_1}
C {lab_pin.sym} 750 760 0 1 {name=l446 sig_type=std_logic lab=q4_1}
C {tgate.sym} 550 920 0 0 {name=xd4_1}
N 400 880 350 880 {lab=VDD}
C {lab_pin.sym} 350 880 0 0 {name=l447 sig_type=std_logic lab=VDD}
N 400 900 350 900 {lab=p4_3}
C {lab_pin.sym} 350 900 0 0 {name=l448 sig_type=std_logic lab=p4_3}
N 400 920 350 920 {lab=G1}
C {lab_pin.sym} 350 920 0 0 {name=l449 sig_type=std_logic lab=G1}
N 400 940 350 940 {lab=G1B}
C {lab_pin.sym} 350 940 0 0 {name=l450 sig_type=std_logic lab=G1B}
N 400 960 350 960 {lab=VSS}
C {lab_pin.sym} 350 960 0 0 {name=l451 sig_type=std_logic lab=VSS}
N 700 920 750 920 {lab=q4_1}
C {lab_pin.sym} 750 920 0 1 {name=l452 sig_type=std_logic lab=q4_1}
C {tgate.sym} 1100 760 0 0 {name=xe4}
N 950 720 900 720 {lab=VDD}
C {lab_pin.sym} 900 720 0 0 {name=l453 sig_type=std_logic lab=VDD}
N 950 740 900 740 {lab=q4_0}
C {lab_pin.sym} 900 740 0 0 {name=l454 sig_type=std_logic lab=q4_0}
N 950 760 900 760 {lab=G2B}
C {lab_pin.sym} 900 760 0 0 {name=l455 sig_type=std_logic lab=G2B}
N 950 780 900 780 {lab=G2}
C {lab_pin.sym} 900 780 0 0 {name=l456 sig_type=std_logic lab=G2}
N 950 800 900 800 {lab=VSS}
C {lab_pin.sym} 900 800 0 0 {name=l457 sig_type=std_logic lab=VSS}
N 1250 760 1300 760 {lab=r4}
C {lab_pin.sym} 1300 760 0 1 {name=l458 sig_type=std_logic lab=r4}
C {tgate.sym} 1100 920 0 0 {name=xf4}
N 950 880 900 880 {lab=VDD}
C {lab_pin.sym} 900 880 0 0 {name=l459 sig_type=std_logic lab=VDD}
N 950 900 900 900 {lab=q4_1}
C {lab_pin.sym} 900 900 0 0 {name=l460 sig_type=std_logic lab=q4_1}
N 950 920 900 920 {lab=G2}
C {lab_pin.sym} 900 920 0 0 {name=l461 sig_type=std_logic lab=G2}
N 950 940 900 940 {lab=G2B}
C {lab_pin.sym} 900 940 0 0 {name=l462 sig_type=std_logic lab=G2B}
N 950 960 900 960 {lab=VSS}
C {lab_pin.sym} 900 960 0 0 {name=l463 sig_type=std_logic lab=VSS}
N 1250 920 1300 920 {lab=r4}
C {lab_pin.sym} 1300 920 0 1 {name=l464 sig_type=std_logic lab=r4}
C {inv.sym} 1600 760 0 0 {name=xi4}
N 1450 740 1400 740 {lab=VDD}
C {lab_pin.sym} 1400 740 0 0 {name=l465 sig_type=std_logic lab=VDD}
N 1450 760 1400 760 {lab=r4}
C {lab_pin.sym} 1400 760 0 0 {name=l466 sig_type=std_logic lab=r4}
N 1450 780 1400 780 {lab=VSS}
C {lab_pin.sym} 1400 780 0 0 {name=l467 sig_type=std_logic lab=VSS}
N 1750 760 1800 760 {lab=rb4}
C {lab_pin.sym} 1800 760 0 1 {name=l468 sig_type=std_logic lab=rb4}
C {inv.sym} 2100 760 0 0 {name=xj4}
N 1950 740 1900 740 {lab=VDD}
C {lab_pin.sym} 1900 740 0 0 {name=l469 sig_type=std_logic lab=VDD}
N 1950 760 1900 760 {lab=rb4}
C {lab_pin.sym} 1900 760 0 0 {name=l470 sig_type=std_logic lab=rb4}
N 1950 780 1900 780 {lab=VSS}
C {lab_pin.sym} 1900 780 0 0 {name=l471 sig_type=std_logic lab=VSS}
N 2250 760 2300 760 {lab=Y4}
C {lab_pin.sym} 2300 760 0 1 {name=l472 sig_type=std_logic lab=Y4}
C {tgate.sym} -1800 1100 0 0 {name=xa5_0}
N -1950 1060 -2000 1060 {lab=VDD}
C {lab_pin.sym} -2000 1060 0 0 {name=l473 sig_type=std_logic lab=VDD}
N -1950 1080 -2000 1080 {lab=I0_5}
C {lab_pin.sym} -2000 1080 0 0 {name=l474 sig_type=std_logic lab=I0_5}
N -1950 1100 -2000 1100 {lab=G0B}
C {lab_pin.sym} -2000 1100 0 0 {name=l475 sig_type=std_logic lab=G0B}
N -1950 1120 -2000 1120 {lab=G0}
C {lab_pin.sym} -2000 1120 0 0 {name=l476 sig_type=std_logic lab=G0}
N -1950 1140 -2000 1140 {lab=VSS}
C {lab_pin.sym} -2000 1140 0 0 {name=l477 sig_type=std_logic lab=VSS}
N -1650 1100 -1600 1100 {lab=p5_0}
C {lab_pin.sym} -1600 1100 0 1 {name=l478 sig_type=std_logic lab=p5_0}
C {tgate.sym} -1800 1260 0 0 {name=xb5_0}
N -1950 1220 -2000 1220 {lab=VDD}
C {lab_pin.sym} -2000 1220 0 0 {name=l479 sig_type=std_logic lab=VDD}
N -1950 1240 -2000 1240 {lab=I1_5}
C {lab_pin.sym} -2000 1240 0 0 {name=l480 sig_type=std_logic lab=I1_5}
N -1950 1260 -2000 1260 {lab=G0}
C {lab_pin.sym} -2000 1260 0 0 {name=l481 sig_type=std_logic lab=G0}
N -1950 1280 -2000 1280 {lab=G0B}
C {lab_pin.sym} -2000 1280 0 0 {name=l482 sig_type=std_logic lab=G0B}
N -1950 1300 -2000 1300 {lab=VSS}
C {lab_pin.sym} -2000 1300 0 0 {name=l483 sig_type=std_logic lab=VSS}
N -1650 1260 -1600 1260 {lab=p5_0}
C {lab_pin.sym} -1600 1260 0 1 {name=l484 sig_type=std_logic lab=p5_0}
C {tgate.sym} -1350 1100 0 0 {name=xa5_1}
N -1500 1060 -1550 1060 {lab=VDD}
C {lab_pin.sym} -1550 1060 0 0 {name=l485 sig_type=std_logic lab=VDD}
N -1500 1080 -1550 1080 {lab=I2_5}
C {lab_pin.sym} -1550 1080 0 0 {name=l486 sig_type=std_logic lab=I2_5}
N -1500 1100 -1550 1100 {lab=G0B}
C {lab_pin.sym} -1550 1100 0 0 {name=l487 sig_type=std_logic lab=G0B}
N -1500 1120 -1550 1120 {lab=G0}
C {lab_pin.sym} -1550 1120 0 0 {name=l488 sig_type=std_logic lab=G0}
N -1500 1140 -1550 1140 {lab=VSS}
C {lab_pin.sym} -1550 1140 0 0 {name=l489 sig_type=std_logic lab=VSS}
N -1200 1100 -1150 1100 {lab=p5_1}
C {lab_pin.sym} -1150 1100 0 1 {name=l490 sig_type=std_logic lab=p5_1}
C {tgate.sym} -1350 1260 0 0 {name=xb5_1}
N -1500 1220 -1550 1220 {lab=VDD}
C {lab_pin.sym} -1550 1220 0 0 {name=l491 sig_type=std_logic lab=VDD}
N -1500 1240 -1550 1240 {lab=I3_5}
C {lab_pin.sym} -1550 1240 0 0 {name=l492 sig_type=std_logic lab=I3_5}
N -1500 1260 -1550 1260 {lab=G0}
C {lab_pin.sym} -1550 1260 0 0 {name=l493 sig_type=std_logic lab=G0}
N -1500 1280 -1550 1280 {lab=G0B}
C {lab_pin.sym} -1550 1280 0 0 {name=l494 sig_type=std_logic lab=G0B}
N -1500 1300 -1550 1300 {lab=VSS}
C {lab_pin.sym} -1550 1300 0 0 {name=l495 sig_type=std_logic lab=VSS}
N -1200 1260 -1150 1260 {lab=p5_1}
C {lab_pin.sym} -1150 1260 0 1 {name=l496 sig_type=std_logic lab=p5_1}
C {tgate.sym} -900 1100 0 0 {name=xa5_2}
N -1050 1060 -1100 1060 {lab=VDD}
C {lab_pin.sym} -1100 1060 0 0 {name=l497 sig_type=std_logic lab=VDD}
N -1050 1080 -1100 1080 {lab=I4_5}
C {lab_pin.sym} -1100 1080 0 0 {name=l498 sig_type=std_logic lab=I4_5}
N -1050 1100 -1100 1100 {lab=G0B}
C {lab_pin.sym} -1100 1100 0 0 {name=l499 sig_type=std_logic lab=G0B}
N -1050 1120 -1100 1120 {lab=G0}
C {lab_pin.sym} -1100 1120 0 0 {name=l500 sig_type=std_logic lab=G0}
N -1050 1140 -1100 1140 {lab=VSS}
C {lab_pin.sym} -1100 1140 0 0 {name=l501 sig_type=std_logic lab=VSS}
N -750 1100 -700 1100 {lab=p5_2}
C {lab_pin.sym} -700 1100 0 1 {name=l502 sig_type=std_logic lab=p5_2}
C {tgate.sym} -900 1260 0 0 {name=xb5_2}
N -1050 1220 -1100 1220 {lab=VDD}
C {lab_pin.sym} -1100 1220 0 0 {name=l503 sig_type=std_logic lab=VDD}
N -1050 1240 -1100 1240 {lab=I5_5}
C {lab_pin.sym} -1100 1240 0 0 {name=l504 sig_type=std_logic lab=I5_5}
N -1050 1260 -1100 1260 {lab=G0}
C {lab_pin.sym} -1100 1260 0 0 {name=l505 sig_type=std_logic lab=G0}
N -1050 1280 -1100 1280 {lab=G0B}
C {lab_pin.sym} -1100 1280 0 0 {name=l506 sig_type=std_logic lab=G0B}
N -1050 1300 -1100 1300 {lab=VSS}
C {lab_pin.sym} -1100 1300 0 0 {name=l507 sig_type=std_logic lab=VSS}
N -750 1260 -700 1260 {lab=p5_2}
C {lab_pin.sym} -700 1260 0 1 {name=l508 sig_type=std_logic lab=p5_2}
C {tgate.sym} -450 1100 0 0 {name=xa5_3}
N -600 1060 -650 1060 {lab=VDD}
C {lab_pin.sym} -650 1060 0 0 {name=l509 sig_type=std_logic lab=VDD}
N -600 1080 -650 1080 {lab=I6_5}
C {lab_pin.sym} -650 1080 0 0 {name=l510 sig_type=std_logic lab=I6_5}
N -600 1100 -650 1100 {lab=G0B}
C {lab_pin.sym} -650 1100 0 0 {name=l511 sig_type=std_logic lab=G0B}
N -600 1120 -650 1120 {lab=G0}
C {lab_pin.sym} -650 1120 0 0 {name=l512 sig_type=std_logic lab=G0}
N -600 1140 -650 1140 {lab=VSS}
C {lab_pin.sym} -650 1140 0 0 {name=l513 sig_type=std_logic lab=VSS}
N -300 1100 -250 1100 {lab=p5_3}
C {lab_pin.sym} -250 1100 0 1 {name=l514 sig_type=std_logic lab=p5_3}
C {tgate.sym} -450 1260 0 0 {name=xb5_3}
N -600 1220 -650 1220 {lab=VDD}
C {lab_pin.sym} -650 1220 0 0 {name=l515 sig_type=std_logic lab=VDD}
N -600 1240 -650 1240 {lab=VSS}
C {lab_pin.sym} -650 1240 0 0 {name=l516 sig_type=std_logic lab=VSS}
N -600 1260 -650 1260 {lab=G0}
C {lab_pin.sym} -650 1260 0 0 {name=l517 sig_type=std_logic lab=G0}
N -600 1280 -650 1280 {lab=G0B}
C {lab_pin.sym} -650 1280 0 0 {name=l518 sig_type=std_logic lab=G0B}
N -600 1300 -650 1300 {lab=VSS}
C {lab_pin.sym} -650 1300 0 0 {name=l519 sig_type=std_logic lab=VSS}
N -300 1260 -250 1260 {lab=p5_3}
C {lab_pin.sym} -250 1260 0 1 {name=l520 sig_type=std_logic lab=p5_3}
C {tgate.sym} 100 1100 0 0 {name=xc5_0}
N -50 1060 -100 1060 {lab=VDD}
C {lab_pin.sym} -100 1060 0 0 {name=l521 sig_type=std_logic lab=VDD}
N -50 1080 -100 1080 {lab=p5_0}
C {lab_pin.sym} -100 1080 0 0 {name=l522 sig_type=std_logic lab=p5_0}
N -50 1100 -100 1100 {lab=G1B}
C {lab_pin.sym} -100 1100 0 0 {name=l523 sig_type=std_logic lab=G1B}
N -50 1120 -100 1120 {lab=G1}
C {lab_pin.sym} -100 1120 0 0 {name=l524 sig_type=std_logic lab=G1}
N -50 1140 -100 1140 {lab=VSS}
C {lab_pin.sym} -100 1140 0 0 {name=l525 sig_type=std_logic lab=VSS}
N 250 1100 300 1100 {lab=q5_0}
C {lab_pin.sym} 300 1100 0 1 {name=l526 sig_type=std_logic lab=q5_0}
C {tgate.sym} 100 1260 0 0 {name=xd5_0}
N -50 1220 -100 1220 {lab=VDD}
C {lab_pin.sym} -100 1220 0 0 {name=l527 sig_type=std_logic lab=VDD}
N -50 1240 -100 1240 {lab=p5_1}
C {lab_pin.sym} -100 1240 0 0 {name=l528 sig_type=std_logic lab=p5_1}
N -50 1260 -100 1260 {lab=G1}
C {lab_pin.sym} -100 1260 0 0 {name=l529 sig_type=std_logic lab=G1}
N -50 1280 -100 1280 {lab=G1B}
C {lab_pin.sym} -100 1280 0 0 {name=l530 sig_type=std_logic lab=G1B}
N -50 1300 -100 1300 {lab=VSS}
C {lab_pin.sym} -100 1300 0 0 {name=l531 sig_type=std_logic lab=VSS}
N 250 1260 300 1260 {lab=q5_0}
C {lab_pin.sym} 300 1260 0 1 {name=l532 sig_type=std_logic lab=q5_0}
C {tgate.sym} 550 1100 0 0 {name=xc5_1}
N 400 1060 350 1060 {lab=VDD}
C {lab_pin.sym} 350 1060 0 0 {name=l533 sig_type=std_logic lab=VDD}
N 400 1080 350 1080 {lab=p5_2}
C {lab_pin.sym} 350 1080 0 0 {name=l534 sig_type=std_logic lab=p5_2}
N 400 1100 350 1100 {lab=G1B}
C {lab_pin.sym} 350 1100 0 0 {name=l535 sig_type=std_logic lab=G1B}
N 400 1120 350 1120 {lab=G1}
C {lab_pin.sym} 350 1120 0 0 {name=l536 sig_type=std_logic lab=G1}
N 400 1140 350 1140 {lab=VSS}
C {lab_pin.sym} 350 1140 0 0 {name=l537 sig_type=std_logic lab=VSS}
N 700 1100 750 1100 {lab=q5_1}
C {lab_pin.sym} 750 1100 0 1 {name=l538 sig_type=std_logic lab=q5_1}
C {tgate.sym} 550 1260 0 0 {name=xd5_1}
N 400 1220 350 1220 {lab=VDD}
C {lab_pin.sym} 350 1220 0 0 {name=l539 sig_type=std_logic lab=VDD}
N 400 1240 350 1240 {lab=p5_3}
C {lab_pin.sym} 350 1240 0 0 {name=l540 sig_type=std_logic lab=p5_3}
N 400 1260 350 1260 {lab=G1}
C {lab_pin.sym} 350 1260 0 0 {name=l541 sig_type=std_logic lab=G1}
N 400 1280 350 1280 {lab=G1B}
C {lab_pin.sym} 350 1280 0 0 {name=l542 sig_type=std_logic lab=G1B}
N 400 1300 350 1300 {lab=VSS}
C {lab_pin.sym} 350 1300 0 0 {name=l543 sig_type=std_logic lab=VSS}
N 700 1260 750 1260 {lab=q5_1}
C {lab_pin.sym} 750 1260 0 1 {name=l544 sig_type=std_logic lab=q5_1}
C {tgate.sym} 1100 1100 0 0 {name=xe5}
N 950 1060 900 1060 {lab=VDD}
C {lab_pin.sym} 900 1060 0 0 {name=l545 sig_type=std_logic lab=VDD}
N 950 1080 900 1080 {lab=q5_0}
C {lab_pin.sym} 900 1080 0 0 {name=l546 sig_type=std_logic lab=q5_0}
N 950 1100 900 1100 {lab=G2B}
C {lab_pin.sym} 900 1100 0 0 {name=l547 sig_type=std_logic lab=G2B}
N 950 1120 900 1120 {lab=G2}
C {lab_pin.sym} 900 1120 0 0 {name=l548 sig_type=std_logic lab=G2}
N 950 1140 900 1140 {lab=VSS}
C {lab_pin.sym} 900 1140 0 0 {name=l549 sig_type=std_logic lab=VSS}
N 1250 1100 1300 1100 {lab=r5}
C {lab_pin.sym} 1300 1100 0 1 {name=l550 sig_type=std_logic lab=r5}
C {tgate.sym} 1100 1260 0 0 {name=xf5}
N 950 1220 900 1220 {lab=VDD}
C {lab_pin.sym} 900 1220 0 0 {name=l551 sig_type=std_logic lab=VDD}
N 950 1240 900 1240 {lab=q5_1}
C {lab_pin.sym} 900 1240 0 0 {name=l552 sig_type=std_logic lab=q5_1}
N 950 1260 900 1260 {lab=G2}
C {lab_pin.sym} 900 1260 0 0 {name=l553 sig_type=std_logic lab=G2}
N 950 1280 900 1280 {lab=G2B}
C {lab_pin.sym} 900 1280 0 0 {name=l554 sig_type=std_logic lab=G2B}
N 950 1300 900 1300 {lab=VSS}
C {lab_pin.sym} 900 1300 0 0 {name=l555 sig_type=std_logic lab=VSS}
N 1250 1260 1300 1260 {lab=r5}
C {lab_pin.sym} 1300 1260 0 1 {name=l556 sig_type=std_logic lab=r5}
C {inv.sym} 1600 1100 0 0 {name=xi5}
N 1450 1080 1400 1080 {lab=VDD}
C {lab_pin.sym} 1400 1080 0 0 {name=l557 sig_type=std_logic lab=VDD}
N 1450 1100 1400 1100 {lab=r5}
C {lab_pin.sym} 1400 1100 0 0 {name=l558 sig_type=std_logic lab=r5}
N 1450 1120 1400 1120 {lab=VSS}
C {lab_pin.sym} 1400 1120 0 0 {name=l559 sig_type=std_logic lab=VSS}
N 1750 1100 1800 1100 {lab=rb5}
C {lab_pin.sym} 1800 1100 0 1 {name=l560 sig_type=std_logic lab=rb5}
C {inv.sym} 2100 1100 0 0 {name=xj5}
N 1950 1080 1900 1080 {lab=VDD}
C {lab_pin.sym} 1900 1080 0 0 {name=l561 sig_type=std_logic lab=VDD}
N 1950 1100 1900 1100 {lab=rb5}
C {lab_pin.sym} 1900 1100 0 0 {name=l562 sig_type=std_logic lab=rb5}
N 1950 1120 1900 1120 {lab=VSS}
C {lab_pin.sym} 1900 1120 0 0 {name=l563 sig_type=std_logic lab=VSS}
N 2250 1100 2300 1100 {lab=Y5}
C {lab_pin.sym} 2300 1100 0 1 {name=l564 sig_type=std_logic lab=Y5}
C {tgate.sym} -1800 1440 0 0 {name=xa6_0}
N -1950 1400 -2000 1400 {lab=VDD}
C {lab_pin.sym} -2000 1400 0 0 {name=l565 sig_type=std_logic lab=VDD}
N -1950 1420 -2000 1420 {lab=I0_6}
C {lab_pin.sym} -2000 1420 0 0 {name=l566 sig_type=std_logic lab=I0_6}
N -1950 1440 -2000 1440 {lab=G0B}
C {lab_pin.sym} -2000 1440 0 0 {name=l567 sig_type=std_logic lab=G0B}
N -1950 1460 -2000 1460 {lab=G0}
C {lab_pin.sym} -2000 1460 0 0 {name=l568 sig_type=std_logic lab=G0}
N -1950 1480 -2000 1480 {lab=VSS}
C {lab_pin.sym} -2000 1480 0 0 {name=l569 sig_type=std_logic lab=VSS}
N -1650 1440 -1600 1440 {lab=p6_0}
C {lab_pin.sym} -1600 1440 0 1 {name=l570 sig_type=std_logic lab=p6_0}
C {tgate.sym} -1800 1600 0 0 {name=xb6_0}
N -1950 1560 -2000 1560 {lab=VDD}
C {lab_pin.sym} -2000 1560 0 0 {name=l571 sig_type=std_logic lab=VDD}
N -1950 1580 -2000 1580 {lab=I1_6}
C {lab_pin.sym} -2000 1580 0 0 {name=l572 sig_type=std_logic lab=I1_6}
N -1950 1600 -2000 1600 {lab=G0}
C {lab_pin.sym} -2000 1600 0 0 {name=l573 sig_type=std_logic lab=G0}
N -1950 1620 -2000 1620 {lab=G0B}
C {lab_pin.sym} -2000 1620 0 0 {name=l574 sig_type=std_logic lab=G0B}
N -1950 1640 -2000 1640 {lab=VSS}
C {lab_pin.sym} -2000 1640 0 0 {name=l575 sig_type=std_logic lab=VSS}
N -1650 1600 -1600 1600 {lab=p6_0}
C {lab_pin.sym} -1600 1600 0 1 {name=l576 sig_type=std_logic lab=p6_0}
C {tgate.sym} -1350 1440 0 0 {name=xa6_1}
N -1500 1400 -1550 1400 {lab=VDD}
C {lab_pin.sym} -1550 1400 0 0 {name=l577 sig_type=std_logic lab=VDD}
N -1500 1420 -1550 1420 {lab=I2_6}
C {lab_pin.sym} -1550 1420 0 0 {name=l578 sig_type=std_logic lab=I2_6}
N -1500 1440 -1550 1440 {lab=G0B}
C {lab_pin.sym} -1550 1440 0 0 {name=l579 sig_type=std_logic lab=G0B}
N -1500 1460 -1550 1460 {lab=G0}
C {lab_pin.sym} -1550 1460 0 0 {name=l580 sig_type=std_logic lab=G0}
N -1500 1480 -1550 1480 {lab=VSS}
C {lab_pin.sym} -1550 1480 0 0 {name=l581 sig_type=std_logic lab=VSS}
N -1200 1440 -1150 1440 {lab=p6_1}
C {lab_pin.sym} -1150 1440 0 1 {name=l582 sig_type=std_logic lab=p6_1}
C {tgate.sym} -1350 1600 0 0 {name=xb6_1}
N -1500 1560 -1550 1560 {lab=VDD}
C {lab_pin.sym} -1550 1560 0 0 {name=l583 sig_type=std_logic lab=VDD}
N -1500 1580 -1550 1580 {lab=I3_6}
C {lab_pin.sym} -1550 1580 0 0 {name=l584 sig_type=std_logic lab=I3_6}
N -1500 1600 -1550 1600 {lab=G0}
C {lab_pin.sym} -1550 1600 0 0 {name=l585 sig_type=std_logic lab=G0}
N -1500 1620 -1550 1620 {lab=G0B}
C {lab_pin.sym} -1550 1620 0 0 {name=l586 sig_type=std_logic lab=G0B}
N -1500 1640 -1550 1640 {lab=VSS}
C {lab_pin.sym} -1550 1640 0 0 {name=l587 sig_type=std_logic lab=VSS}
N -1200 1600 -1150 1600 {lab=p6_1}
C {lab_pin.sym} -1150 1600 0 1 {name=l588 sig_type=std_logic lab=p6_1}
C {tgate.sym} -900 1440 0 0 {name=xa6_2}
N -1050 1400 -1100 1400 {lab=VDD}
C {lab_pin.sym} -1100 1400 0 0 {name=l589 sig_type=std_logic lab=VDD}
N -1050 1420 -1100 1420 {lab=I4_6}
C {lab_pin.sym} -1100 1420 0 0 {name=l590 sig_type=std_logic lab=I4_6}
N -1050 1440 -1100 1440 {lab=G0B}
C {lab_pin.sym} -1100 1440 0 0 {name=l591 sig_type=std_logic lab=G0B}
N -1050 1460 -1100 1460 {lab=G0}
C {lab_pin.sym} -1100 1460 0 0 {name=l592 sig_type=std_logic lab=G0}
N -1050 1480 -1100 1480 {lab=VSS}
C {lab_pin.sym} -1100 1480 0 0 {name=l593 sig_type=std_logic lab=VSS}
N -750 1440 -700 1440 {lab=p6_2}
C {lab_pin.sym} -700 1440 0 1 {name=l594 sig_type=std_logic lab=p6_2}
C {tgate.sym} -900 1600 0 0 {name=xb6_2}
N -1050 1560 -1100 1560 {lab=VDD}
C {lab_pin.sym} -1100 1560 0 0 {name=l595 sig_type=std_logic lab=VDD}
N -1050 1580 -1100 1580 {lab=I5_6}
C {lab_pin.sym} -1100 1580 0 0 {name=l596 sig_type=std_logic lab=I5_6}
N -1050 1600 -1100 1600 {lab=G0}
C {lab_pin.sym} -1100 1600 0 0 {name=l597 sig_type=std_logic lab=G0}
N -1050 1620 -1100 1620 {lab=G0B}
C {lab_pin.sym} -1100 1620 0 0 {name=l598 sig_type=std_logic lab=G0B}
N -1050 1640 -1100 1640 {lab=VSS}
C {lab_pin.sym} -1100 1640 0 0 {name=l599 sig_type=std_logic lab=VSS}
N -750 1600 -700 1600 {lab=p6_2}
C {lab_pin.sym} -700 1600 0 1 {name=l600 sig_type=std_logic lab=p6_2}
C {tgate.sym} -450 1440 0 0 {name=xa6_3}
N -600 1400 -650 1400 {lab=VDD}
C {lab_pin.sym} -650 1400 0 0 {name=l601 sig_type=std_logic lab=VDD}
N -600 1420 -650 1420 {lab=I6_6}
C {lab_pin.sym} -650 1420 0 0 {name=l602 sig_type=std_logic lab=I6_6}
N -600 1440 -650 1440 {lab=G0B}
C {lab_pin.sym} -650 1440 0 0 {name=l603 sig_type=std_logic lab=G0B}
N -600 1460 -650 1460 {lab=G0}
C {lab_pin.sym} -650 1460 0 0 {name=l604 sig_type=std_logic lab=G0}
N -600 1480 -650 1480 {lab=VSS}
C {lab_pin.sym} -650 1480 0 0 {name=l605 sig_type=std_logic lab=VSS}
N -300 1440 -250 1440 {lab=p6_3}
C {lab_pin.sym} -250 1440 0 1 {name=l606 sig_type=std_logic lab=p6_3}
C {tgate.sym} -450 1600 0 0 {name=xb6_3}
N -600 1560 -650 1560 {lab=VDD}
C {lab_pin.sym} -650 1560 0 0 {name=l607 sig_type=std_logic lab=VDD}
N -600 1580 -650 1580 {lab=VSS}
C {lab_pin.sym} -650 1580 0 0 {name=l608 sig_type=std_logic lab=VSS}
N -600 1600 -650 1600 {lab=G0}
C {lab_pin.sym} -650 1600 0 0 {name=l609 sig_type=std_logic lab=G0}
N -600 1620 -650 1620 {lab=G0B}
C {lab_pin.sym} -650 1620 0 0 {name=l610 sig_type=std_logic lab=G0B}
N -600 1640 -650 1640 {lab=VSS}
C {lab_pin.sym} -650 1640 0 0 {name=l611 sig_type=std_logic lab=VSS}
N -300 1600 -250 1600 {lab=p6_3}
C {lab_pin.sym} -250 1600 0 1 {name=l612 sig_type=std_logic lab=p6_3}
C {tgate.sym} 100 1440 0 0 {name=xc6_0}
N -50 1400 -100 1400 {lab=VDD}
C {lab_pin.sym} -100 1400 0 0 {name=l613 sig_type=std_logic lab=VDD}
N -50 1420 -100 1420 {lab=p6_0}
C {lab_pin.sym} -100 1420 0 0 {name=l614 sig_type=std_logic lab=p6_0}
N -50 1440 -100 1440 {lab=G1B}
C {lab_pin.sym} -100 1440 0 0 {name=l615 sig_type=std_logic lab=G1B}
N -50 1460 -100 1460 {lab=G1}
C {lab_pin.sym} -100 1460 0 0 {name=l616 sig_type=std_logic lab=G1}
N -50 1480 -100 1480 {lab=VSS}
C {lab_pin.sym} -100 1480 0 0 {name=l617 sig_type=std_logic lab=VSS}
N 250 1440 300 1440 {lab=q6_0}
C {lab_pin.sym} 300 1440 0 1 {name=l618 sig_type=std_logic lab=q6_0}
C {tgate.sym} 100 1600 0 0 {name=xd6_0}
N -50 1560 -100 1560 {lab=VDD}
C {lab_pin.sym} -100 1560 0 0 {name=l619 sig_type=std_logic lab=VDD}
N -50 1580 -100 1580 {lab=p6_1}
C {lab_pin.sym} -100 1580 0 0 {name=l620 sig_type=std_logic lab=p6_1}
N -50 1600 -100 1600 {lab=G1}
C {lab_pin.sym} -100 1600 0 0 {name=l621 sig_type=std_logic lab=G1}
N -50 1620 -100 1620 {lab=G1B}
C {lab_pin.sym} -100 1620 0 0 {name=l622 sig_type=std_logic lab=G1B}
N -50 1640 -100 1640 {lab=VSS}
C {lab_pin.sym} -100 1640 0 0 {name=l623 sig_type=std_logic lab=VSS}
N 250 1600 300 1600 {lab=q6_0}
C {lab_pin.sym} 300 1600 0 1 {name=l624 sig_type=std_logic lab=q6_0}
C {tgate.sym} 550 1440 0 0 {name=xc6_1}
N 400 1400 350 1400 {lab=VDD}
C {lab_pin.sym} 350 1400 0 0 {name=l625 sig_type=std_logic lab=VDD}
N 400 1420 350 1420 {lab=p6_2}
C {lab_pin.sym} 350 1420 0 0 {name=l626 sig_type=std_logic lab=p6_2}
N 400 1440 350 1440 {lab=G1B}
C {lab_pin.sym} 350 1440 0 0 {name=l627 sig_type=std_logic lab=G1B}
N 400 1460 350 1460 {lab=G1}
C {lab_pin.sym} 350 1460 0 0 {name=l628 sig_type=std_logic lab=G1}
N 400 1480 350 1480 {lab=VSS}
C {lab_pin.sym} 350 1480 0 0 {name=l629 sig_type=std_logic lab=VSS}
N 700 1440 750 1440 {lab=q6_1}
C {lab_pin.sym} 750 1440 0 1 {name=l630 sig_type=std_logic lab=q6_1}
C {tgate.sym} 550 1600 0 0 {name=xd6_1}
N 400 1560 350 1560 {lab=VDD}
C {lab_pin.sym} 350 1560 0 0 {name=l631 sig_type=std_logic lab=VDD}
N 400 1580 350 1580 {lab=p6_3}
C {lab_pin.sym} 350 1580 0 0 {name=l632 sig_type=std_logic lab=p6_3}
N 400 1600 350 1600 {lab=G1}
C {lab_pin.sym} 350 1600 0 0 {name=l633 sig_type=std_logic lab=G1}
N 400 1620 350 1620 {lab=G1B}
C {lab_pin.sym} 350 1620 0 0 {name=l634 sig_type=std_logic lab=G1B}
N 400 1640 350 1640 {lab=VSS}
C {lab_pin.sym} 350 1640 0 0 {name=l635 sig_type=std_logic lab=VSS}
N 700 1600 750 1600 {lab=q6_1}
C {lab_pin.sym} 750 1600 0 1 {name=l636 sig_type=std_logic lab=q6_1}
C {tgate.sym} 1100 1440 0 0 {name=xe6}
N 950 1400 900 1400 {lab=VDD}
C {lab_pin.sym} 900 1400 0 0 {name=l637 sig_type=std_logic lab=VDD}
N 950 1420 900 1420 {lab=q6_0}
C {lab_pin.sym} 900 1420 0 0 {name=l638 sig_type=std_logic lab=q6_0}
N 950 1440 900 1440 {lab=G2B}
C {lab_pin.sym} 900 1440 0 0 {name=l639 sig_type=std_logic lab=G2B}
N 950 1460 900 1460 {lab=G2}
C {lab_pin.sym} 900 1460 0 0 {name=l640 sig_type=std_logic lab=G2}
N 950 1480 900 1480 {lab=VSS}
C {lab_pin.sym} 900 1480 0 0 {name=l641 sig_type=std_logic lab=VSS}
N 1250 1440 1300 1440 {lab=r6}
C {lab_pin.sym} 1300 1440 0 1 {name=l642 sig_type=std_logic lab=r6}
C {tgate.sym} 1100 1600 0 0 {name=xf6}
N 950 1560 900 1560 {lab=VDD}
C {lab_pin.sym} 900 1560 0 0 {name=l643 sig_type=std_logic lab=VDD}
N 950 1580 900 1580 {lab=q6_1}
C {lab_pin.sym} 900 1580 0 0 {name=l644 sig_type=std_logic lab=q6_1}
N 950 1600 900 1600 {lab=G2}
C {lab_pin.sym} 900 1600 0 0 {name=l645 sig_type=std_logic lab=G2}
N 950 1620 900 1620 {lab=G2B}
C {lab_pin.sym} 900 1620 0 0 {name=l646 sig_type=std_logic lab=G2B}
N 950 1640 900 1640 {lab=VSS}
C {lab_pin.sym} 900 1640 0 0 {name=l647 sig_type=std_logic lab=VSS}
N 1250 1600 1300 1600 {lab=r6}
C {lab_pin.sym} 1300 1600 0 1 {name=l648 sig_type=std_logic lab=r6}
C {inv.sym} 1600 1440 0 0 {name=xi6}
N 1450 1420 1400 1420 {lab=VDD}
C {lab_pin.sym} 1400 1420 0 0 {name=l649 sig_type=std_logic lab=VDD}
N 1450 1440 1400 1440 {lab=r6}
C {lab_pin.sym} 1400 1440 0 0 {name=l650 sig_type=std_logic lab=r6}
N 1450 1460 1400 1460 {lab=VSS}
C {lab_pin.sym} 1400 1460 0 0 {name=l651 sig_type=std_logic lab=VSS}
N 1750 1440 1800 1440 {lab=rb6}
C {lab_pin.sym} 1800 1440 0 1 {name=l652 sig_type=std_logic lab=rb6}
C {inv.sym} 2100 1440 0 0 {name=xj6}
N 1950 1420 1900 1420 {lab=VDD}
C {lab_pin.sym} 1900 1420 0 0 {name=l653 sig_type=std_logic lab=VDD}
N 1950 1440 1900 1440 {lab=rb6}
C {lab_pin.sym} 1900 1440 0 0 {name=l654 sig_type=std_logic lab=rb6}
N 1950 1460 1900 1460 {lab=VSS}
C {lab_pin.sym} 1900 1460 0 0 {name=l655 sig_type=std_logic lab=VSS}
N 2250 1440 2300 1440 {lab=Y6}
C {lab_pin.sym} 2300 1440 0 1 {name=l656 sig_type=std_logic lab=Y6}
C {tgate.sym} -1800 1780 0 0 {name=xa7_0}
N -1950 1740 -2000 1740 {lab=VDD}
C {lab_pin.sym} -2000 1740 0 0 {name=l657 sig_type=std_logic lab=VDD}
N -1950 1760 -2000 1760 {lab=I0_7}
C {lab_pin.sym} -2000 1760 0 0 {name=l658 sig_type=std_logic lab=I0_7}
N -1950 1780 -2000 1780 {lab=G0B}
C {lab_pin.sym} -2000 1780 0 0 {name=l659 sig_type=std_logic lab=G0B}
N -1950 1800 -2000 1800 {lab=G0}
C {lab_pin.sym} -2000 1800 0 0 {name=l660 sig_type=std_logic lab=G0}
N -1950 1820 -2000 1820 {lab=VSS}
C {lab_pin.sym} -2000 1820 0 0 {name=l661 sig_type=std_logic lab=VSS}
N -1650 1780 -1600 1780 {lab=p7_0}
C {lab_pin.sym} -1600 1780 0 1 {name=l662 sig_type=std_logic lab=p7_0}
C {tgate.sym} -1800 1940 0 0 {name=xb7_0}
N -1950 1900 -2000 1900 {lab=VDD}
C {lab_pin.sym} -2000 1900 0 0 {name=l663 sig_type=std_logic lab=VDD}
N -1950 1920 -2000 1920 {lab=I1_7}
C {lab_pin.sym} -2000 1920 0 0 {name=l664 sig_type=std_logic lab=I1_7}
N -1950 1940 -2000 1940 {lab=G0}
C {lab_pin.sym} -2000 1940 0 0 {name=l665 sig_type=std_logic lab=G0}
N -1950 1960 -2000 1960 {lab=G0B}
C {lab_pin.sym} -2000 1960 0 0 {name=l666 sig_type=std_logic lab=G0B}
N -1950 1980 -2000 1980 {lab=VSS}
C {lab_pin.sym} -2000 1980 0 0 {name=l667 sig_type=std_logic lab=VSS}
N -1650 1940 -1600 1940 {lab=p7_0}
C {lab_pin.sym} -1600 1940 0 1 {name=l668 sig_type=std_logic lab=p7_0}
C {tgate.sym} -1350 1780 0 0 {name=xa7_1}
N -1500 1740 -1550 1740 {lab=VDD}
C {lab_pin.sym} -1550 1740 0 0 {name=l669 sig_type=std_logic lab=VDD}
N -1500 1760 -1550 1760 {lab=I2_7}
C {lab_pin.sym} -1550 1760 0 0 {name=l670 sig_type=std_logic lab=I2_7}
N -1500 1780 -1550 1780 {lab=G0B}
C {lab_pin.sym} -1550 1780 0 0 {name=l671 sig_type=std_logic lab=G0B}
N -1500 1800 -1550 1800 {lab=G0}
C {lab_pin.sym} -1550 1800 0 0 {name=l672 sig_type=std_logic lab=G0}
N -1500 1820 -1550 1820 {lab=VSS}
C {lab_pin.sym} -1550 1820 0 0 {name=l673 sig_type=std_logic lab=VSS}
N -1200 1780 -1150 1780 {lab=p7_1}
C {lab_pin.sym} -1150 1780 0 1 {name=l674 sig_type=std_logic lab=p7_1}
C {tgate.sym} -1350 1940 0 0 {name=xb7_1}
N -1500 1900 -1550 1900 {lab=VDD}
C {lab_pin.sym} -1550 1900 0 0 {name=l675 sig_type=std_logic lab=VDD}
N -1500 1920 -1550 1920 {lab=I3_7}
C {lab_pin.sym} -1550 1920 0 0 {name=l676 sig_type=std_logic lab=I3_7}
N -1500 1940 -1550 1940 {lab=G0}
C {lab_pin.sym} -1550 1940 0 0 {name=l677 sig_type=std_logic lab=G0}
N -1500 1960 -1550 1960 {lab=G0B}
C {lab_pin.sym} -1550 1960 0 0 {name=l678 sig_type=std_logic lab=G0B}
N -1500 1980 -1550 1980 {lab=VSS}
C {lab_pin.sym} -1550 1980 0 0 {name=l679 sig_type=std_logic lab=VSS}
N -1200 1940 -1150 1940 {lab=p7_1}
C {lab_pin.sym} -1150 1940 0 1 {name=l680 sig_type=std_logic lab=p7_1}
C {tgate.sym} -900 1780 0 0 {name=xa7_2}
N -1050 1740 -1100 1740 {lab=VDD}
C {lab_pin.sym} -1100 1740 0 0 {name=l681 sig_type=std_logic lab=VDD}
N -1050 1760 -1100 1760 {lab=I4_7}
C {lab_pin.sym} -1100 1760 0 0 {name=l682 sig_type=std_logic lab=I4_7}
N -1050 1780 -1100 1780 {lab=G0B}
C {lab_pin.sym} -1100 1780 0 0 {name=l683 sig_type=std_logic lab=G0B}
N -1050 1800 -1100 1800 {lab=G0}
C {lab_pin.sym} -1100 1800 0 0 {name=l684 sig_type=std_logic lab=G0}
N -1050 1820 -1100 1820 {lab=VSS}
C {lab_pin.sym} -1100 1820 0 0 {name=l685 sig_type=std_logic lab=VSS}
N -750 1780 -700 1780 {lab=p7_2}
C {lab_pin.sym} -700 1780 0 1 {name=l686 sig_type=std_logic lab=p7_2}
C {tgate.sym} -900 1940 0 0 {name=xb7_2}
N -1050 1900 -1100 1900 {lab=VDD}
C {lab_pin.sym} -1100 1900 0 0 {name=l687 sig_type=std_logic lab=VDD}
N -1050 1920 -1100 1920 {lab=I5_7}
C {lab_pin.sym} -1100 1920 0 0 {name=l688 sig_type=std_logic lab=I5_7}
N -1050 1940 -1100 1940 {lab=G0}
C {lab_pin.sym} -1100 1940 0 0 {name=l689 sig_type=std_logic lab=G0}
N -1050 1960 -1100 1960 {lab=G0B}
C {lab_pin.sym} -1100 1960 0 0 {name=l690 sig_type=std_logic lab=G0B}
N -1050 1980 -1100 1980 {lab=VSS}
C {lab_pin.sym} -1100 1980 0 0 {name=l691 sig_type=std_logic lab=VSS}
N -750 1940 -700 1940 {lab=p7_2}
C {lab_pin.sym} -700 1940 0 1 {name=l692 sig_type=std_logic lab=p7_2}
C {tgate.sym} -450 1780 0 0 {name=xa7_3}
N -600 1740 -650 1740 {lab=VDD}
C {lab_pin.sym} -650 1740 0 0 {name=l693 sig_type=std_logic lab=VDD}
N -600 1760 -650 1760 {lab=I6_7}
C {lab_pin.sym} -650 1760 0 0 {name=l694 sig_type=std_logic lab=I6_7}
N -600 1780 -650 1780 {lab=G0B}
C {lab_pin.sym} -650 1780 0 0 {name=l695 sig_type=std_logic lab=G0B}
N -600 1800 -650 1800 {lab=G0}
C {lab_pin.sym} -650 1800 0 0 {name=l696 sig_type=std_logic lab=G0}
N -600 1820 -650 1820 {lab=VSS}
C {lab_pin.sym} -650 1820 0 0 {name=l697 sig_type=std_logic lab=VSS}
N -300 1780 -250 1780 {lab=p7_3}
C {lab_pin.sym} -250 1780 0 1 {name=l698 sig_type=std_logic lab=p7_3}
C {tgate.sym} -450 1940 0 0 {name=xb7_3}
N -600 1900 -650 1900 {lab=VDD}
C {lab_pin.sym} -650 1900 0 0 {name=l699 sig_type=std_logic lab=VDD}
N -600 1920 -650 1920 {lab=VSS}
C {lab_pin.sym} -650 1920 0 0 {name=l700 sig_type=std_logic lab=VSS}
N -600 1940 -650 1940 {lab=G0}
C {lab_pin.sym} -650 1940 0 0 {name=l701 sig_type=std_logic lab=G0}
N -600 1960 -650 1960 {lab=G0B}
C {lab_pin.sym} -650 1960 0 0 {name=l702 sig_type=std_logic lab=G0B}
N -600 1980 -650 1980 {lab=VSS}
C {lab_pin.sym} -650 1980 0 0 {name=l703 sig_type=std_logic lab=VSS}
N -300 1940 -250 1940 {lab=p7_3}
C {lab_pin.sym} -250 1940 0 1 {name=l704 sig_type=std_logic lab=p7_3}
C {tgate.sym} 100 1780 0 0 {name=xc7_0}
N -50 1740 -100 1740 {lab=VDD}
C {lab_pin.sym} -100 1740 0 0 {name=l705 sig_type=std_logic lab=VDD}
N -50 1760 -100 1760 {lab=p7_0}
C {lab_pin.sym} -100 1760 0 0 {name=l706 sig_type=std_logic lab=p7_0}
N -50 1780 -100 1780 {lab=G1B}
C {lab_pin.sym} -100 1780 0 0 {name=l707 sig_type=std_logic lab=G1B}
N -50 1800 -100 1800 {lab=G1}
C {lab_pin.sym} -100 1800 0 0 {name=l708 sig_type=std_logic lab=G1}
N -50 1820 -100 1820 {lab=VSS}
C {lab_pin.sym} -100 1820 0 0 {name=l709 sig_type=std_logic lab=VSS}
N 250 1780 300 1780 {lab=q7_0}
C {lab_pin.sym} 300 1780 0 1 {name=l710 sig_type=std_logic lab=q7_0}
C {tgate.sym} 100 1940 0 0 {name=xd7_0}
N -50 1900 -100 1900 {lab=VDD}
C {lab_pin.sym} -100 1900 0 0 {name=l711 sig_type=std_logic lab=VDD}
N -50 1920 -100 1920 {lab=p7_1}
C {lab_pin.sym} -100 1920 0 0 {name=l712 sig_type=std_logic lab=p7_1}
N -50 1940 -100 1940 {lab=G1}
C {lab_pin.sym} -100 1940 0 0 {name=l713 sig_type=std_logic lab=G1}
N -50 1960 -100 1960 {lab=G1B}
C {lab_pin.sym} -100 1960 0 0 {name=l714 sig_type=std_logic lab=G1B}
N -50 1980 -100 1980 {lab=VSS}
C {lab_pin.sym} -100 1980 0 0 {name=l715 sig_type=std_logic lab=VSS}
N 250 1940 300 1940 {lab=q7_0}
C {lab_pin.sym} 300 1940 0 1 {name=l716 sig_type=std_logic lab=q7_0}
C {tgate.sym} 550 1780 0 0 {name=xc7_1}
N 400 1740 350 1740 {lab=VDD}
C {lab_pin.sym} 350 1740 0 0 {name=l717 sig_type=std_logic lab=VDD}
N 400 1760 350 1760 {lab=p7_2}
C {lab_pin.sym} 350 1760 0 0 {name=l718 sig_type=std_logic lab=p7_2}
N 400 1780 350 1780 {lab=G1B}
C {lab_pin.sym} 350 1780 0 0 {name=l719 sig_type=std_logic lab=G1B}
N 400 1800 350 1800 {lab=G1}
C {lab_pin.sym} 350 1800 0 0 {name=l720 sig_type=std_logic lab=G1}
N 400 1820 350 1820 {lab=VSS}
C {lab_pin.sym} 350 1820 0 0 {name=l721 sig_type=std_logic lab=VSS}
N 700 1780 750 1780 {lab=q7_1}
C {lab_pin.sym} 750 1780 0 1 {name=l722 sig_type=std_logic lab=q7_1}
C {tgate.sym} 550 1940 0 0 {name=xd7_1}
N 400 1900 350 1900 {lab=VDD}
C {lab_pin.sym} 350 1900 0 0 {name=l723 sig_type=std_logic lab=VDD}
N 400 1920 350 1920 {lab=p7_3}
C {lab_pin.sym} 350 1920 0 0 {name=l724 sig_type=std_logic lab=p7_3}
N 400 1940 350 1940 {lab=G1}
C {lab_pin.sym} 350 1940 0 0 {name=l725 sig_type=std_logic lab=G1}
N 400 1960 350 1960 {lab=G1B}
C {lab_pin.sym} 350 1960 0 0 {name=l726 sig_type=std_logic lab=G1B}
N 400 1980 350 1980 {lab=VSS}
C {lab_pin.sym} 350 1980 0 0 {name=l727 sig_type=std_logic lab=VSS}
N 700 1940 750 1940 {lab=q7_1}
C {lab_pin.sym} 750 1940 0 1 {name=l728 sig_type=std_logic lab=q7_1}
C {tgate.sym} 1100 1780 0 0 {name=xe7}
N 950 1740 900 1740 {lab=VDD}
C {lab_pin.sym} 900 1740 0 0 {name=l729 sig_type=std_logic lab=VDD}
N 950 1760 900 1760 {lab=q7_0}
C {lab_pin.sym} 900 1760 0 0 {name=l730 sig_type=std_logic lab=q7_0}
N 950 1780 900 1780 {lab=G2B}
C {lab_pin.sym} 900 1780 0 0 {name=l731 sig_type=std_logic lab=G2B}
N 950 1800 900 1800 {lab=G2}
C {lab_pin.sym} 900 1800 0 0 {name=l732 sig_type=std_logic lab=G2}
N 950 1820 900 1820 {lab=VSS}
C {lab_pin.sym} 900 1820 0 0 {name=l733 sig_type=std_logic lab=VSS}
N 1250 1780 1300 1780 {lab=r7}
C {lab_pin.sym} 1300 1780 0 1 {name=l734 sig_type=std_logic lab=r7}
C {tgate.sym} 1100 1940 0 0 {name=xf7}
N 950 1900 900 1900 {lab=VDD}
C {lab_pin.sym} 900 1900 0 0 {name=l735 sig_type=std_logic lab=VDD}
N 950 1920 900 1920 {lab=q7_1}
C {lab_pin.sym} 900 1920 0 0 {name=l736 sig_type=std_logic lab=q7_1}
N 950 1940 900 1940 {lab=G2}
C {lab_pin.sym} 900 1940 0 0 {name=l737 sig_type=std_logic lab=G2}
N 950 1960 900 1960 {lab=G2B}
C {lab_pin.sym} 900 1960 0 0 {name=l738 sig_type=std_logic lab=G2B}
N 950 1980 900 1980 {lab=VSS}
C {lab_pin.sym} 900 1980 0 0 {name=l739 sig_type=std_logic lab=VSS}
N 1250 1940 1300 1940 {lab=r7}
C {lab_pin.sym} 1300 1940 0 1 {name=l740 sig_type=std_logic lab=r7}
C {inv.sym} 1600 1780 0 0 {name=xi7}
N 1450 1760 1400 1760 {lab=VDD}
C {lab_pin.sym} 1400 1760 0 0 {name=l741 sig_type=std_logic lab=VDD}
N 1450 1780 1400 1780 {lab=r7}
C {lab_pin.sym} 1400 1780 0 0 {name=l742 sig_type=std_logic lab=r7}
N 1450 1800 1400 1800 {lab=VSS}
C {lab_pin.sym} 1400 1800 0 0 {name=l743 sig_type=std_logic lab=VSS}
N 1750 1780 1800 1780 {lab=rb7}
C {lab_pin.sym} 1800 1780 0 1 {name=l744 sig_type=std_logic lab=rb7}
C {inv.sym} 2100 1780 0 0 {name=xj7}
N 1950 1760 1900 1760 {lab=VDD}
C {lab_pin.sym} 1900 1760 0 0 {name=l745 sig_type=std_logic lab=VDD}
N 1950 1780 1900 1780 {lab=rb7}
C {lab_pin.sym} 1900 1780 0 0 {name=l746 sig_type=std_logic lab=rb7}
N 1950 1800 1900 1800 {lab=VSS}
C {lab_pin.sym} 1900 1800 0 0 {name=l747 sig_type=std_logic lab=VSS}
N 2250 1780 2300 1780 {lab=Y7}
C {lab_pin.sym} 2300 1780 0 1 {name=l748 sig_type=std_logic lab=Y7}
C {ipin.sym} -2600 -1100 0 0 {name=p_VDD lab=VDD}
N -2600 -1100 -2570 -1100 {lab=VDD}
C {lab_pin.sym} -2570 -1100 0 1 {name=l749 sig_type=std_logic lab=VDD}
C {ipin.sym} -2600 -1060 0 0 {name=p_I0_0 lab=I0_0}
N -2600 -1060 -2570 -1060 {lab=I0_0}
C {lab_pin.sym} -2570 -1060 0 1 {name=l750 sig_type=std_logic lab=I0_0}
C {ipin.sym} -2600 -1020 0 0 {name=p_I0_1 lab=I0_1}
N -2600 -1020 -2570 -1020 {lab=I0_1}
C {lab_pin.sym} -2570 -1020 0 1 {name=l751 sig_type=std_logic lab=I0_1}
C {ipin.sym} -2600 -980 0 0 {name=p_I0_2 lab=I0_2}
N -2600 -980 -2570 -980 {lab=I0_2}
C {lab_pin.sym} -2570 -980 0 1 {name=l752 sig_type=std_logic lab=I0_2}
C {ipin.sym} -2600 -940 0 0 {name=p_I0_3 lab=I0_3}
N -2600 -940 -2570 -940 {lab=I0_3}
C {lab_pin.sym} -2570 -940 0 1 {name=l753 sig_type=std_logic lab=I0_3}
C {ipin.sym} -2600 -900 0 0 {name=p_I0_4 lab=I0_4}
N -2600 -900 -2570 -900 {lab=I0_4}
C {lab_pin.sym} -2570 -900 0 1 {name=l754 sig_type=std_logic lab=I0_4}
C {ipin.sym} -2600 -860 0 0 {name=p_I0_5 lab=I0_5}
N -2600 -860 -2570 -860 {lab=I0_5}
C {lab_pin.sym} -2570 -860 0 1 {name=l755 sig_type=std_logic lab=I0_5}
C {ipin.sym} -2600 -820 0 0 {name=p_I0_6 lab=I0_6}
N -2600 -820 -2570 -820 {lab=I0_6}
C {lab_pin.sym} -2570 -820 0 1 {name=l756 sig_type=std_logic lab=I0_6}
C {ipin.sym} -2600 -780 0 0 {name=p_I0_7 lab=I0_7}
N -2600 -780 -2570 -780 {lab=I0_7}
C {lab_pin.sym} -2570 -780 0 1 {name=l757 sig_type=std_logic lab=I0_7}
C {ipin.sym} -2600 -740 0 0 {name=p_I1_0 lab=I1_0}
N -2600 -740 -2570 -740 {lab=I1_0}
C {lab_pin.sym} -2570 -740 0 1 {name=l758 sig_type=std_logic lab=I1_0}
C {ipin.sym} -2600 -700 0 0 {name=p_I1_1 lab=I1_1}
N -2600 -700 -2570 -700 {lab=I1_1}
C {lab_pin.sym} -2570 -700 0 1 {name=l759 sig_type=std_logic lab=I1_1}
C {ipin.sym} -2600 -660 0 0 {name=p_I1_2 lab=I1_2}
N -2600 -660 -2570 -660 {lab=I1_2}
C {lab_pin.sym} -2570 -660 0 1 {name=l760 sig_type=std_logic lab=I1_2}
C {ipin.sym} -2600 -620 0 0 {name=p_I1_3 lab=I1_3}
N -2600 -620 -2570 -620 {lab=I1_3}
C {lab_pin.sym} -2570 -620 0 1 {name=l761 sig_type=std_logic lab=I1_3}
C {ipin.sym} -2600 -580 0 0 {name=p_I1_4 lab=I1_4}
N -2600 -580 -2570 -580 {lab=I1_4}
C {lab_pin.sym} -2570 -580 0 1 {name=l762 sig_type=std_logic lab=I1_4}
C {ipin.sym} -2600 -540 0 0 {name=p_I1_5 lab=I1_5}
N -2600 -540 -2570 -540 {lab=I1_5}
C {lab_pin.sym} -2570 -540 0 1 {name=l763 sig_type=std_logic lab=I1_5}
C {ipin.sym} -2600 -500 0 0 {name=p_I1_6 lab=I1_6}
N -2600 -500 -2570 -500 {lab=I1_6}
C {lab_pin.sym} -2570 -500 0 1 {name=l764 sig_type=std_logic lab=I1_6}
C {ipin.sym} -2600 -460 0 0 {name=p_I1_7 lab=I1_7}
N -2600 -460 -2570 -460 {lab=I1_7}
C {lab_pin.sym} -2570 -460 0 1 {name=l765 sig_type=std_logic lab=I1_7}
C {ipin.sym} -2600 -420 0 0 {name=p_I2_0 lab=I2_0}
N -2600 -420 -2570 -420 {lab=I2_0}
C {lab_pin.sym} -2570 -420 0 1 {name=l766 sig_type=std_logic lab=I2_0}
C {ipin.sym} -2600 -380 0 0 {name=p_I2_1 lab=I2_1}
N -2600 -380 -2570 -380 {lab=I2_1}
C {lab_pin.sym} -2570 -380 0 1 {name=l767 sig_type=std_logic lab=I2_1}
C {ipin.sym} -2600 -340 0 0 {name=p_I2_2 lab=I2_2}
N -2600 -340 -2570 -340 {lab=I2_2}
C {lab_pin.sym} -2570 -340 0 1 {name=l768 sig_type=std_logic lab=I2_2}
C {ipin.sym} -2600 -300 0 0 {name=p_I2_3 lab=I2_3}
N -2600 -300 -2570 -300 {lab=I2_3}
C {lab_pin.sym} -2570 -300 0 1 {name=l769 sig_type=std_logic lab=I2_3}
C {ipin.sym} -2600 -260 0 0 {name=p_I2_4 lab=I2_4}
N -2600 -260 -2570 -260 {lab=I2_4}
C {lab_pin.sym} -2570 -260 0 1 {name=l770 sig_type=std_logic lab=I2_4}
C {ipin.sym} -2600 -220 0 0 {name=p_I2_5 lab=I2_5}
N -2600 -220 -2570 -220 {lab=I2_5}
C {lab_pin.sym} -2570 -220 0 1 {name=l771 sig_type=std_logic lab=I2_5}
C {ipin.sym} -2600 -180 0 0 {name=p_I2_6 lab=I2_6}
N -2600 -180 -2570 -180 {lab=I2_6}
C {lab_pin.sym} -2570 -180 0 1 {name=l772 sig_type=std_logic lab=I2_6}
C {ipin.sym} -2600 -140 0 0 {name=p_I2_7 lab=I2_7}
N -2600 -140 -2570 -140 {lab=I2_7}
C {lab_pin.sym} -2570 -140 0 1 {name=l773 sig_type=std_logic lab=I2_7}
C {ipin.sym} -2600 -100 0 0 {name=p_I3_0 lab=I3_0}
N -2600 -100 -2570 -100 {lab=I3_0}
C {lab_pin.sym} -2570 -100 0 1 {name=l774 sig_type=std_logic lab=I3_0}
C {ipin.sym} -2600 -60 0 0 {name=p_I3_1 lab=I3_1}
N -2600 -60 -2570 -60 {lab=I3_1}
C {lab_pin.sym} -2570 -60 0 1 {name=l775 sig_type=std_logic lab=I3_1}
C {ipin.sym} -2600 -20 0 0 {name=p_I3_2 lab=I3_2}
N -2600 -20 -2570 -20 {lab=I3_2}
C {lab_pin.sym} -2570 -20 0 1 {name=l776 sig_type=std_logic lab=I3_2}
C {ipin.sym} -2600 20 0 0 {name=p_I3_3 lab=I3_3}
N -2600 20 -2570 20 {lab=I3_3}
C {lab_pin.sym} -2570 20 0 1 {name=l777 sig_type=std_logic lab=I3_3}
C {ipin.sym} -2600 60 0 0 {name=p_I3_4 lab=I3_4}
N -2600 60 -2570 60 {lab=I3_4}
C {lab_pin.sym} -2570 60 0 1 {name=l778 sig_type=std_logic lab=I3_4}
C {ipin.sym} -2600 100 0 0 {name=p_I3_5 lab=I3_5}
N -2600 100 -2570 100 {lab=I3_5}
C {lab_pin.sym} -2570 100 0 1 {name=l779 sig_type=std_logic lab=I3_5}
C {ipin.sym} -2600 140 0 0 {name=p_I3_6 lab=I3_6}
N -2600 140 -2570 140 {lab=I3_6}
C {lab_pin.sym} -2570 140 0 1 {name=l780 sig_type=std_logic lab=I3_6}
C {ipin.sym} -2600 180 0 0 {name=p_I3_7 lab=I3_7}
N -2600 180 -2570 180 {lab=I3_7}
C {lab_pin.sym} -2570 180 0 1 {name=l781 sig_type=std_logic lab=I3_7}
C {ipin.sym} -2600 220 0 0 {name=p_I4_0 lab=I4_0}
N -2600 220 -2570 220 {lab=I4_0}
C {lab_pin.sym} -2570 220 0 1 {name=l782 sig_type=std_logic lab=I4_0}
C {ipin.sym} -2600 260 0 0 {name=p_I4_1 lab=I4_1}
N -2600 260 -2570 260 {lab=I4_1}
C {lab_pin.sym} -2570 260 0 1 {name=l783 sig_type=std_logic lab=I4_1}
C {ipin.sym} -2600 300 0 0 {name=p_I4_2 lab=I4_2}
N -2600 300 -2570 300 {lab=I4_2}
C {lab_pin.sym} -2570 300 0 1 {name=l784 sig_type=std_logic lab=I4_2}
C {ipin.sym} -2600 340 0 0 {name=p_I4_3 lab=I4_3}
N -2600 340 -2570 340 {lab=I4_3}
C {lab_pin.sym} -2570 340 0 1 {name=l785 sig_type=std_logic lab=I4_3}
C {ipin.sym} -2600 380 0 0 {name=p_I4_4 lab=I4_4}
N -2600 380 -2570 380 {lab=I4_4}
C {lab_pin.sym} -2570 380 0 1 {name=l786 sig_type=std_logic lab=I4_4}
C {ipin.sym} -2600 420 0 0 {name=p_I4_5 lab=I4_5}
N -2600 420 -2570 420 {lab=I4_5}
C {lab_pin.sym} -2570 420 0 1 {name=l787 sig_type=std_logic lab=I4_5}
C {ipin.sym} -2600 460 0 0 {name=p_I4_6 lab=I4_6}
N -2600 460 -2570 460 {lab=I4_6}
C {lab_pin.sym} -2570 460 0 1 {name=l788 sig_type=std_logic lab=I4_6}
C {ipin.sym} -2600 500 0 0 {name=p_I4_7 lab=I4_7}
N -2600 500 -2570 500 {lab=I4_7}
C {lab_pin.sym} -2570 500 0 1 {name=l789 sig_type=std_logic lab=I4_7}
C {ipin.sym} -2600 540 0 0 {name=p_I5_0 lab=I5_0}
N -2600 540 -2570 540 {lab=I5_0}
C {lab_pin.sym} -2570 540 0 1 {name=l790 sig_type=std_logic lab=I5_0}
C {ipin.sym} -2600 580 0 0 {name=p_I5_1 lab=I5_1}
N -2600 580 -2570 580 {lab=I5_1}
C {lab_pin.sym} -2570 580 0 1 {name=l791 sig_type=std_logic lab=I5_1}
C {ipin.sym} -2600 620 0 0 {name=p_I5_2 lab=I5_2}
N -2600 620 -2570 620 {lab=I5_2}
C {lab_pin.sym} -2570 620 0 1 {name=l792 sig_type=std_logic lab=I5_2}
C {ipin.sym} -2600 660 0 0 {name=p_I5_3 lab=I5_3}
N -2600 660 -2570 660 {lab=I5_3}
C {lab_pin.sym} -2570 660 0 1 {name=l793 sig_type=std_logic lab=I5_3}
C {ipin.sym} -2600 700 0 0 {name=p_I5_4 lab=I5_4}
N -2600 700 -2570 700 {lab=I5_4}
C {lab_pin.sym} -2570 700 0 1 {name=l794 sig_type=std_logic lab=I5_4}
C {ipin.sym} -2600 740 0 0 {name=p_I5_5 lab=I5_5}
N -2600 740 -2570 740 {lab=I5_5}
C {lab_pin.sym} -2570 740 0 1 {name=l795 sig_type=std_logic lab=I5_5}
C {ipin.sym} -2600 780 0 0 {name=p_I5_6 lab=I5_6}
N -2600 780 -2570 780 {lab=I5_6}
C {lab_pin.sym} -2570 780 0 1 {name=l796 sig_type=std_logic lab=I5_6}
C {ipin.sym} -2600 820 0 0 {name=p_I5_7 lab=I5_7}
N -2600 820 -2570 820 {lab=I5_7}
C {lab_pin.sym} -2570 820 0 1 {name=l797 sig_type=std_logic lab=I5_7}
C {ipin.sym} -2600 860 0 0 {name=p_I6_0 lab=I6_0}
N -2600 860 -2570 860 {lab=I6_0}
C {lab_pin.sym} -2570 860 0 1 {name=l798 sig_type=std_logic lab=I6_0}
C {ipin.sym} -2600 900 0 0 {name=p_I6_1 lab=I6_1}
N -2600 900 -2570 900 {lab=I6_1}
C {lab_pin.sym} -2570 900 0 1 {name=l799 sig_type=std_logic lab=I6_1}
C {ipin.sym} -2600 940 0 0 {name=p_I6_2 lab=I6_2}
N -2600 940 -2570 940 {lab=I6_2}
C {lab_pin.sym} -2570 940 0 1 {name=l800 sig_type=std_logic lab=I6_2}
C {ipin.sym} -2600 980 0 0 {name=p_I6_3 lab=I6_3}
N -2600 980 -2570 980 {lab=I6_3}
C {lab_pin.sym} -2570 980 0 1 {name=l801 sig_type=std_logic lab=I6_3}
C {ipin.sym} -2600 1020 0 0 {name=p_I6_4 lab=I6_4}
N -2600 1020 -2570 1020 {lab=I6_4}
C {lab_pin.sym} -2570 1020 0 1 {name=l802 sig_type=std_logic lab=I6_4}
C {ipin.sym} -2600 1060 0 0 {name=p_I6_5 lab=I6_5}
N -2600 1060 -2570 1060 {lab=I6_5}
C {lab_pin.sym} -2570 1060 0 1 {name=l803 sig_type=std_logic lab=I6_5}
C {ipin.sym} -2600 1100 0 0 {name=p_I6_6 lab=I6_6}
N -2600 1100 -2570 1100 {lab=I6_6}
C {lab_pin.sym} -2570 1100 0 1 {name=l804 sig_type=std_logic lab=I6_6}
C {ipin.sym} -2600 1140 0 0 {name=p_I6_7 lab=I6_7}
N -2600 1140 -2570 1140 {lab=I6_7}
C {lab_pin.sym} -2570 1140 0 1 {name=l805 sig_type=std_logic lab=I6_7}
C {ipin.sym} -2600 1180 0 0 {name=p_G0 lab=G0}
N -2600 1180 -2570 1180 {lab=G0}
C {lab_pin.sym} -2570 1180 0 1 {name=l806 sig_type=std_logic lab=G0}
C {ipin.sym} -2600 1220 0 0 {name=p_G1 lab=G1}
N -2600 1220 -2570 1220 {lab=G1}
C {lab_pin.sym} -2570 1220 0 1 {name=l807 sig_type=std_logic lab=G1}
C {ipin.sym} -2600 1260 0 0 {name=p_G2 lab=G2}
N -2600 1260 -2570 1260 {lab=G2}
C {lab_pin.sym} -2570 1260 0 1 {name=l808 sig_type=std_logic lab=G2}
C {ipin.sym} -2600 1300 0 0 {name=p_VSS lab=VSS}
N -2600 1300 -2570 1300 {lab=VSS}
C {lab_pin.sym} -2570 1300 0 1 {name=l809 sig_type=std_logic lab=VSS}
C {opin.sym} 2600 -1100 0 0 {name=p_Y0 lab=Y0}
N 2570 -1100 2600 -1100 {lab=Y0}
C {lab_pin.sym} 2570 -1100 0 0 {name=l810 sig_type=std_logic lab=Y0}
C {opin.sym} 2600 -1060 0 0 {name=p_Y1 lab=Y1}
N 2570 -1060 2600 -1060 {lab=Y1}
C {lab_pin.sym} 2570 -1060 0 0 {name=l811 sig_type=std_logic lab=Y1}
C {opin.sym} 2600 -1020 0 0 {name=p_Y2 lab=Y2}
N 2570 -1020 2600 -1020 {lab=Y2}
C {lab_pin.sym} 2570 -1020 0 0 {name=l812 sig_type=std_logic lab=Y2}
C {opin.sym} 2600 -980 0 0 {name=p_Y3 lab=Y3}
N 2570 -980 2600 -980 {lab=Y3}
C {lab_pin.sym} 2570 -980 0 0 {name=l813 sig_type=std_logic lab=Y3}
C {opin.sym} 2600 -940 0 0 {name=p_Y4 lab=Y4}
N 2570 -940 2600 -940 {lab=Y4}
C {lab_pin.sym} 2570 -940 0 0 {name=l814 sig_type=std_logic lab=Y4}
C {opin.sym} 2600 -900 0 0 {name=p_Y5 lab=Y5}
N 2570 -900 2600 -900 {lab=Y5}
C {lab_pin.sym} 2570 -900 0 0 {name=l815 sig_type=std_logic lab=Y5}
C {opin.sym} 2600 -860 0 0 {name=p_Y6 lab=Y6}
N 2570 -860 2600 -860 {lab=Y6}
C {lab_pin.sym} 2570 -860 0 0 {name=l816 sig_type=std_logic lab=Y6}
C {opin.sym} 2600 -820 0 0 {name=p_Y7 lab=Y7}
N 2570 -820 2600 -820 {lab=Y7}
C {lab_pin.sym} 2570 -820 0 0 {name=l817 sig_type=std_logic lab=Y7}
