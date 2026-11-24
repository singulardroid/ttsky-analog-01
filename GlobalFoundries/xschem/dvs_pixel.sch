v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {dvs_pixel  -  tile pixel B: classic DVS (Lichtsteiner 2008 topology, off patent since 2026-05-29)} -400 -700 0 0 0.6 0.6 {layer=4}
T {= davis_pixel_v2 without the APS: Mfb drain (VFB) tied to VDD. Same biases as A.} -400 -640 0 0 0.3 0.3 {}
C {symbols/diode_nw2ps_03v3.sym} -950 100 0 0 {name=D1
model=diode_nw2ps_03v3
r_w=8u
r_l=8u
m=1}
N -950 70 -950 30 {lab=VSS}
C {lab_pin.sym} -950 30 3 1 {name=l1 sig_type=std_logic lab=VSS}
N -950 130 -950 170 {lab=PD}
C {lab_pin.sym} -950 170 1 1 {name=l2 sig_type=std_logic lab=PD}
C {logpr_c.sym} -500 -250 0 0 {name=x3}
N -650 -280 -700 -280 {lab=VDD}
C {lab_pin.sym} -700 -280 0 0 {name=l3 sig_type=std_logic lab=VDD}
N -650 -260 -700 -260 {lab=VPR}
C {lab_pin.sym} -700 -260 0 0 {name=l4 sig_type=std_logic lab=VPR}
N -650 -240 -700 -240 {lab=PD}
C {lab_pin.sym} -700 -240 0 0 {name=l5 sig_type=std_logic lab=PD}
N -650 -220 -700 -220 {lab=VSS}
C {lab_pin.sym} -700 -220 0 0 {name=l6 sig_type=std_logic lab=VSS}
N -350 -260 -300 -260 {lab=VLOG}
C {lab_pin.sym} -300 -260 0 1 {name=l7 sig_type=std_logic lab=VLOG}
N -350 -240 -300 -240 {lab=VDD}
C {lab_pin.sym} -300 -240 0 1 {name=l8 sig_type=std_logic lab=VDD}
C {sf_buf.sym} 250 -250 0 0 {name=x2}
N 100 -280 50 -280 {lab=VDD}
C {lab_pin.sym} 50 -280 0 0 {name=l9 sig_type=std_logic lab=VDD}
N 100 -260 50 -260 {lab=VLOG}
C {lab_pin.sym} 50 -260 0 0 {name=l10 sig_type=std_logic lab=VLOG}
N 100 -240 50 -240 {lab=IB_SF}
C {lab_pin.sym} 50 -240 0 0 {name=l11 sig_type=std_logic lab=IB_SF}
N 100 -220 50 -220 {lab=VSS}
C {lab_pin.sym} 50 -220 0 0 {name=l12 sig_type=std_logic lab=VSS}
N 400 -250 450 -250 {lab=VSF}
C {lab_pin.sym} 450 -250 0 1 {name=l13 sig_type=std_logic lab=VSF}
C {diffamp.sym} 1000 -250 0 0 {name=x4}
N 850 -290 800 -290 {lab=VDD}
C {lab_pin.sym} 800 -290 0 0 {name=l14 sig_type=std_logic lab=VDD}
N 850 -270 800 -270 {lab=VSF}
C {lab_pin.sym} 800 -270 0 0 {name=l15 sig_type=std_logic lab=VSF}
N 850 -250 800 -250 {lab=VDB}
C {lab_pin.sym} 800 -250 0 0 {name=l16 sig_type=std_logic lab=VDB}
N 850 -230 800 -230 {lab=RST}
C {lab_pin.sym} 800 -230 0 0 {name=l17 sig_type=std_logic lab=RST}
N 850 -210 800 -210 {lab=VSS}
C {lab_pin.sym} 800 -210 0 0 {name=l18 sig_type=std_logic lab=VSS}
N 1150 -250 1200 -250 {lab=VDIFF}
C {lab_pin.sym} 1200 -250 0 1 {name=l19 sig_type=std_logic lab=VDIFF}
C {cmp_onoff.sym} 1750 -250 0 0 {name=x5}
N 1600 -290 1550 -290 {lab=VDD}
C {lab_pin.sym} 1550 -290 0 0 {name=l20 sig_type=std_logic lab=VDD}
N 1600 -270 1550 -270 {lab=VDIFF}
C {lab_pin.sym} 1550 -270 0 0 {name=l21 sig_type=std_logic lab=VDIFF}
N 1600 -250 1550 -250 {lab=VON}
C {lab_pin.sym} 1550 -250 0 0 {name=l22 sig_type=std_logic lab=VON}
N 1600 -230 1550 -230 {lab=VOFF}
C {lab_pin.sym} 1550 -230 0 0 {name=l23 sig_type=std_logic lab=VOFF}
N 1600 -210 1550 -210 {lab=VSS}
C {lab_pin.sym} 1550 -210 0 0 {name=l24 sig_type=std_logic lab=VSS}
N 1900 -260 1950 -260 {lab=on_a}
C {lab_pin.sym} 1950 -260 0 1 {name=l25 sig_type=std_logic lab=on_a}
N 1900 -240 1950 -240 {lab=off_a}
C {lab_pin.sym} 1950 -240 0 1 {name=l26 sig_type=std_logic lab=off_a}
C {inv.sym} 2500 -350 0 0 {name=xi1}
N 2350 -370 2300 -370 {lab=VDD}
C {lab_pin.sym} 2300 -370 0 0 {name=l27 sig_type=std_logic lab=VDD}
N 2350 -350 2300 -350 {lab=on_a}
C {lab_pin.sym} 2300 -350 0 0 {name=l28 sig_type=std_logic lab=on_a}
N 2350 -330 2300 -330 {lab=VSS}
C {lab_pin.sym} 2300 -330 0 0 {name=l29 sig_type=std_logic lab=VSS}
N 2650 -350 2700 -350 {lab=on_b}
C {lab_pin.sym} 2700 -350 0 1 {name=l30 sig_type=std_logic lab=on_b}
C {inv.sym} 3200 -350 0 0 {name=xi2}
N 3050 -370 3000 -370 {lab=VDD}
C {lab_pin.sym} 3000 -370 0 0 {name=l31 sig_type=std_logic lab=VDD}
N 3050 -350 3000 -350 {lab=on_b}
C {lab_pin.sym} 3000 -350 0 0 {name=l32 sig_type=std_logic lab=on_b}
N 3050 -330 3000 -330 {lab=VSS}
C {lab_pin.sym} 3000 -330 0 0 {name=l33 sig_type=std_logic lab=VSS}
N 3350 -350 3400 -350 {lab=ON}
C {lab_pin.sym} 3400 -350 0 1 {name=l34 sig_type=std_logic lab=ON}
C {inv.sym} 2500 -150 0 0 {name=xi3}
N 2350 -170 2300 -170 {lab=VDD}
C {lab_pin.sym} 2300 -170 0 0 {name=l35 sig_type=std_logic lab=VDD}
N 2350 -150 2300 -150 {lab=off_a}
C {lab_pin.sym} 2300 -150 0 0 {name=l36 sig_type=std_logic lab=off_a}
N 2350 -130 2300 -130 {lab=VSS}
C {lab_pin.sym} 2300 -130 0 0 {name=l37 sig_type=std_logic lab=VSS}
N 2650 -150 2700 -150 {lab=OFF}
C {lab_pin.sym} 2700 -150 0 1 {name=l38 sig_type=std_logic lab=OFF}
C {ipin.sym} -2000 -350 0 0 {name=p_VDD lab=VDD}
N -2000 -350 -1970 -350 {lab=VDD}
C {lab_pin.sym} -1970 -350 0 1 {name=l39 sig_type=std_logic lab=VDD}
C {iopin.sym} -2000 -310 0 0 {name=p_PD lab=PD}
N -2000 -310 -1970 -310 {lab=PD}
C {lab_pin.sym} -1970 -310 0 1 {name=l40 sig_type=std_logic lab=PD}
C {ipin.sym} -2000 -270 0 0 {name=p_VPR lab=VPR}
N -2000 -270 -1970 -270 {lab=VPR}
C {lab_pin.sym} -1970 -270 0 1 {name=l41 sig_type=std_logic lab=VPR}
C {ipin.sym} -2000 -230 0 0 {name=p_VDB lab=VDB}
N -2000 -230 -1970 -230 {lab=VDB}
C {lab_pin.sym} -1970 -230 0 1 {name=l42 sig_type=std_logic lab=VDB}
C {ipin.sym} -2000 -190 0 0 {name=p_VON lab=VON}
N -2000 -190 -1970 -190 {lab=VON}
C {lab_pin.sym} -1970 -190 0 1 {name=l43 sig_type=std_logic lab=VON}
C {ipin.sym} -2000 -150 0 0 {name=p_VOFF lab=VOFF}
N -2000 -150 -1970 -150 {lab=VOFF}
C {lab_pin.sym} -1970 -150 0 1 {name=l44 sig_type=std_logic lab=VOFF}
C {ipin.sym} -2000 -110 0 0 {name=p_IB_SF lab=IB_SF}
N -2000 -110 -1970 -110 {lab=IB_SF}
C {lab_pin.sym} -1970 -110 0 1 {name=l45 sig_type=std_logic lab=IB_SF}
C {ipin.sym} -2000 -70 0 0 {name=p_RST lab=RST}
N -2000 -70 -1970 -70 {lab=RST}
C {lab_pin.sym} -1970 -70 0 1 {name=l46 sig_type=std_logic lab=RST}
C {ipin.sym} -2000 -30 0 0 {name=p_VSS lab=VSS}
N -2000 -30 -1970 -30 {lab=VSS}
C {lab_pin.sym} -1970 -30 0 1 {name=l47 sig_type=std_logic lab=VSS}
C {opin.sym} 3700 -350 0 0 {name=p_ON lab=ON}
N 3670 -350 3700 -350 {lab=ON}
C {lab_pin.sym} 3670 -350 0 0 {name=l48 sig_type=std_logic lab=ON}
C {opin.sym} 3700 -310 0 0 {name=p_OFF lab=OFF}
N 3670 -310 3700 -310 {lab=OFF}
C {lab_pin.sym} 3670 -310 0 0 {name=l49 sig_type=std_logic lab=OFF}
C {opin.sym} 3700 -270 0 0 {name=p_VLOG lab=VLOG}
N 3670 -270 3700 -270 {lab=VLOG}
C {lab_pin.sym} 3670 -270 0 0 {name=l50 sig_type=std_logic lab=VLOG}
C {opin.sym} 3700 -230 0 0 {name=p_VSF lab=VSF}
N 3670 -230 3700 -230 {lab=VSF}
C {lab_pin.sym} 3670 -230 0 0 {name=l51 sig_type=std_logic lab=VSF}
C {opin.sym} 3700 -190 0 0 {name=p_VDIFF lab=VDIFF}
N 3670 -190 3700 -190 {lab=VDIFF}
C {lab_pin.sym} 3670 -190 0 0 {name=l52 sig_type=std_logic lab=VDIFF}
