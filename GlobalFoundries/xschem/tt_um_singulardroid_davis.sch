v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {tt_um_singulardroid_davis  -  Tiny Tapeout GF180 analog tile (1x2): 3 x 3x3 pixels (A rev 2, B, C) + emulator + bias + monitor + selector} -400 -700 0 0 0.6 0.6 {layer=4}
T {ua[0]         IPH              emulator reference current, 0.1-100 uA into the pin (IPH/500 per pixel, +50 % with STEP)} -400 -900 0 0 0.25 0.25 {}
T {ua[1]         AMON             buffered monitor output (amux32 -> obuf)} -400 -874 0 0 0.25 0.25 {}
T {ua[2]         IBIAS            master bias current, 1 uA into the pin} -400 -848 0 0 0.25 0.25 {}
T {ua[3]         VON              ON threshold: A/B ~2.43 V; C ~0.32 V (theta = 0.095 * VON)} -400 -822 0 0 0.25 0.25 {}
T {ua[4]         VOFF             OFF threshold: A/B ~2.25 V; C ~0.50 V} -400 -796 0 0 0.25 0.25 {}
T {ua[5]         VPR              photoreceptor bias voltage (~2.7 V)} -400 -770 0 0 0.25 0.25 {}
T {ui_in[0]      RST              diff-amp reset, all pixels (active high)} -400 -744 0 0 0.25 0.25 {}
T {ui_in[1]      RST_B            APS reset (active low; hold low = DVS only)} -400 -718 0 0 0.25 0.25 {}
T {ui_in[2]      TX_B             APS global shutter (active low)} -400 -692 0 0 0.25 0.25 {}
T {ui_in[3]      SEL              APS row select -> each pixel drives its own COL} -400 -666 0 0 0.25 0.25 {}
T {ui_in[4]      EMU_EN           emulator current on} -400 -640 0 0 0.25 0.25 {}
T {ui_in[5]      STEP             +50 % emulator step on all pixels} -400 -614 0 0 0.25 0.25 {}
T {ui_in[6]      S0               monitor node select bit 0 (S1 S0: VLOG VSF VDIFF COL)} -400 -588 0 0 0.25 0.25 {}
T {ui_in[7]      S1               monitor node select bit 1} -400 -562 0 0 0.25 0.25 {}
T {uio_in[0]     S2               monitor pixel select (pixel 0 / 1 of the array)} -400 -536 0 0 0.25 0.25 {}
T {uio_in[1]     S3               monitor array select bit 0 (S4 S3: A B C)} -400 -510 0 0 0.25 0.25 {}
T {uio_in[2]     S4               monitor array select bit 1} -400 -484 0 0 0.25 0.25 {}
T {uio_in[3]     G0               output group select bit 0 (G2 G1 G0 = 0..6)} -400 -458 0 0 0.25 0.25 {}
T {uio_in[4]     G1               output group select bit 1} -400 -432 0 0 0.25 0.25 {}
T {uio_in[5]     G2               output group select bit 2} -400 -406 0 0 0.25 0.25 {}
T {uio_in[6]     AZ               pixel C auto-zero (high with RST, release ~2 us after RST)} -400 -380 0 0 0.25 0.25 {}
T {uio_in[7]     EVEN             pixel C event enable (low during RST/AZ and ~1 us after)} -400 -354 0 0 0.25 0.25 {}
T {uo_out[7:0]   ON OFF x 4       group g: pixels 4g..4g+3 of A0-8 B0-8 C0-8 (27 pixels = groups 0..6, last slot empty)} -400 -328 0 0 0.25 0.25 {}
T {Unused: ena, clk, rst_n (no connect); uio_out / uio_oe tied low (tielo); ua[7:6] not usable on TT.} -400 -292 0 0 0.25 0.25 {}
C {biasgen.sym} -2600 250 0 0 {name=xbias}
N -2750 230 -2800 230 {lab=VDPWR}
C {lab_pin.sym} -2800 230 0 0 {name=l1 sig_type=std_logic lab=VDPWR}
N -2750 250 -2800 250 {lab=ua[2]}
C {lab_pin.sym} -2800 250 0 0 {name=l2 sig_type=std_logic lab=ua[2]}
N -2750 270 -2800 270 {lab=VGND}
C {lab_pin.sym} -2800 270 0 0 {name=l3 sig_type=std_logic lab=VGND}
N -2450 230 -2400 230 {lab=VDB}
C {lab_pin.sym} -2400 230 0 1 {name=l4 sig_type=std_logic lab=VDB}
N -2450 250 -2400 250 {lab=IB_SF}
C {lab_pin.sym} -2400 250 0 1 {name=l5 sig_type=std_logic lab=IB_SF}
N -2450 270 -2400 270 {lab=IB_BUF}
C {lab_pin.sym} -2400 270 0 1 {name=l6 sig_type=std_logic lab=IB_BUF}
C {emu_mirror.sym} -2600 650 0 0 {name=xemu}
N -2750 630 -2800 630 {lab=VDPWR}
C {lab_pin.sym} -2800 630 0 0 {name=l7 sig_type=std_logic lab=VDPWR}
N -2750 650 -2800 650 {lab=ua[0]}
C {lab_pin.sym} -2800 650 0 0 {name=l8 sig_type=std_logic lab=ua[0]}
N -2750 670 -2800 670 {lab=VGND}
C {lab_pin.sym} -2800 670 0 0 {name=l9 sig_type=std_logic lab=VGND}
N -2450 650 -2400 650 {lab=emu_src}
C {lab_pin.sym} -2400 650 0 1 {name=l10 sig_type=std_logic lab=emu_src}
C {davis_pixel_v2.sym} -1600 200 0 0 {name=xa0}
N -1750 90 -1800 90 {lab=VDPWR}
C {lab_pin.sym} -1800 90 0 0 {name=l11 sig_type=std_logic lab=VDPWR}
N -1750 110 -1800 110 {lab=pd_a0}
C {lab_pin.sym} -1800 110 0 0 {name=l12 sig_type=std_logic lab=pd_a0}
N -1750 130 -1800 130 {lab=ua[5]}
C {lab_pin.sym} -1800 130 0 0 {name=l13 sig_type=std_logic lab=ua[5]}
N -1750 150 -1800 150 {lab=VDB}
C {lab_pin.sym} -1800 150 0 0 {name=l14 sig_type=std_logic lab=VDB}
N -1750 170 -1800 170 {lab=ua[3]}
C {lab_pin.sym} -1800 170 0 0 {name=l15 sig_type=std_logic lab=ua[3]}
N -1750 190 -1800 190 {lab=ua[4]}
C {lab_pin.sym} -1800 190 0 0 {name=l16 sig_type=std_logic lab=ua[4]}
N -1750 210 -1800 210 {lab=IB_SF}
C {lab_pin.sym} -1800 210 0 0 {name=l17 sig_type=std_logic lab=IB_SF}
N -1750 230 -1800 230 {lab=ui_in[0]}
C {lab_pin.sym} -1800 230 0 0 {name=l18 sig_type=std_logic lab=ui_in[0]}
N -1750 250 -1800 250 {lab=ui_in[1]}
C {lab_pin.sym} -1800 250 0 0 {name=l19 sig_type=std_logic lab=ui_in[1]}
N -1750 270 -1800 270 {lab=ui_in[2]}
C {lab_pin.sym} -1800 270 0 0 {name=l20 sig_type=std_logic lab=ui_in[2]}
N -1750 290 -1800 290 {lab=ui_in[3]}
C {lab_pin.sym} -1800 290 0 0 {name=l21 sig_type=std_logic lab=ui_in[3]}
N -1750 310 -1800 310 {lab=VGND}
C {lab_pin.sym} -1800 310 0 0 {name=l22 sig_type=std_logic lab=VGND}
N -1450 150 -1400 150 {lab=on_a0}
C {lab_pin.sym} -1400 150 0 1 {name=l23 sig_type=std_logic lab=on_a0}
N -1450 170 -1400 170 {lab=off_a0}
C {lab_pin.sym} -1400 170 0 1 {name=l24 sig_type=std_logic lab=off_a0}
N -1450 190 -1400 190 {lab=vlog_a0}
C {lab_pin.sym} -1400 190 0 1 {name=l25 sig_type=std_logic lab=vlog_a0}
N -1450 210 -1400 210 {lab=vsf_a0}
C {lab_pin.sym} -1400 210 0 1 {name=l26 sig_type=std_logic lab=vsf_a0}
N -1450 230 -1400 230 {lab=vdiff_a0}
C {lab_pin.sym} -1400 230 0 1 {name=l27 sig_type=std_logic lab=vdiff_a0}
N -1450 250 -1400 250 {lab=col_a0}
C {lab_pin.sym} -1400 250 0 1 {name=l28 sig_type=std_logic lab=col_a0}
C {emu_sink.sym} -1150 200 0 0 {name=xea0}
N -1300 160 -1350 160 {lab=pd_a0}
C {lab_pin.sym} -1350 160 0 0 {name=l29 sig_type=std_logic lab=pd_a0}
N -1300 180 -1350 180 {lab=emu_src}
C {lab_pin.sym} -1350 180 0 0 {name=l30 sig_type=std_logic lab=emu_src}
N -1300 200 -1350 200 {lab=ui_in[4]}
C {lab_pin.sym} -1350 200 0 0 {name=l31 sig_type=std_logic lab=ui_in[4]}
N -1300 220 -1350 220 {lab=ui_in[5]}
C {lab_pin.sym} -1350 220 0 0 {name=l32 sig_type=std_logic lab=ui_in[5]}
N -1300 240 -1350 240 {lab=VGND}
C {lab_pin.sym} -1350 240 0 0 {name=l33 sig_type=std_logic lab=VGND}
C {davis_pixel_v2.sym} -700 200 0 0 {name=xa1}
N -850 90 -900 90 {lab=VDPWR}
C {lab_pin.sym} -900 90 0 0 {name=l34 sig_type=std_logic lab=VDPWR}
N -850 110 -900 110 {lab=pd_a1}
C {lab_pin.sym} -900 110 0 0 {name=l35 sig_type=std_logic lab=pd_a1}
N -850 130 -900 130 {lab=ua[5]}
C {lab_pin.sym} -900 130 0 0 {name=l36 sig_type=std_logic lab=ua[5]}
N -850 150 -900 150 {lab=VDB}
C {lab_pin.sym} -900 150 0 0 {name=l37 sig_type=std_logic lab=VDB}
N -850 170 -900 170 {lab=ua[3]}
C {lab_pin.sym} -900 170 0 0 {name=l38 sig_type=std_logic lab=ua[3]}
N -850 190 -900 190 {lab=ua[4]}
C {lab_pin.sym} -900 190 0 0 {name=l39 sig_type=std_logic lab=ua[4]}
N -850 210 -900 210 {lab=IB_SF}
C {lab_pin.sym} -900 210 0 0 {name=l40 sig_type=std_logic lab=IB_SF}
N -850 230 -900 230 {lab=ui_in[0]}
C {lab_pin.sym} -900 230 0 0 {name=l41 sig_type=std_logic lab=ui_in[0]}
N -850 250 -900 250 {lab=ui_in[1]}
C {lab_pin.sym} -900 250 0 0 {name=l42 sig_type=std_logic lab=ui_in[1]}
N -850 270 -900 270 {lab=ui_in[2]}
C {lab_pin.sym} -900 270 0 0 {name=l43 sig_type=std_logic lab=ui_in[2]}
N -850 290 -900 290 {lab=ui_in[3]}
C {lab_pin.sym} -900 290 0 0 {name=l44 sig_type=std_logic lab=ui_in[3]}
N -850 310 -900 310 {lab=VGND}
C {lab_pin.sym} -900 310 0 0 {name=l45 sig_type=std_logic lab=VGND}
N -550 150 -500 150 {lab=on_a1}
C {lab_pin.sym} -500 150 0 1 {name=l46 sig_type=std_logic lab=on_a1}
N -550 170 -500 170 {lab=off_a1}
C {lab_pin.sym} -500 170 0 1 {name=l47 sig_type=std_logic lab=off_a1}
N -550 190 -500 190 {lab=vlog_a1}
C {lab_pin.sym} -500 190 0 1 {name=l48 sig_type=std_logic lab=vlog_a1}
N -550 210 -500 210 {lab=vsf_a1}
C {lab_pin.sym} -500 210 0 1 {name=l49 sig_type=std_logic lab=vsf_a1}
N -550 230 -500 230 {lab=vdiff_a1}
C {lab_pin.sym} -500 230 0 1 {name=l50 sig_type=std_logic lab=vdiff_a1}
N -550 250 -500 250 {lab=col_a1}
C {lab_pin.sym} -500 250 0 1 {name=l51 sig_type=std_logic lab=col_a1}
C {emu_sink.sym} -250 200 0 0 {name=xea1}
N -400 160 -450 160 {lab=pd_a1}
C {lab_pin.sym} -450 160 0 0 {name=l52 sig_type=std_logic lab=pd_a1}
N -400 180 -450 180 {lab=emu_src}
C {lab_pin.sym} -450 180 0 0 {name=l53 sig_type=std_logic lab=emu_src}
N -400 200 -450 200 {lab=ui_in[4]}
C {lab_pin.sym} -450 200 0 0 {name=l54 sig_type=std_logic lab=ui_in[4]}
N -400 220 -450 220 {lab=ui_in[5]}
C {lab_pin.sym} -450 220 0 0 {name=l55 sig_type=std_logic lab=ui_in[5]}
N -400 240 -450 240 {lab=VGND}
C {lab_pin.sym} -450 240 0 0 {name=l56 sig_type=std_logic lab=VGND}
C {davis_pixel_v2.sym} 200 200 0 0 {name=xa2}
N 50 90 0 90 {lab=VDPWR}
C {lab_pin.sym} 0 90 0 0 {name=l57 sig_type=std_logic lab=VDPWR}
N 50 110 0 110 {lab=pd_a2}
C {lab_pin.sym} 0 110 0 0 {name=l58 sig_type=std_logic lab=pd_a2}
N 50 130 0 130 {lab=ua[5]}
C {lab_pin.sym} 0 130 0 0 {name=l59 sig_type=std_logic lab=ua[5]}
N 50 150 0 150 {lab=VDB}
C {lab_pin.sym} 0 150 0 0 {name=l60 sig_type=std_logic lab=VDB}
N 50 170 0 170 {lab=ua[3]}
C {lab_pin.sym} 0 170 0 0 {name=l61 sig_type=std_logic lab=ua[3]}
N 50 190 0 190 {lab=ua[4]}
C {lab_pin.sym} 0 190 0 0 {name=l62 sig_type=std_logic lab=ua[4]}
N 50 210 0 210 {lab=IB_SF}
C {lab_pin.sym} 0 210 0 0 {name=l63 sig_type=std_logic lab=IB_SF}
N 50 230 0 230 {lab=ui_in[0]}
C {lab_pin.sym} 0 230 0 0 {name=l64 sig_type=std_logic lab=ui_in[0]}
N 50 250 0 250 {lab=ui_in[1]}
C {lab_pin.sym} 0 250 0 0 {name=l65 sig_type=std_logic lab=ui_in[1]}
N 50 270 0 270 {lab=ui_in[2]}
C {lab_pin.sym} 0 270 0 0 {name=l66 sig_type=std_logic lab=ui_in[2]}
N 50 290 0 290 {lab=ui_in[3]}
C {lab_pin.sym} 0 290 0 0 {name=l67 sig_type=std_logic lab=ui_in[3]}
N 50 310 0 310 {lab=VGND}
C {lab_pin.sym} 0 310 0 0 {name=l68 sig_type=std_logic lab=VGND}
N 350 150 400 150 {lab=on_a2}
C {lab_pin.sym} 400 150 0 1 {name=l69 sig_type=std_logic lab=on_a2}
N 350 170 400 170 {lab=off_a2}
C {lab_pin.sym} 400 170 0 1 {name=l70 sig_type=std_logic lab=off_a2}
N 350 190 400 190 {lab=vlog_a2}
C {lab_pin.sym} 400 190 0 1 {name=l71 sig_type=std_logic lab=vlog_a2}
N 350 210 400 210 {lab=vsf_a2}
C {lab_pin.sym} 400 210 0 1 {name=l72 sig_type=std_logic lab=vsf_a2}
N 350 230 400 230 {lab=vdiff_a2}
C {lab_pin.sym} 400 230 0 1 {name=l73 sig_type=std_logic lab=vdiff_a2}
N 350 250 400 250 {lab=col_a2}
C {lab_pin.sym} 400 250 0 1 {name=l74 sig_type=std_logic lab=col_a2}
C {emu_sink.sym} 650 200 0 0 {name=xea2}
N 500 160 450 160 {lab=pd_a2}
C {lab_pin.sym} 450 160 0 0 {name=l75 sig_type=std_logic lab=pd_a2}
N 500 180 450 180 {lab=emu_src}
C {lab_pin.sym} 450 180 0 0 {name=l76 sig_type=std_logic lab=emu_src}
N 500 200 450 200 {lab=ui_in[4]}
C {lab_pin.sym} 450 200 0 0 {name=l77 sig_type=std_logic lab=ui_in[4]}
N 500 220 450 220 {lab=ui_in[5]}
C {lab_pin.sym} 450 220 0 0 {name=l78 sig_type=std_logic lab=ui_in[5]}
N 500 240 450 240 {lab=VGND}
C {lab_pin.sym} 450 240 0 0 {name=l79 sig_type=std_logic lab=VGND}
C {davis_pixel_v2.sym} -1600 450 0 0 {name=xa3}
N -1750 340 -1800 340 {lab=VDPWR}
C {lab_pin.sym} -1800 340 0 0 {name=l80 sig_type=std_logic lab=VDPWR}
N -1750 360 -1800 360 {lab=pd_a3}
C {lab_pin.sym} -1800 360 0 0 {name=l81 sig_type=std_logic lab=pd_a3}
N -1750 380 -1800 380 {lab=ua[5]}
C {lab_pin.sym} -1800 380 0 0 {name=l82 sig_type=std_logic lab=ua[5]}
N -1750 400 -1800 400 {lab=VDB}
C {lab_pin.sym} -1800 400 0 0 {name=l83 sig_type=std_logic lab=VDB}
N -1750 420 -1800 420 {lab=ua[3]}
C {lab_pin.sym} -1800 420 0 0 {name=l84 sig_type=std_logic lab=ua[3]}
N -1750 440 -1800 440 {lab=ua[4]}
C {lab_pin.sym} -1800 440 0 0 {name=l85 sig_type=std_logic lab=ua[4]}
N -1750 460 -1800 460 {lab=IB_SF}
C {lab_pin.sym} -1800 460 0 0 {name=l86 sig_type=std_logic lab=IB_SF}
N -1750 480 -1800 480 {lab=ui_in[0]}
C {lab_pin.sym} -1800 480 0 0 {name=l87 sig_type=std_logic lab=ui_in[0]}
N -1750 500 -1800 500 {lab=ui_in[1]}
C {lab_pin.sym} -1800 500 0 0 {name=l88 sig_type=std_logic lab=ui_in[1]}
N -1750 520 -1800 520 {lab=ui_in[2]}
C {lab_pin.sym} -1800 520 0 0 {name=l89 sig_type=std_logic lab=ui_in[2]}
N -1750 540 -1800 540 {lab=ui_in[3]}
C {lab_pin.sym} -1800 540 0 0 {name=l90 sig_type=std_logic lab=ui_in[3]}
N -1750 560 -1800 560 {lab=VGND}
C {lab_pin.sym} -1800 560 0 0 {name=l91 sig_type=std_logic lab=VGND}
N -1450 400 -1400 400 {lab=on_a3}
C {lab_pin.sym} -1400 400 0 1 {name=l92 sig_type=std_logic lab=on_a3}
N -1450 420 -1400 420 {lab=off_a3}
C {lab_pin.sym} -1400 420 0 1 {name=l93 sig_type=std_logic lab=off_a3}
N -1450 440 -1400 440 {lab=vlog_a3}
C {lab_pin.sym} -1400 440 0 1 {name=l94 sig_type=std_logic lab=vlog_a3}
N -1450 460 -1400 460 {lab=vsf_a3}
C {lab_pin.sym} -1400 460 0 1 {name=l95 sig_type=std_logic lab=vsf_a3}
N -1450 480 -1400 480 {lab=vdiff_a3}
C {lab_pin.sym} -1400 480 0 1 {name=l96 sig_type=std_logic lab=vdiff_a3}
N -1450 500 -1400 500 {lab=col_a3}
C {lab_pin.sym} -1400 500 0 1 {name=l97 sig_type=std_logic lab=col_a3}
C {emu_sink.sym} -1150 450 0 0 {name=xea3}
N -1300 410 -1350 410 {lab=pd_a3}
C {lab_pin.sym} -1350 410 0 0 {name=l98 sig_type=std_logic lab=pd_a3}
N -1300 430 -1350 430 {lab=emu_src}
C {lab_pin.sym} -1350 430 0 0 {name=l99 sig_type=std_logic lab=emu_src}
N -1300 450 -1350 450 {lab=ui_in[4]}
C {lab_pin.sym} -1350 450 0 0 {name=l100 sig_type=std_logic lab=ui_in[4]}
N -1300 470 -1350 470 {lab=ui_in[5]}
C {lab_pin.sym} -1350 470 0 0 {name=l101 sig_type=std_logic lab=ui_in[5]}
N -1300 490 -1350 490 {lab=VGND}
C {lab_pin.sym} -1350 490 0 0 {name=l102 sig_type=std_logic lab=VGND}
C {davis_pixel_v2.sym} -700 450 0 0 {name=xa4}
N -850 340 -900 340 {lab=VDPWR}
C {lab_pin.sym} -900 340 0 0 {name=l103 sig_type=std_logic lab=VDPWR}
N -850 360 -900 360 {lab=pd_a4}
C {lab_pin.sym} -900 360 0 0 {name=l104 sig_type=std_logic lab=pd_a4}
N -850 380 -900 380 {lab=ua[5]}
C {lab_pin.sym} -900 380 0 0 {name=l105 sig_type=std_logic lab=ua[5]}
N -850 400 -900 400 {lab=VDB}
C {lab_pin.sym} -900 400 0 0 {name=l106 sig_type=std_logic lab=VDB}
N -850 420 -900 420 {lab=ua[3]}
C {lab_pin.sym} -900 420 0 0 {name=l107 sig_type=std_logic lab=ua[3]}
N -850 440 -900 440 {lab=ua[4]}
C {lab_pin.sym} -900 440 0 0 {name=l108 sig_type=std_logic lab=ua[4]}
N -850 460 -900 460 {lab=IB_SF}
C {lab_pin.sym} -900 460 0 0 {name=l109 sig_type=std_logic lab=IB_SF}
N -850 480 -900 480 {lab=ui_in[0]}
C {lab_pin.sym} -900 480 0 0 {name=l110 sig_type=std_logic lab=ui_in[0]}
N -850 500 -900 500 {lab=ui_in[1]}
C {lab_pin.sym} -900 500 0 0 {name=l111 sig_type=std_logic lab=ui_in[1]}
N -850 520 -900 520 {lab=ui_in[2]}
C {lab_pin.sym} -900 520 0 0 {name=l112 sig_type=std_logic lab=ui_in[2]}
N -850 540 -900 540 {lab=ui_in[3]}
C {lab_pin.sym} -900 540 0 0 {name=l113 sig_type=std_logic lab=ui_in[3]}
N -850 560 -900 560 {lab=VGND}
C {lab_pin.sym} -900 560 0 0 {name=l114 sig_type=std_logic lab=VGND}
N -550 400 -500 400 {lab=on_a4}
C {lab_pin.sym} -500 400 0 1 {name=l115 sig_type=std_logic lab=on_a4}
N -550 420 -500 420 {lab=off_a4}
C {lab_pin.sym} -500 420 0 1 {name=l116 sig_type=std_logic lab=off_a4}
N -550 440 -500 440 {lab=vlog_a4}
C {lab_pin.sym} -500 440 0 1 {name=l117 sig_type=std_logic lab=vlog_a4}
N -550 460 -500 460 {lab=vsf_a4}
C {lab_pin.sym} -500 460 0 1 {name=l118 sig_type=std_logic lab=vsf_a4}
N -550 480 -500 480 {lab=vdiff_a4}
C {lab_pin.sym} -500 480 0 1 {name=l119 sig_type=std_logic lab=vdiff_a4}
N -550 500 -500 500 {lab=col_a4}
C {lab_pin.sym} -500 500 0 1 {name=l120 sig_type=std_logic lab=col_a4}
C {emu_sink.sym} -250 450 0 0 {name=xea4}
N -400 410 -450 410 {lab=pd_a4}
C {lab_pin.sym} -450 410 0 0 {name=l121 sig_type=std_logic lab=pd_a4}
N -400 430 -450 430 {lab=emu_src}
C {lab_pin.sym} -450 430 0 0 {name=l122 sig_type=std_logic lab=emu_src}
N -400 450 -450 450 {lab=ui_in[4]}
C {lab_pin.sym} -450 450 0 0 {name=l123 sig_type=std_logic lab=ui_in[4]}
N -400 470 -450 470 {lab=ui_in[5]}
C {lab_pin.sym} -450 470 0 0 {name=l124 sig_type=std_logic lab=ui_in[5]}
N -400 490 -450 490 {lab=VGND}
C {lab_pin.sym} -450 490 0 0 {name=l125 sig_type=std_logic lab=VGND}
C {davis_pixel_v2.sym} 200 450 0 0 {name=xa5}
N 50 340 0 340 {lab=VDPWR}
C {lab_pin.sym} 0 340 0 0 {name=l126 sig_type=std_logic lab=VDPWR}
N 50 360 0 360 {lab=pd_a5}
C {lab_pin.sym} 0 360 0 0 {name=l127 sig_type=std_logic lab=pd_a5}
N 50 380 0 380 {lab=ua[5]}
C {lab_pin.sym} 0 380 0 0 {name=l128 sig_type=std_logic lab=ua[5]}
N 50 400 0 400 {lab=VDB}
C {lab_pin.sym} 0 400 0 0 {name=l129 sig_type=std_logic lab=VDB}
N 50 420 0 420 {lab=ua[3]}
C {lab_pin.sym} 0 420 0 0 {name=l130 sig_type=std_logic lab=ua[3]}
N 50 440 0 440 {lab=ua[4]}
C {lab_pin.sym} 0 440 0 0 {name=l131 sig_type=std_logic lab=ua[4]}
N 50 460 0 460 {lab=IB_SF}
C {lab_pin.sym} 0 460 0 0 {name=l132 sig_type=std_logic lab=IB_SF}
N 50 480 0 480 {lab=ui_in[0]}
C {lab_pin.sym} 0 480 0 0 {name=l133 sig_type=std_logic lab=ui_in[0]}
N 50 500 0 500 {lab=ui_in[1]}
C {lab_pin.sym} 0 500 0 0 {name=l134 sig_type=std_logic lab=ui_in[1]}
N 50 520 0 520 {lab=ui_in[2]}
C {lab_pin.sym} 0 520 0 0 {name=l135 sig_type=std_logic lab=ui_in[2]}
N 50 540 0 540 {lab=ui_in[3]}
C {lab_pin.sym} 0 540 0 0 {name=l136 sig_type=std_logic lab=ui_in[3]}
N 50 560 0 560 {lab=VGND}
C {lab_pin.sym} 0 560 0 0 {name=l137 sig_type=std_logic lab=VGND}
N 350 400 400 400 {lab=on_a5}
C {lab_pin.sym} 400 400 0 1 {name=l138 sig_type=std_logic lab=on_a5}
N 350 420 400 420 {lab=off_a5}
C {lab_pin.sym} 400 420 0 1 {name=l139 sig_type=std_logic lab=off_a5}
N 350 440 400 440 {lab=vlog_a5}
C {lab_pin.sym} 400 440 0 1 {name=l140 sig_type=std_logic lab=vlog_a5}
N 350 460 400 460 {lab=vsf_a5}
C {lab_pin.sym} 400 460 0 1 {name=l141 sig_type=std_logic lab=vsf_a5}
N 350 480 400 480 {lab=vdiff_a5}
C {lab_pin.sym} 400 480 0 1 {name=l142 sig_type=std_logic lab=vdiff_a5}
N 350 500 400 500 {lab=col_a5}
C {lab_pin.sym} 400 500 0 1 {name=l143 sig_type=std_logic lab=col_a5}
C {emu_sink.sym} 650 450 0 0 {name=xea5}
N 500 410 450 410 {lab=pd_a5}
C {lab_pin.sym} 450 410 0 0 {name=l144 sig_type=std_logic lab=pd_a5}
N 500 430 450 430 {lab=emu_src}
C {lab_pin.sym} 450 430 0 0 {name=l145 sig_type=std_logic lab=emu_src}
N 500 450 450 450 {lab=ui_in[4]}
C {lab_pin.sym} 450 450 0 0 {name=l146 sig_type=std_logic lab=ui_in[4]}
N 500 470 450 470 {lab=ui_in[5]}
C {lab_pin.sym} 450 470 0 0 {name=l147 sig_type=std_logic lab=ui_in[5]}
N 500 490 450 490 {lab=VGND}
C {lab_pin.sym} 450 490 0 0 {name=l148 sig_type=std_logic lab=VGND}
C {davis_pixel_v2.sym} -1600 700 0 0 {name=xa6}
N -1750 590 -1800 590 {lab=VDPWR}
C {lab_pin.sym} -1800 590 0 0 {name=l149 sig_type=std_logic lab=VDPWR}
N -1750 610 -1800 610 {lab=pd_a6}
C {lab_pin.sym} -1800 610 0 0 {name=l150 sig_type=std_logic lab=pd_a6}
N -1750 630 -1800 630 {lab=ua[5]}
C {lab_pin.sym} -1800 630 0 0 {name=l151 sig_type=std_logic lab=ua[5]}
N -1750 650 -1800 650 {lab=VDB}
C {lab_pin.sym} -1800 650 0 0 {name=l152 sig_type=std_logic lab=VDB}
N -1750 670 -1800 670 {lab=ua[3]}
C {lab_pin.sym} -1800 670 0 0 {name=l153 sig_type=std_logic lab=ua[3]}
N -1750 690 -1800 690 {lab=ua[4]}
C {lab_pin.sym} -1800 690 0 0 {name=l154 sig_type=std_logic lab=ua[4]}
N -1750 710 -1800 710 {lab=IB_SF}
C {lab_pin.sym} -1800 710 0 0 {name=l155 sig_type=std_logic lab=IB_SF}
N -1750 730 -1800 730 {lab=ui_in[0]}
C {lab_pin.sym} -1800 730 0 0 {name=l156 sig_type=std_logic lab=ui_in[0]}
N -1750 750 -1800 750 {lab=ui_in[1]}
C {lab_pin.sym} -1800 750 0 0 {name=l157 sig_type=std_logic lab=ui_in[1]}
N -1750 770 -1800 770 {lab=ui_in[2]}
C {lab_pin.sym} -1800 770 0 0 {name=l158 sig_type=std_logic lab=ui_in[2]}
N -1750 790 -1800 790 {lab=ui_in[3]}
C {lab_pin.sym} -1800 790 0 0 {name=l159 sig_type=std_logic lab=ui_in[3]}
N -1750 810 -1800 810 {lab=VGND}
C {lab_pin.sym} -1800 810 0 0 {name=l160 sig_type=std_logic lab=VGND}
N -1450 650 -1400 650 {lab=on_a6}
C {lab_pin.sym} -1400 650 0 1 {name=l161 sig_type=std_logic lab=on_a6}
N -1450 670 -1400 670 {lab=off_a6}
C {lab_pin.sym} -1400 670 0 1 {name=l162 sig_type=std_logic lab=off_a6}
N -1450 690 -1400 690 {lab=vlog_a6}
C {lab_pin.sym} -1400 690 0 1 {name=l163 sig_type=std_logic lab=vlog_a6}
N -1450 710 -1400 710 {lab=vsf_a6}
C {lab_pin.sym} -1400 710 0 1 {name=l164 sig_type=std_logic lab=vsf_a6}
N -1450 730 -1400 730 {lab=vdiff_a6}
C {lab_pin.sym} -1400 730 0 1 {name=l165 sig_type=std_logic lab=vdiff_a6}
N -1450 750 -1400 750 {lab=col_a6}
C {lab_pin.sym} -1400 750 0 1 {name=l166 sig_type=std_logic lab=col_a6}
C {emu_sink.sym} -1150 700 0 0 {name=xea6}
N -1300 660 -1350 660 {lab=pd_a6}
C {lab_pin.sym} -1350 660 0 0 {name=l167 sig_type=std_logic lab=pd_a6}
N -1300 680 -1350 680 {lab=emu_src}
C {lab_pin.sym} -1350 680 0 0 {name=l168 sig_type=std_logic lab=emu_src}
N -1300 700 -1350 700 {lab=ui_in[4]}
C {lab_pin.sym} -1350 700 0 0 {name=l169 sig_type=std_logic lab=ui_in[4]}
N -1300 720 -1350 720 {lab=ui_in[5]}
C {lab_pin.sym} -1350 720 0 0 {name=l170 sig_type=std_logic lab=ui_in[5]}
N -1300 740 -1350 740 {lab=VGND}
C {lab_pin.sym} -1350 740 0 0 {name=l171 sig_type=std_logic lab=VGND}
C {davis_pixel_v2.sym} -700 700 0 0 {name=xa7}
N -850 590 -900 590 {lab=VDPWR}
C {lab_pin.sym} -900 590 0 0 {name=l172 sig_type=std_logic lab=VDPWR}
N -850 610 -900 610 {lab=pd_a7}
C {lab_pin.sym} -900 610 0 0 {name=l173 sig_type=std_logic lab=pd_a7}
N -850 630 -900 630 {lab=ua[5]}
C {lab_pin.sym} -900 630 0 0 {name=l174 sig_type=std_logic lab=ua[5]}
N -850 650 -900 650 {lab=VDB}
C {lab_pin.sym} -900 650 0 0 {name=l175 sig_type=std_logic lab=VDB}
N -850 670 -900 670 {lab=ua[3]}
C {lab_pin.sym} -900 670 0 0 {name=l176 sig_type=std_logic lab=ua[3]}
N -850 690 -900 690 {lab=ua[4]}
C {lab_pin.sym} -900 690 0 0 {name=l177 sig_type=std_logic lab=ua[4]}
N -850 710 -900 710 {lab=IB_SF}
C {lab_pin.sym} -900 710 0 0 {name=l178 sig_type=std_logic lab=IB_SF}
N -850 730 -900 730 {lab=ui_in[0]}
C {lab_pin.sym} -900 730 0 0 {name=l179 sig_type=std_logic lab=ui_in[0]}
N -850 750 -900 750 {lab=ui_in[1]}
C {lab_pin.sym} -900 750 0 0 {name=l180 sig_type=std_logic lab=ui_in[1]}
N -850 770 -900 770 {lab=ui_in[2]}
C {lab_pin.sym} -900 770 0 0 {name=l181 sig_type=std_logic lab=ui_in[2]}
N -850 790 -900 790 {lab=ui_in[3]}
C {lab_pin.sym} -900 790 0 0 {name=l182 sig_type=std_logic lab=ui_in[3]}
N -850 810 -900 810 {lab=VGND}
C {lab_pin.sym} -900 810 0 0 {name=l183 sig_type=std_logic lab=VGND}
N -550 650 -500 650 {lab=on_a7}
C {lab_pin.sym} -500 650 0 1 {name=l184 sig_type=std_logic lab=on_a7}
N -550 670 -500 670 {lab=off_a7}
C {lab_pin.sym} -500 670 0 1 {name=l185 sig_type=std_logic lab=off_a7}
N -550 690 -500 690 {lab=vlog_a7}
C {lab_pin.sym} -500 690 0 1 {name=l186 sig_type=std_logic lab=vlog_a7}
N -550 710 -500 710 {lab=vsf_a7}
C {lab_pin.sym} -500 710 0 1 {name=l187 sig_type=std_logic lab=vsf_a7}
N -550 730 -500 730 {lab=vdiff_a7}
C {lab_pin.sym} -500 730 0 1 {name=l188 sig_type=std_logic lab=vdiff_a7}
N -550 750 -500 750 {lab=col_a7}
C {lab_pin.sym} -500 750 0 1 {name=l189 sig_type=std_logic lab=col_a7}
C {emu_sink.sym} -250 700 0 0 {name=xea7}
N -400 660 -450 660 {lab=pd_a7}
C {lab_pin.sym} -450 660 0 0 {name=l190 sig_type=std_logic lab=pd_a7}
N -400 680 -450 680 {lab=emu_src}
C {lab_pin.sym} -450 680 0 0 {name=l191 sig_type=std_logic lab=emu_src}
N -400 700 -450 700 {lab=ui_in[4]}
C {lab_pin.sym} -450 700 0 0 {name=l192 sig_type=std_logic lab=ui_in[4]}
N -400 720 -450 720 {lab=ui_in[5]}
C {lab_pin.sym} -450 720 0 0 {name=l193 sig_type=std_logic lab=ui_in[5]}
N -400 740 -450 740 {lab=VGND}
C {lab_pin.sym} -450 740 0 0 {name=l194 sig_type=std_logic lab=VGND}
C {davis_pixel_v2.sym} 200 700 0 0 {name=xa8}
N 50 590 0 590 {lab=VDPWR}
C {lab_pin.sym} 0 590 0 0 {name=l195 sig_type=std_logic lab=VDPWR}
N 50 610 0 610 {lab=pd_a8}
C {lab_pin.sym} 0 610 0 0 {name=l196 sig_type=std_logic lab=pd_a8}
N 50 630 0 630 {lab=ua[5]}
C {lab_pin.sym} 0 630 0 0 {name=l197 sig_type=std_logic lab=ua[5]}
N 50 650 0 650 {lab=VDB}
C {lab_pin.sym} 0 650 0 0 {name=l198 sig_type=std_logic lab=VDB}
N 50 670 0 670 {lab=ua[3]}
C {lab_pin.sym} 0 670 0 0 {name=l199 sig_type=std_logic lab=ua[3]}
N 50 690 0 690 {lab=ua[4]}
C {lab_pin.sym} 0 690 0 0 {name=l200 sig_type=std_logic lab=ua[4]}
N 50 710 0 710 {lab=IB_SF}
C {lab_pin.sym} 0 710 0 0 {name=l201 sig_type=std_logic lab=IB_SF}
N 50 730 0 730 {lab=ui_in[0]}
C {lab_pin.sym} 0 730 0 0 {name=l202 sig_type=std_logic lab=ui_in[0]}
N 50 750 0 750 {lab=ui_in[1]}
C {lab_pin.sym} 0 750 0 0 {name=l203 sig_type=std_logic lab=ui_in[1]}
N 50 770 0 770 {lab=ui_in[2]}
C {lab_pin.sym} 0 770 0 0 {name=l204 sig_type=std_logic lab=ui_in[2]}
N 50 790 0 790 {lab=ui_in[3]}
C {lab_pin.sym} 0 790 0 0 {name=l205 sig_type=std_logic lab=ui_in[3]}
N 50 810 0 810 {lab=VGND}
C {lab_pin.sym} 0 810 0 0 {name=l206 sig_type=std_logic lab=VGND}
N 350 650 400 650 {lab=on_a8}
C {lab_pin.sym} 400 650 0 1 {name=l207 sig_type=std_logic lab=on_a8}
N 350 670 400 670 {lab=off_a8}
C {lab_pin.sym} 400 670 0 1 {name=l208 sig_type=std_logic lab=off_a8}
N 350 690 400 690 {lab=vlog_a8}
C {lab_pin.sym} 400 690 0 1 {name=l209 sig_type=std_logic lab=vlog_a8}
N 350 710 400 710 {lab=vsf_a8}
C {lab_pin.sym} 400 710 0 1 {name=l210 sig_type=std_logic lab=vsf_a8}
N 350 730 400 730 {lab=vdiff_a8}
C {lab_pin.sym} 400 730 0 1 {name=l211 sig_type=std_logic lab=vdiff_a8}
N 350 750 400 750 {lab=col_a8}
C {lab_pin.sym} 400 750 0 1 {name=l212 sig_type=std_logic lab=col_a8}
C {emu_sink.sym} 650 700 0 0 {name=xea8}
N 500 660 450 660 {lab=pd_a8}
C {lab_pin.sym} 450 660 0 0 {name=l213 sig_type=std_logic lab=pd_a8}
N 500 680 450 680 {lab=emu_src}
C {lab_pin.sym} 450 680 0 0 {name=l214 sig_type=std_logic lab=emu_src}
N 500 700 450 700 {lab=ui_in[4]}
C {lab_pin.sym} 450 700 0 0 {name=l215 sig_type=std_logic lab=ui_in[4]}
N 500 720 450 720 {lab=ui_in[5]}
C {lab_pin.sym} 450 720 0 0 {name=l216 sig_type=std_logic lab=ui_in[5]}
N 500 740 450 740 {lab=VGND}
C {lab_pin.sym} 450 740 0 0 {name=l217 sig_type=std_logic lab=VGND}
T {array A: davis_pixel_v2 x 9 (3x3 lattice)} -1700 40 0 0 0.4 0.4 {layer=4}
C {dvs_pixel.sym} -1600 950 0 0 {name=xb0}
N -1750 870 -1800 870 {lab=VDPWR}
C {lab_pin.sym} -1800 870 0 0 {name=l218 sig_type=std_logic lab=VDPWR}
N -1750 890 -1800 890 {lab=pd_b0}
C {lab_pin.sym} -1800 890 0 0 {name=l219 sig_type=std_logic lab=pd_b0}
N -1750 910 -1800 910 {lab=ua[5]}
C {lab_pin.sym} -1800 910 0 0 {name=l220 sig_type=std_logic lab=ua[5]}
N -1750 930 -1800 930 {lab=VDB}
C {lab_pin.sym} -1800 930 0 0 {name=l221 sig_type=std_logic lab=VDB}
N -1750 950 -1800 950 {lab=ua[3]}
C {lab_pin.sym} -1800 950 0 0 {name=l222 sig_type=std_logic lab=ua[3]}
N -1750 970 -1800 970 {lab=ua[4]}
C {lab_pin.sym} -1800 970 0 0 {name=l223 sig_type=std_logic lab=ua[4]}
N -1750 990 -1800 990 {lab=IB_SF}
C {lab_pin.sym} -1800 990 0 0 {name=l224 sig_type=std_logic lab=IB_SF}
N -1750 1010 -1800 1010 {lab=ui_in[0]}
C {lab_pin.sym} -1800 1010 0 0 {name=l225 sig_type=std_logic lab=ui_in[0]}
N -1750 1030 -1800 1030 {lab=VGND}
C {lab_pin.sym} -1800 1030 0 0 {name=l226 sig_type=std_logic lab=VGND}
N -1450 910 -1400 910 {lab=on_b0}
C {lab_pin.sym} -1400 910 0 1 {name=l227 sig_type=std_logic lab=on_b0}
N -1450 930 -1400 930 {lab=off_b0}
C {lab_pin.sym} -1400 930 0 1 {name=l228 sig_type=std_logic lab=off_b0}
N -1450 950 -1400 950 {lab=vlog_b0}
C {lab_pin.sym} -1400 950 0 1 {name=l229 sig_type=std_logic lab=vlog_b0}
N -1450 970 -1400 970 {lab=vsf_b0}
C {lab_pin.sym} -1400 970 0 1 {name=l230 sig_type=std_logic lab=vsf_b0}
N -1450 990 -1400 990 {lab=vdiff_b0}
C {lab_pin.sym} -1400 990 0 1 {name=l231 sig_type=std_logic lab=vdiff_b0}
C {emu_sink.sym} -1150 950 0 0 {name=xeb0}
N -1300 910 -1350 910 {lab=pd_b0}
C {lab_pin.sym} -1350 910 0 0 {name=l232 sig_type=std_logic lab=pd_b0}
N -1300 930 -1350 930 {lab=emu_src}
C {lab_pin.sym} -1350 930 0 0 {name=l233 sig_type=std_logic lab=emu_src}
N -1300 950 -1350 950 {lab=ui_in[4]}
C {lab_pin.sym} -1350 950 0 0 {name=l234 sig_type=std_logic lab=ui_in[4]}
N -1300 970 -1350 970 {lab=ui_in[5]}
C {lab_pin.sym} -1350 970 0 0 {name=l235 sig_type=std_logic lab=ui_in[5]}
N -1300 990 -1350 990 {lab=VGND}
C {lab_pin.sym} -1350 990 0 0 {name=l236 sig_type=std_logic lab=VGND}
C {dvs_pixel.sym} -700 950 0 0 {name=xb1}
N -850 870 -900 870 {lab=VDPWR}
C {lab_pin.sym} -900 870 0 0 {name=l237 sig_type=std_logic lab=VDPWR}
N -850 890 -900 890 {lab=pd_b1}
C {lab_pin.sym} -900 890 0 0 {name=l238 sig_type=std_logic lab=pd_b1}
N -850 910 -900 910 {lab=ua[5]}
C {lab_pin.sym} -900 910 0 0 {name=l239 sig_type=std_logic lab=ua[5]}
N -850 930 -900 930 {lab=VDB}
C {lab_pin.sym} -900 930 0 0 {name=l240 sig_type=std_logic lab=VDB}
N -850 950 -900 950 {lab=ua[3]}
C {lab_pin.sym} -900 950 0 0 {name=l241 sig_type=std_logic lab=ua[3]}
N -850 970 -900 970 {lab=ua[4]}
C {lab_pin.sym} -900 970 0 0 {name=l242 sig_type=std_logic lab=ua[4]}
N -850 990 -900 990 {lab=IB_SF}
C {lab_pin.sym} -900 990 0 0 {name=l243 sig_type=std_logic lab=IB_SF}
N -850 1010 -900 1010 {lab=ui_in[0]}
C {lab_pin.sym} -900 1010 0 0 {name=l244 sig_type=std_logic lab=ui_in[0]}
N -850 1030 -900 1030 {lab=VGND}
C {lab_pin.sym} -900 1030 0 0 {name=l245 sig_type=std_logic lab=VGND}
N -550 910 -500 910 {lab=on_b1}
C {lab_pin.sym} -500 910 0 1 {name=l246 sig_type=std_logic lab=on_b1}
N -550 930 -500 930 {lab=off_b1}
C {lab_pin.sym} -500 930 0 1 {name=l247 sig_type=std_logic lab=off_b1}
N -550 950 -500 950 {lab=vlog_b1}
C {lab_pin.sym} -500 950 0 1 {name=l248 sig_type=std_logic lab=vlog_b1}
N -550 970 -500 970 {lab=vsf_b1}
C {lab_pin.sym} -500 970 0 1 {name=l249 sig_type=std_logic lab=vsf_b1}
N -550 990 -500 990 {lab=vdiff_b1}
C {lab_pin.sym} -500 990 0 1 {name=l250 sig_type=std_logic lab=vdiff_b1}
C {emu_sink.sym} -250 950 0 0 {name=xeb1}
N -400 910 -450 910 {lab=pd_b1}
C {lab_pin.sym} -450 910 0 0 {name=l251 sig_type=std_logic lab=pd_b1}
N -400 930 -450 930 {lab=emu_src}
C {lab_pin.sym} -450 930 0 0 {name=l252 sig_type=std_logic lab=emu_src}
N -400 950 -450 950 {lab=ui_in[4]}
C {lab_pin.sym} -450 950 0 0 {name=l253 sig_type=std_logic lab=ui_in[4]}
N -400 970 -450 970 {lab=ui_in[5]}
C {lab_pin.sym} -450 970 0 0 {name=l254 sig_type=std_logic lab=ui_in[5]}
N -400 990 -450 990 {lab=VGND}
C {lab_pin.sym} -450 990 0 0 {name=l255 sig_type=std_logic lab=VGND}
C {dvs_pixel.sym} 200 950 0 0 {name=xb2}
N 50 870 0 870 {lab=VDPWR}
C {lab_pin.sym} 0 870 0 0 {name=l256 sig_type=std_logic lab=VDPWR}
N 50 890 0 890 {lab=pd_b2}
C {lab_pin.sym} 0 890 0 0 {name=l257 sig_type=std_logic lab=pd_b2}
N 50 910 0 910 {lab=ua[5]}
C {lab_pin.sym} 0 910 0 0 {name=l258 sig_type=std_logic lab=ua[5]}
N 50 930 0 930 {lab=VDB}
C {lab_pin.sym} 0 930 0 0 {name=l259 sig_type=std_logic lab=VDB}
N 50 950 0 950 {lab=ua[3]}
C {lab_pin.sym} 0 950 0 0 {name=l260 sig_type=std_logic lab=ua[3]}
N 50 970 0 970 {lab=ua[4]}
C {lab_pin.sym} 0 970 0 0 {name=l261 sig_type=std_logic lab=ua[4]}
N 50 990 0 990 {lab=IB_SF}
C {lab_pin.sym} 0 990 0 0 {name=l262 sig_type=std_logic lab=IB_SF}
N 50 1010 0 1010 {lab=ui_in[0]}
C {lab_pin.sym} 0 1010 0 0 {name=l263 sig_type=std_logic lab=ui_in[0]}
N 50 1030 0 1030 {lab=VGND}
C {lab_pin.sym} 0 1030 0 0 {name=l264 sig_type=std_logic lab=VGND}
N 350 910 400 910 {lab=on_b2}
C {lab_pin.sym} 400 910 0 1 {name=l265 sig_type=std_logic lab=on_b2}
N 350 930 400 930 {lab=off_b2}
C {lab_pin.sym} 400 930 0 1 {name=l266 sig_type=std_logic lab=off_b2}
N 350 950 400 950 {lab=vlog_b2}
C {lab_pin.sym} 400 950 0 1 {name=l267 sig_type=std_logic lab=vlog_b2}
N 350 970 400 970 {lab=vsf_b2}
C {lab_pin.sym} 400 970 0 1 {name=l268 sig_type=std_logic lab=vsf_b2}
N 350 990 400 990 {lab=vdiff_b2}
C {lab_pin.sym} 400 990 0 1 {name=l269 sig_type=std_logic lab=vdiff_b2}
C {emu_sink.sym} 650 950 0 0 {name=xeb2}
N 500 910 450 910 {lab=pd_b2}
C {lab_pin.sym} 450 910 0 0 {name=l270 sig_type=std_logic lab=pd_b2}
N 500 930 450 930 {lab=emu_src}
C {lab_pin.sym} 450 930 0 0 {name=l271 sig_type=std_logic lab=emu_src}
N 500 950 450 950 {lab=ui_in[4]}
C {lab_pin.sym} 450 950 0 0 {name=l272 sig_type=std_logic lab=ui_in[4]}
N 500 970 450 970 {lab=ui_in[5]}
C {lab_pin.sym} 450 970 0 0 {name=l273 sig_type=std_logic lab=ui_in[5]}
N 500 990 450 990 {lab=VGND}
C {lab_pin.sym} 450 990 0 0 {name=l274 sig_type=std_logic lab=VGND}
C {dvs_pixel.sym} -1600 1200 0 0 {name=xb3}
N -1750 1120 -1800 1120 {lab=VDPWR}
C {lab_pin.sym} -1800 1120 0 0 {name=l275 sig_type=std_logic lab=VDPWR}
N -1750 1140 -1800 1140 {lab=pd_b3}
C {lab_pin.sym} -1800 1140 0 0 {name=l276 sig_type=std_logic lab=pd_b3}
N -1750 1160 -1800 1160 {lab=ua[5]}
C {lab_pin.sym} -1800 1160 0 0 {name=l277 sig_type=std_logic lab=ua[5]}
N -1750 1180 -1800 1180 {lab=VDB}
C {lab_pin.sym} -1800 1180 0 0 {name=l278 sig_type=std_logic lab=VDB}
N -1750 1200 -1800 1200 {lab=ua[3]}
C {lab_pin.sym} -1800 1200 0 0 {name=l279 sig_type=std_logic lab=ua[3]}
N -1750 1220 -1800 1220 {lab=ua[4]}
C {lab_pin.sym} -1800 1220 0 0 {name=l280 sig_type=std_logic lab=ua[4]}
N -1750 1240 -1800 1240 {lab=IB_SF}
C {lab_pin.sym} -1800 1240 0 0 {name=l281 sig_type=std_logic lab=IB_SF}
N -1750 1260 -1800 1260 {lab=ui_in[0]}
C {lab_pin.sym} -1800 1260 0 0 {name=l282 sig_type=std_logic lab=ui_in[0]}
N -1750 1280 -1800 1280 {lab=VGND}
C {lab_pin.sym} -1800 1280 0 0 {name=l283 sig_type=std_logic lab=VGND}
N -1450 1160 -1400 1160 {lab=on_b3}
C {lab_pin.sym} -1400 1160 0 1 {name=l284 sig_type=std_logic lab=on_b3}
N -1450 1180 -1400 1180 {lab=off_b3}
C {lab_pin.sym} -1400 1180 0 1 {name=l285 sig_type=std_logic lab=off_b3}
N -1450 1200 -1400 1200 {lab=vlog_b3}
C {lab_pin.sym} -1400 1200 0 1 {name=l286 sig_type=std_logic lab=vlog_b3}
N -1450 1220 -1400 1220 {lab=vsf_b3}
C {lab_pin.sym} -1400 1220 0 1 {name=l287 sig_type=std_logic lab=vsf_b3}
N -1450 1240 -1400 1240 {lab=vdiff_b3}
C {lab_pin.sym} -1400 1240 0 1 {name=l288 sig_type=std_logic lab=vdiff_b3}
C {emu_sink.sym} -1150 1200 0 0 {name=xeb3}
N -1300 1160 -1350 1160 {lab=pd_b3}
C {lab_pin.sym} -1350 1160 0 0 {name=l289 sig_type=std_logic lab=pd_b3}
N -1300 1180 -1350 1180 {lab=emu_src}
C {lab_pin.sym} -1350 1180 0 0 {name=l290 sig_type=std_logic lab=emu_src}
N -1300 1200 -1350 1200 {lab=ui_in[4]}
C {lab_pin.sym} -1350 1200 0 0 {name=l291 sig_type=std_logic lab=ui_in[4]}
N -1300 1220 -1350 1220 {lab=ui_in[5]}
C {lab_pin.sym} -1350 1220 0 0 {name=l292 sig_type=std_logic lab=ui_in[5]}
N -1300 1240 -1350 1240 {lab=VGND}
C {lab_pin.sym} -1350 1240 0 0 {name=l293 sig_type=std_logic lab=VGND}
C {dvs_pixel.sym} -700 1200 0 0 {name=xb4}
N -850 1120 -900 1120 {lab=VDPWR}
C {lab_pin.sym} -900 1120 0 0 {name=l294 sig_type=std_logic lab=VDPWR}
N -850 1140 -900 1140 {lab=pd_b4}
C {lab_pin.sym} -900 1140 0 0 {name=l295 sig_type=std_logic lab=pd_b4}
N -850 1160 -900 1160 {lab=ua[5]}
C {lab_pin.sym} -900 1160 0 0 {name=l296 sig_type=std_logic lab=ua[5]}
N -850 1180 -900 1180 {lab=VDB}
C {lab_pin.sym} -900 1180 0 0 {name=l297 sig_type=std_logic lab=VDB}
N -850 1200 -900 1200 {lab=ua[3]}
C {lab_pin.sym} -900 1200 0 0 {name=l298 sig_type=std_logic lab=ua[3]}
N -850 1220 -900 1220 {lab=ua[4]}
C {lab_pin.sym} -900 1220 0 0 {name=l299 sig_type=std_logic lab=ua[4]}
N -850 1240 -900 1240 {lab=IB_SF}
C {lab_pin.sym} -900 1240 0 0 {name=l300 sig_type=std_logic lab=IB_SF}
N -850 1260 -900 1260 {lab=ui_in[0]}
C {lab_pin.sym} -900 1260 0 0 {name=l301 sig_type=std_logic lab=ui_in[0]}
N -850 1280 -900 1280 {lab=VGND}
C {lab_pin.sym} -900 1280 0 0 {name=l302 sig_type=std_logic lab=VGND}
N -550 1160 -500 1160 {lab=on_b4}
C {lab_pin.sym} -500 1160 0 1 {name=l303 sig_type=std_logic lab=on_b4}
N -550 1180 -500 1180 {lab=off_b4}
C {lab_pin.sym} -500 1180 0 1 {name=l304 sig_type=std_logic lab=off_b4}
N -550 1200 -500 1200 {lab=vlog_b4}
C {lab_pin.sym} -500 1200 0 1 {name=l305 sig_type=std_logic lab=vlog_b4}
N -550 1220 -500 1220 {lab=vsf_b4}
C {lab_pin.sym} -500 1220 0 1 {name=l306 sig_type=std_logic lab=vsf_b4}
N -550 1240 -500 1240 {lab=vdiff_b4}
C {lab_pin.sym} -500 1240 0 1 {name=l307 sig_type=std_logic lab=vdiff_b4}
C {emu_sink.sym} -250 1200 0 0 {name=xeb4}
N -400 1160 -450 1160 {lab=pd_b4}
C {lab_pin.sym} -450 1160 0 0 {name=l308 sig_type=std_logic lab=pd_b4}
N -400 1180 -450 1180 {lab=emu_src}
C {lab_pin.sym} -450 1180 0 0 {name=l309 sig_type=std_logic lab=emu_src}
N -400 1200 -450 1200 {lab=ui_in[4]}
C {lab_pin.sym} -450 1200 0 0 {name=l310 sig_type=std_logic lab=ui_in[4]}
N -400 1220 -450 1220 {lab=ui_in[5]}
C {lab_pin.sym} -450 1220 0 0 {name=l311 sig_type=std_logic lab=ui_in[5]}
N -400 1240 -450 1240 {lab=VGND}
C {lab_pin.sym} -450 1240 0 0 {name=l312 sig_type=std_logic lab=VGND}
C {dvs_pixel.sym} 200 1200 0 0 {name=xb5}
N 50 1120 0 1120 {lab=VDPWR}
C {lab_pin.sym} 0 1120 0 0 {name=l313 sig_type=std_logic lab=VDPWR}
N 50 1140 0 1140 {lab=pd_b5}
C {lab_pin.sym} 0 1140 0 0 {name=l314 sig_type=std_logic lab=pd_b5}
N 50 1160 0 1160 {lab=ua[5]}
C {lab_pin.sym} 0 1160 0 0 {name=l315 sig_type=std_logic lab=ua[5]}
N 50 1180 0 1180 {lab=VDB}
C {lab_pin.sym} 0 1180 0 0 {name=l316 sig_type=std_logic lab=VDB}
N 50 1200 0 1200 {lab=ua[3]}
C {lab_pin.sym} 0 1200 0 0 {name=l317 sig_type=std_logic lab=ua[3]}
N 50 1220 0 1220 {lab=ua[4]}
C {lab_pin.sym} 0 1220 0 0 {name=l318 sig_type=std_logic lab=ua[4]}
N 50 1240 0 1240 {lab=IB_SF}
C {lab_pin.sym} 0 1240 0 0 {name=l319 sig_type=std_logic lab=IB_SF}
N 50 1260 0 1260 {lab=ui_in[0]}
C {lab_pin.sym} 0 1260 0 0 {name=l320 sig_type=std_logic lab=ui_in[0]}
N 50 1280 0 1280 {lab=VGND}
C {lab_pin.sym} 0 1280 0 0 {name=l321 sig_type=std_logic lab=VGND}
N 350 1160 400 1160 {lab=on_b5}
C {lab_pin.sym} 400 1160 0 1 {name=l322 sig_type=std_logic lab=on_b5}
N 350 1180 400 1180 {lab=off_b5}
C {lab_pin.sym} 400 1180 0 1 {name=l323 sig_type=std_logic lab=off_b5}
N 350 1200 400 1200 {lab=vlog_b5}
C {lab_pin.sym} 400 1200 0 1 {name=l324 sig_type=std_logic lab=vlog_b5}
N 350 1220 400 1220 {lab=vsf_b5}
C {lab_pin.sym} 400 1220 0 1 {name=l325 sig_type=std_logic lab=vsf_b5}
N 350 1240 400 1240 {lab=vdiff_b5}
C {lab_pin.sym} 400 1240 0 1 {name=l326 sig_type=std_logic lab=vdiff_b5}
C {emu_sink.sym} 650 1200 0 0 {name=xeb5}
N 500 1160 450 1160 {lab=pd_b5}
C {lab_pin.sym} 450 1160 0 0 {name=l327 sig_type=std_logic lab=pd_b5}
N 500 1180 450 1180 {lab=emu_src}
C {lab_pin.sym} 450 1180 0 0 {name=l328 sig_type=std_logic lab=emu_src}
N 500 1200 450 1200 {lab=ui_in[4]}
C {lab_pin.sym} 450 1200 0 0 {name=l329 sig_type=std_logic lab=ui_in[4]}
N 500 1220 450 1220 {lab=ui_in[5]}
C {lab_pin.sym} 450 1220 0 0 {name=l330 sig_type=std_logic lab=ui_in[5]}
N 500 1240 450 1240 {lab=VGND}
C {lab_pin.sym} 450 1240 0 0 {name=l331 sig_type=std_logic lab=VGND}
C {dvs_pixel.sym} -1600 1450 0 0 {name=xb6}
N -1750 1370 -1800 1370 {lab=VDPWR}
C {lab_pin.sym} -1800 1370 0 0 {name=l332 sig_type=std_logic lab=VDPWR}
N -1750 1390 -1800 1390 {lab=pd_b6}
C {lab_pin.sym} -1800 1390 0 0 {name=l333 sig_type=std_logic lab=pd_b6}
N -1750 1410 -1800 1410 {lab=ua[5]}
C {lab_pin.sym} -1800 1410 0 0 {name=l334 sig_type=std_logic lab=ua[5]}
N -1750 1430 -1800 1430 {lab=VDB}
C {lab_pin.sym} -1800 1430 0 0 {name=l335 sig_type=std_logic lab=VDB}
N -1750 1450 -1800 1450 {lab=ua[3]}
C {lab_pin.sym} -1800 1450 0 0 {name=l336 sig_type=std_logic lab=ua[3]}
N -1750 1470 -1800 1470 {lab=ua[4]}
C {lab_pin.sym} -1800 1470 0 0 {name=l337 sig_type=std_logic lab=ua[4]}
N -1750 1490 -1800 1490 {lab=IB_SF}
C {lab_pin.sym} -1800 1490 0 0 {name=l338 sig_type=std_logic lab=IB_SF}
N -1750 1510 -1800 1510 {lab=ui_in[0]}
C {lab_pin.sym} -1800 1510 0 0 {name=l339 sig_type=std_logic lab=ui_in[0]}
N -1750 1530 -1800 1530 {lab=VGND}
C {lab_pin.sym} -1800 1530 0 0 {name=l340 sig_type=std_logic lab=VGND}
N -1450 1410 -1400 1410 {lab=on_b6}
C {lab_pin.sym} -1400 1410 0 1 {name=l341 sig_type=std_logic lab=on_b6}
N -1450 1430 -1400 1430 {lab=off_b6}
C {lab_pin.sym} -1400 1430 0 1 {name=l342 sig_type=std_logic lab=off_b6}
N -1450 1450 -1400 1450 {lab=vlog_b6}
C {lab_pin.sym} -1400 1450 0 1 {name=l343 sig_type=std_logic lab=vlog_b6}
N -1450 1470 -1400 1470 {lab=vsf_b6}
C {lab_pin.sym} -1400 1470 0 1 {name=l344 sig_type=std_logic lab=vsf_b6}
N -1450 1490 -1400 1490 {lab=vdiff_b6}
C {lab_pin.sym} -1400 1490 0 1 {name=l345 sig_type=std_logic lab=vdiff_b6}
C {emu_sink.sym} -1150 1450 0 0 {name=xeb6}
N -1300 1410 -1350 1410 {lab=pd_b6}
C {lab_pin.sym} -1350 1410 0 0 {name=l346 sig_type=std_logic lab=pd_b6}
N -1300 1430 -1350 1430 {lab=emu_src}
C {lab_pin.sym} -1350 1430 0 0 {name=l347 sig_type=std_logic lab=emu_src}
N -1300 1450 -1350 1450 {lab=ui_in[4]}
C {lab_pin.sym} -1350 1450 0 0 {name=l348 sig_type=std_logic lab=ui_in[4]}
N -1300 1470 -1350 1470 {lab=ui_in[5]}
C {lab_pin.sym} -1350 1470 0 0 {name=l349 sig_type=std_logic lab=ui_in[5]}
N -1300 1490 -1350 1490 {lab=VGND}
C {lab_pin.sym} -1350 1490 0 0 {name=l350 sig_type=std_logic lab=VGND}
C {dvs_pixel.sym} -700 1450 0 0 {name=xb7}
N -850 1370 -900 1370 {lab=VDPWR}
C {lab_pin.sym} -900 1370 0 0 {name=l351 sig_type=std_logic lab=VDPWR}
N -850 1390 -900 1390 {lab=pd_b7}
C {lab_pin.sym} -900 1390 0 0 {name=l352 sig_type=std_logic lab=pd_b7}
N -850 1410 -900 1410 {lab=ua[5]}
C {lab_pin.sym} -900 1410 0 0 {name=l353 sig_type=std_logic lab=ua[5]}
N -850 1430 -900 1430 {lab=VDB}
C {lab_pin.sym} -900 1430 0 0 {name=l354 sig_type=std_logic lab=VDB}
N -850 1450 -900 1450 {lab=ua[3]}
C {lab_pin.sym} -900 1450 0 0 {name=l355 sig_type=std_logic lab=ua[3]}
N -850 1470 -900 1470 {lab=ua[4]}
C {lab_pin.sym} -900 1470 0 0 {name=l356 sig_type=std_logic lab=ua[4]}
N -850 1490 -900 1490 {lab=IB_SF}
C {lab_pin.sym} -900 1490 0 0 {name=l357 sig_type=std_logic lab=IB_SF}
N -850 1510 -900 1510 {lab=ui_in[0]}
C {lab_pin.sym} -900 1510 0 0 {name=l358 sig_type=std_logic lab=ui_in[0]}
N -850 1530 -900 1530 {lab=VGND}
C {lab_pin.sym} -900 1530 0 0 {name=l359 sig_type=std_logic lab=VGND}
N -550 1410 -500 1410 {lab=on_b7}
C {lab_pin.sym} -500 1410 0 1 {name=l360 sig_type=std_logic lab=on_b7}
N -550 1430 -500 1430 {lab=off_b7}
C {lab_pin.sym} -500 1430 0 1 {name=l361 sig_type=std_logic lab=off_b7}
N -550 1450 -500 1450 {lab=vlog_b7}
C {lab_pin.sym} -500 1450 0 1 {name=l362 sig_type=std_logic lab=vlog_b7}
N -550 1470 -500 1470 {lab=vsf_b7}
C {lab_pin.sym} -500 1470 0 1 {name=l363 sig_type=std_logic lab=vsf_b7}
N -550 1490 -500 1490 {lab=vdiff_b7}
C {lab_pin.sym} -500 1490 0 1 {name=l364 sig_type=std_logic lab=vdiff_b7}
C {emu_sink.sym} -250 1450 0 0 {name=xeb7}
N -400 1410 -450 1410 {lab=pd_b7}
C {lab_pin.sym} -450 1410 0 0 {name=l365 sig_type=std_logic lab=pd_b7}
N -400 1430 -450 1430 {lab=emu_src}
C {lab_pin.sym} -450 1430 0 0 {name=l366 sig_type=std_logic lab=emu_src}
N -400 1450 -450 1450 {lab=ui_in[4]}
C {lab_pin.sym} -450 1450 0 0 {name=l367 sig_type=std_logic lab=ui_in[4]}
N -400 1470 -450 1470 {lab=ui_in[5]}
C {lab_pin.sym} -450 1470 0 0 {name=l368 sig_type=std_logic lab=ui_in[5]}
N -400 1490 -450 1490 {lab=VGND}
C {lab_pin.sym} -450 1490 0 0 {name=l369 sig_type=std_logic lab=VGND}
C {dvs_pixel.sym} 200 1450 0 0 {name=xb8}
N 50 1370 0 1370 {lab=VDPWR}
C {lab_pin.sym} 0 1370 0 0 {name=l370 sig_type=std_logic lab=VDPWR}
N 50 1390 0 1390 {lab=pd_b8}
C {lab_pin.sym} 0 1390 0 0 {name=l371 sig_type=std_logic lab=pd_b8}
N 50 1410 0 1410 {lab=ua[5]}
C {lab_pin.sym} 0 1410 0 0 {name=l372 sig_type=std_logic lab=ua[5]}
N 50 1430 0 1430 {lab=VDB}
C {lab_pin.sym} 0 1430 0 0 {name=l373 sig_type=std_logic lab=VDB}
N 50 1450 0 1450 {lab=ua[3]}
C {lab_pin.sym} 0 1450 0 0 {name=l374 sig_type=std_logic lab=ua[3]}
N 50 1470 0 1470 {lab=ua[4]}
C {lab_pin.sym} 0 1470 0 0 {name=l375 sig_type=std_logic lab=ua[4]}
N 50 1490 0 1490 {lab=IB_SF}
C {lab_pin.sym} 0 1490 0 0 {name=l376 sig_type=std_logic lab=IB_SF}
N 50 1510 0 1510 {lab=ui_in[0]}
C {lab_pin.sym} 0 1510 0 0 {name=l377 sig_type=std_logic lab=ui_in[0]}
N 50 1530 0 1530 {lab=VGND}
C {lab_pin.sym} 0 1530 0 0 {name=l378 sig_type=std_logic lab=VGND}
N 350 1410 400 1410 {lab=on_b8}
C {lab_pin.sym} 400 1410 0 1 {name=l379 sig_type=std_logic lab=on_b8}
N 350 1430 400 1430 {lab=off_b8}
C {lab_pin.sym} 400 1430 0 1 {name=l380 sig_type=std_logic lab=off_b8}
N 350 1450 400 1450 {lab=vlog_b8}
C {lab_pin.sym} 400 1450 0 1 {name=l381 sig_type=std_logic lab=vlog_b8}
N 350 1470 400 1470 {lab=vsf_b8}
C {lab_pin.sym} 400 1470 0 1 {name=l382 sig_type=std_logic lab=vsf_b8}
N 350 1490 400 1490 {lab=vdiff_b8}
C {lab_pin.sym} 400 1490 0 1 {name=l383 sig_type=std_logic lab=vdiff_b8}
C {emu_sink.sym} 650 1450 0 0 {name=xeb8}
N 500 1410 450 1410 {lab=pd_b8}
C {lab_pin.sym} 450 1410 0 0 {name=l384 sig_type=std_logic lab=pd_b8}
N 500 1430 450 1430 {lab=emu_src}
C {lab_pin.sym} 450 1430 0 0 {name=l385 sig_type=std_logic lab=emu_src}
N 500 1450 450 1450 {lab=ui_in[4]}
C {lab_pin.sym} 450 1450 0 0 {name=l386 sig_type=std_logic lab=ui_in[4]}
N 500 1470 450 1470 {lab=ui_in[5]}
C {lab_pin.sym} 450 1470 0 0 {name=l387 sig_type=std_logic lab=ui_in[5]}
N 500 1490 450 1490 {lab=VGND}
C {lab_pin.sym} 450 1490 0 0 {name=l388 sig_type=std_logic lab=VGND}
T {array B: dvs_pixel x 9 (3x3 lattice)} -1700 790 0 0 0.4 0.4 {layer=4}
C {hs_pixel.sym} -1600 1700 0 0 {name=xc0}
N -1750 1570 -1800 1570 {lab=VDPWR}
C {lab_pin.sym} -1800 1570 0 0 {name=l389 sig_type=std_logic lab=VDPWR}
N -1750 1590 -1800 1590 {lab=pd_c0}
C {lab_pin.sym} -1800 1590 0 0 {name=l390 sig_type=std_logic lab=pd_c0}
N -1750 1610 -1800 1610 {lab=ua[5]}
C {lab_pin.sym} -1800 1610 0 0 {name=l391 sig_type=std_logic lab=ua[5]}
N -1750 1630 -1800 1630 {lab=VDB}
C {lab_pin.sym} -1800 1630 0 0 {name=l392 sig_type=std_logic lab=VDB}
N -1750 1650 -1800 1650 {lab=ua[3]}
C {lab_pin.sym} -1800 1650 0 0 {name=l393 sig_type=std_logic lab=ua[3]}
N -1750 1670 -1800 1670 {lab=ua[4]}
C {lab_pin.sym} -1800 1670 0 0 {name=l394 sig_type=std_logic lab=ua[4]}
N -1750 1690 -1800 1690 {lab=IB_SF}
C {lab_pin.sym} -1800 1690 0 0 {name=l395 sig_type=std_logic lab=IB_SF}
N -1750 1710 -1800 1710 {lab=ui_in[0]}
C {lab_pin.sym} -1800 1710 0 0 {name=l396 sig_type=std_logic lab=ui_in[0]}
N -1750 1730 -1800 1730 {lab=uio_in[6]}
C {lab_pin.sym} -1800 1730 0 0 {name=l397 sig_type=std_logic lab=uio_in[6]}
N -1750 1750 -1800 1750 {lab=uio_in[7]}
C {lab_pin.sym} -1800 1750 0 0 {name=l398 sig_type=std_logic lab=uio_in[7]}
N -1750 1770 -1800 1770 {lab=ui_in[1]}
C {lab_pin.sym} -1800 1770 0 0 {name=l399 sig_type=std_logic lab=ui_in[1]}
N -1750 1790 -1800 1790 {lab=ui_in[2]}
C {lab_pin.sym} -1800 1790 0 0 {name=l400 sig_type=std_logic lab=ui_in[2]}
N -1750 1810 -1800 1810 {lab=ui_in[3]}
C {lab_pin.sym} -1800 1810 0 0 {name=l401 sig_type=std_logic lab=ui_in[3]}
N -1750 1830 -1800 1830 {lab=VGND}
C {lab_pin.sym} -1800 1830 0 0 {name=l402 sig_type=std_logic lab=VGND}
N -1450 1650 -1400 1650 {lab=on_c0}
C {lab_pin.sym} -1400 1650 0 1 {name=l403 sig_type=std_logic lab=on_c0}
N -1450 1670 -1400 1670 {lab=off_c0}
C {lab_pin.sym} -1400 1670 0 1 {name=l404 sig_type=std_logic lab=off_c0}
N -1450 1690 -1400 1690 {lab=vlog_c0}
C {lab_pin.sym} -1400 1690 0 1 {name=l405 sig_type=std_logic lab=vlog_c0}
N -1450 1710 -1400 1710 {lab=vsf_c0}
C {lab_pin.sym} -1400 1710 0 1 {name=l406 sig_type=std_logic lab=vsf_c0}
N -1450 1730 -1400 1730 {lab=vdiff_c0}
C {lab_pin.sym} -1400 1730 0 1 {name=l407 sig_type=std_logic lab=vdiff_c0}
N -1450 1750 -1400 1750 {lab=col_c0}
C {lab_pin.sym} -1400 1750 0 1 {name=l408 sig_type=std_logic lab=col_c0}
C {emu_sink.sym} -1150 1700 0 0 {name=xec0}
N -1300 1660 -1350 1660 {lab=pd_c0}
C {lab_pin.sym} -1350 1660 0 0 {name=l409 sig_type=std_logic lab=pd_c0}
N -1300 1680 -1350 1680 {lab=emu_src}
C {lab_pin.sym} -1350 1680 0 0 {name=l410 sig_type=std_logic lab=emu_src}
N -1300 1700 -1350 1700 {lab=ui_in[4]}
C {lab_pin.sym} -1350 1700 0 0 {name=l411 sig_type=std_logic lab=ui_in[4]}
N -1300 1720 -1350 1720 {lab=ui_in[5]}
C {lab_pin.sym} -1350 1720 0 0 {name=l412 sig_type=std_logic lab=ui_in[5]}
N -1300 1740 -1350 1740 {lab=VGND}
C {lab_pin.sym} -1350 1740 0 0 {name=l413 sig_type=std_logic lab=VGND}
C {hs_pixel.sym} -700 1700 0 0 {name=xc1}
N -850 1570 -900 1570 {lab=VDPWR}
C {lab_pin.sym} -900 1570 0 0 {name=l414 sig_type=std_logic lab=VDPWR}
N -850 1590 -900 1590 {lab=pd_c1}
C {lab_pin.sym} -900 1590 0 0 {name=l415 sig_type=std_logic lab=pd_c1}
N -850 1610 -900 1610 {lab=ua[5]}
C {lab_pin.sym} -900 1610 0 0 {name=l416 sig_type=std_logic lab=ua[5]}
N -850 1630 -900 1630 {lab=VDB}
C {lab_pin.sym} -900 1630 0 0 {name=l417 sig_type=std_logic lab=VDB}
N -850 1650 -900 1650 {lab=ua[3]}
C {lab_pin.sym} -900 1650 0 0 {name=l418 sig_type=std_logic lab=ua[3]}
N -850 1670 -900 1670 {lab=ua[4]}
C {lab_pin.sym} -900 1670 0 0 {name=l419 sig_type=std_logic lab=ua[4]}
N -850 1690 -900 1690 {lab=IB_SF}
C {lab_pin.sym} -900 1690 0 0 {name=l420 sig_type=std_logic lab=IB_SF}
N -850 1710 -900 1710 {lab=ui_in[0]}
C {lab_pin.sym} -900 1710 0 0 {name=l421 sig_type=std_logic lab=ui_in[0]}
N -850 1730 -900 1730 {lab=uio_in[6]}
C {lab_pin.sym} -900 1730 0 0 {name=l422 sig_type=std_logic lab=uio_in[6]}
N -850 1750 -900 1750 {lab=uio_in[7]}
C {lab_pin.sym} -900 1750 0 0 {name=l423 sig_type=std_logic lab=uio_in[7]}
N -850 1770 -900 1770 {lab=ui_in[1]}
C {lab_pin.sym} -900 1770 0 0 {name=l424 sig_type=std_logic lab=ui_in[1]}
N -850 1790 -900 1790 {lab=ui_in[2]}
C {lab_pin.sym} -900 1790 0 0 {name=l425 sig_type=std_logic lab=ui_in[2]}
N -850 1810 -900 1810 {lab=ui_in[3]}
C {lab_pin.sym} -900 1810 0 0 {name=l426 sig_type=std_logic lab=ui_in[3]}
N -850 1830 -900 1830 {lab=VGND}
C {lab_pin.sym} -900 1830 0 0 {name=l427 sig_type=std_logic lab=VGND}
N -550 1650 -500 1650 {lab=on_c1}
C {lab_pin.sym} -500 1650 0 1 {name=l428 sig_type=std_logic lab=on_c1}
N -550 1670 -500 1670 {lab=off_c1}
C {lab_pin.sym} -500 1670 0 1 {name=l429 sig_type=std_logic lab=off_c1}
N -550 1690 -500 1690 {lab=vlog_c1}
C {lab_pin.sym} -500 1690 0 1 {name=l430 sig_type=std_logic lab=vlog_c1}
N -550 1710 -500 1710 {lab=vsf_c1}
C {lab_pin.sym} -500 1710 0 1 {name=l431 sig_type=std_logic lab=vsf_c1}
N -550 1730 -500 1730 {lab=vdiff_c1}
C {lab_pin.sym} -500 1730 0 1 {name=l432 sig_type=std_logic lab=vdiff_c1}
N -550 1750 -500 1750 {lab=col_c1}
C {lab_pin.sym} -500 1750 0 1 {name=l433 sig_type=std_logic lab=col_c1}
C {emu_sink.sym} -250 1700 0 0 {name=xec1}
N -400 1660 -450 1660 {lab=pd_c1}
C {lab_pin.sym} -450 1660 0 0 {name=l434 sig_type=std_logic lab=pd_c1}
N -400 1680 -450 1680 {lab=emu_src}
C {lab_pin.sym} -450 1680 0 0 {name=l435 sig_type=std_logic lab=emu_src}
N -400 1700 -450 1700 {lab=ui_in[4]}
C {lab_pin.sym} -450 1700 0 0 {name=l436 sig_type=std_logic lab=ui_in[4]}
N -400 1720 -450 1720 {lab=ui_in[5]}
C {lab_pin.sym} -450 1720 0 0 {name=l437 sig_type=std_logic lab=ui_in[5]}
N -400 1740 -450 1740 {lab=VGND}
C {lab_pin.sym} -450 1740 0 0 {name=l438 sig_type=std_logic lab=VGND}
C {hs_pixel.sym} 200 1700 0 0 {name=xc2}
N 50 1570 0 1570 {lab=VDPWR}
C {lab_pin.sym} 0 1570 0 0 {name=l439 sig_type=std_logic lab=VDPWR}
N 50 1590 0 1590 {lab=pd_c2}
C {lab_pin.sym} 0 1590 0 0 {name=l440 sig_type=std_logic lab=pd_c2}
N 50 1610 0 1610 {lab=ua[5]}
C {lab_pin.sym} 0 1610 0 0 {name=l441 sig_type=std_logic lab=ua[5]}
N 50 1630 0 1630 {lab=VDB}
C {lab_pin.sym} 0 1630 0 0 {name=l442 sig_type=std_logic lab=VDB}
N 50 1650 0 1650 {lab=ua[3]}
C {lab_pin.sym} 0 1650 0 0 {name=l443 sig_type=std_logic lab=ua[3]}
N 50 1670 0 1670 {lab=ua[4]}
C {lab_pin.sym} 0 1670 0 0 {name=l444 sig_type=std_logic lab=ua[4]}
N 50 1690 0 1690 {lab=IB_SF}
C {lab_pin.sym} 0 1690 0 0 {name=l445 sig_type=std_logic lab=IB_SF}
N 50 1710 0 1710 {lab=ui_in[0]}
C {lab_pin.sym} 0 1710 0 0 {name=l446 sig_type=std_logic lab=ui_in[0]}
N 50 1730 0 1730 {lab=uio_in[6]}
C {lab_pin.sym} 0 1730 0 0 {name=l447 sig_type=std_logic lab=uio_in[6]}
N 50 1750 0 1750 {lab=uio_in[7]}
C {lab_pin.sym} 0 1750 0 0 {name=l448 sig_type=std_logic lab=uio_in[7]}
N 50 1770 0 1770 {lab=ui_in[1]}
C {lab_pin.sym} 0 1770 0 0 {name=l449 sig_type=std_logic lab=ui_in[1]}
N 50 1790 0 1790 {lab=ui_in[2]}
C {lab_pin.sym} 0 1790 0 0 {name=l450 sig_type=std_logic lab=ui_in[2]}
N 50 1810 0 1810 {lab=ui_in[3]}
C {lab_pin.sym} 0 1810 0 0 {name=l451 sig_type=std_logic lab=ui_in[3]}
N 50 1830 0 1830 {lab=VGND}
C {lab_pin.sym} 0 1830 0 0 {name=l452 sig_type=std_logic lab=VGND}
N 350 1650 400 1650 {lab=on_c2}
C {lab_pin.sym} 400 1650 0 1 {name=l453 sig_type=std_logic lab=on_c2}
N 350 1670 400 1670 {lab=off_c2}
C {lab_pin.sym} 400 1670 0 1 {name=l454 sig_type=std_logic lab=off_c2}
N 350 1690 400 1690 {lab=vlog_c2}
C {lab_pin.sym} 400 1690 0 1 {name=l455 sig_type=std_logic lab=vlog_c2}
N 350 1710 400 1710 {lab=vsf_c2}
C {lab_pin.sym} 400 1710 0 1 {name=l456 sig_type=std_logic lab=vsf_c2}
N 350 1730 400 1730 {lab=vdiff_c2}
C {lab_pin.sym} 400 1730 0 1 {name=l457 sig_type=std_logic lab=vdiff_c2}
N 350 1750 400 1750 {lab=col_c2}
C {lab_pin.sym} 400 1750 0 1 {name=l458 sig_type=std_logic lab=col_c2}
C {emu_sink.sym} 650 1700 0 0 {name=xec2}
N 500 1660 450 1660 {lab=pd_c2}
C {lab_pin.sym} 450 1660 0 0 {name=l459 sig_type=std_logic lab=pd_c2}
N 500 1680 450 1680 {lab=emu_src}
C {lab_pin.sym} 450 1680 0 0 {name=l460 sig_type=std_logic lab=emu_src}
N 500 1700 450 1700 {lab=ui_in[4]}
C {lab_pin.sym} 450 1700 0 0 {name=l461 sig_type=std_logic lab=ui_in[4]}
N 500 1720 450 1720 {lab=ui_in[5]}
C {lab_pin.sym} 450 1720 0 0 {name=l462 sig_type=std_logic lab=ui_in[5]}
N 500 1740 450 1740 {lab=VGND}
C {lab_pin.sym} 450 1740 0 0 {name=l463 sig_type=std_logic lab=VGND}
C {hs_pixel.sym} -1600 1950 0 0 {name=xc3}
N -1750 1820 -1800 1820 {lab=VDPWR}
C {lab_pin.sym} -1800 1820 0 0 {name=l464 sig_type=std_logic lab=VDPWR}
N -1750 1840 -1800 1840 {lab=pd_c3}
C {lab_pin.sym} -1800 1840 0 0 {name=l465 sig_type=std_logic lab=pd_c3}
N -1750 1860 -1800 1860 {lab=ua[5]}
C {lab_pin.sym} -1800 1860 0 0 {name=l466 sig_type=std_logic lab=ua[5]}
N -1750 1880 -1800 1880 {lab=VDB}
C {lab_pin.sym} -1800 1880 0 0 {name=l467 sig_type=std_logic lab=VDB}
N -1750 1900 -1800 1900 {lab=ua[3]}
C {lab_pin.sym} -1800 1900 0 0 {name=l468 sig_type=std_logic lab=ua[3]}
N -1750 1920 -1800 1920 {lab=ua[4]}
C {lab_pin.sym} -1800 1920 0 0 {name=l469 sig_type=std_logic lab=ua[4]}
N -1750 1940 -1800 1940 {lab=IB_SF}
C {lab_pin.sym} -1800 1940 0 0 {name=l470 sig_type=std_logic lab=IB_SF}
N -1750 1960 -1800 1960 {lab=ui_in[0]}
C {lab_pin.sym} -1800 1960 0 0 {name=l471 sig_type=std_logic lab=ui_in[0]}
N -1750 1980 -1800 1980 {lab=uio_in[6]}
C {lab_pin.sym} -1800 1980 0 0 {name=l472 sig_type=std_logic lab=uio_in[6]}
N -1750 2000 -1800 2000 {lab=uio_in[7]}
C {lab_pin.sym} -1800 2000 0 0 {name=l473 sig_type=std_logic lab=uio_in[7]}
N -1750 2020 -1800 2020 {lab=ui_in[1]}
C {lab_pin.sym} -1800 2020 0 0 {name=l474 sig_type=std_logic lab=ui_in[1]}
N -1750 2040 -1800 2040 {lab=ui_in[2]}
C {lab_pin.sym} -1800 2040 0 0 {name=l475 sig_type=std_logic lab=ui_in[2]}
N -1750 2060 -1800 2060 {lab=ui_in[3]}
C {lab_pin.sym} -1800 2060 0 0 {name=l476 sig_type=std_logic lab=ui_in[3]}
N -1750 2080 -1800 2080 {lab=VGND}
C {lab_pin.sym} -1800 2080 0 0 {name=l477 sig_type=std_logic lab=VGND}
N -1450 1900 -1400 1900 {lab=on_c3}
C {lab_pin.sym} -1400 1900 0 1 {name=l478 sig_type=std_logic lab=on_c3}
N -1450 1920 -1400 1920 {lab=off_c3}
C {lab_pin.sym} -1400 1920 0 1 {name=l479 sig_type=std_logic lab=off_c3}
N -1450 1940 -1400 1940 {lab=vlog_c3}
C {lab_pin.sym} -1400 1940 0 1 {name=l480 sig_type=std_logic lab=vlog_c3}
N -1450 1960 -1400 1960 {lab=vsf_c3}
C {lab_pin.sym} -1400 1960 0 1 {name=l481 sig_type=std_logic lab=vsf_c3}
N -1450 1980 -1400 1980 {lab=vdiff_c3}
C {lab_pin.sym} -1400 1980 0 1 {name=l482 sig_type=std_logic lab=vdiff_c3}
N -1450 2000 -1400 2000 {lab=col_c3}
C {lab_pin.sym} -1400 2000 0 1 {name=l483 sig_type=std_logic lab=col_c3}
C {emu_sink.sym} -1150 1950 0 0 {name=xec3}
N -1300 1910 -1350 1910 {lab=pd_c3}
C {lab_pin.sym} -1350 1910 0 0 {name=l484 sig_type=std_logic lab=pd_c3}
N -1300 1930 -1350 1930 {lab=emu_src}
C {lab_pin.sym} -1350 1930 0 0 {name=l485 sig_type=std_logic lab=emu_src}
N -1300 1950 -1350 1950 {lab=ui_in[4]}
C {lab_pin.sym} -1350 1950 0 0 {name=l486 sig_type=std_logic lab=ui_in[4]}
N -1300 1970 -1350 1970 {lab=ui_in[5]}
C {lab_pin.sym} -1350 1970 0 0 {name=l487 sig_type=std_logic lab=ui_in[5]}
N -1300 1990 -1350 1990 {lab=VGND}
C {lab_pin.sym} -1350 1990 0 0 {name=l488 sig_type=std_logic lab=VGND}
C {hs_pixel.sym} -700 1950 0 0 {name=xc4}
N -850 1820 -900 1820 {lab=VDPWR}
C {lab_pin.sym} -900 1820 0 0 {name=l489 sig_type=std_logic lab=VDPWR}
N -850 1840 -900 1840 {lab=pd_c4}
C {lab_pin.sym} -900 1840 0 0 {name=l490 sig_type=std_logic lab=pd_c4}
N -850 1860 -900 1860 {lab=ua[5]}
C {lab_pin.sym} -900 1860 0 0 {name=l491 sig_type=std_logic lab=ua[5]}
N -850 1880 -900 1880 {lab=VDB}
C {lab_pin.sym} -900 1880 0 0 {name=l492 sig_type=std_logic lab=VDB}
N -850 1900 -900 1900 {lab=ua[3]}
C {lab_pin.sym} -900 1900 0 0 {name=l493 sig_type=std_logic lab=ua[3]}
N -850 1920 -900 1920 {lab=ua[4]}
C {lab_pin.sym} -900 1920 0 0 {name=l494 sig_type=std_logic lab=ua[4]}
N -850 1940 -900 1940 {lab=IB_SF}
C {lab_pin.sym} -900 1940 0 0 {name=l495 sig_type=std_logic lab=IB_SF}
N -850 1960 -900 1960 {lab=ui_in[0]}
C {lab_pin.sym} -900 1960 0 0 {name=l496 sig_type=std_logic lab=ui_in[0]}
N -850 1980 -900 1980 {lab=uio_in[6]}
C {lab_pin.sym} -900 1980 0 0 {name=l497 sig_type=std_logic lab=uio_in[6]}
N -850 2000 -900 2000 {lab=uio_in[7]}
C {lab_pin.sym} -900 2000 0 0 {name=l498 sig_type=std_logic lab=uio_in[7]}
N -850 2020 -900 2020 {lab=ui_in[1]}
C {lab_pin.sym} -900 2020 0 0 {name=l499 sig_type=std_logic lab=ui_in[1]}
N -850 2040 -900 2040 {lab=ui_in[2]}
C {lab_pin.sym} -900 2040 0 0 {name=l500 sig_type=std_logic lab=ui_in[2]}
N -850 2060 -900 2060 {lab=ui_in[3]}
C {lab_pin.sym} -900 2060 0 0 {name=l501 sig_type=std_logic lab=ui_in[3]}
N -850 2080 -900 2080 {lab=VGND}
C {lab_pin.sym} -900 2080 0 0 {name=l502 sig_type=std_logic lab=VGND}
N -550 1900 -500 1900 {lab=on_c4}
C {lab_pin.sym} -500 1900 0 1 {name=l503 sig_type=std_logic lab=on_c4}
N -550 1920 -500 1920 {lab=off_c4}
C {lab_pin.sym} -500 1920 0 1 {name=l504 sig_type=std_logic lab=off_c4}
N -550 1940 -500 1940 {lab=vlog_c4}
C {lab_pin.sym} -500 1940 0 1 {name=l505 sig_type=std_logic lab=vlog_c4}
N -550 1960 -500 1960 {lab=vsf_c4}
C {lab_pin.sym} -500 1960 0 1 {name=l506 sig_type=std_logic lab=vsf_c4}
N -550 1980 -500 1980 {lab=vdiff_c4}
C {lab_pin.sym} -500 1980 0 1 {name=l507 sig_type=std_logic lab=vdiff_c4}
N -550 2000 -500 2000 {lab=col_c4}
C {lab_pin.sym} -500 2000 0 1 {name=l508 sig_type=std_logic lab=col_c4}
C {emu_sink.sym} -250 1950 0 0 {name=xec4}
N -400 1910 -450 1910 {lab=pd_c4}
C {lab_pin.sym} -450 1910 0 0 {name=l509 sig_type=std_logic lab=pd_c4}
N -400 1930 -450 1930 {lab=emu_src}
C {lab_pin.sym} -450 1930 0 0 {name=l510 sig_type=std_logic lab=emu_src}
N -400 1950 -450 1950 {lab=ui_in[4]}
C {lab_pin.sym} -450 1950 0 0 {name=l511 sig_type=std_logic lab=ui_in[4]}
N -400 1970 -450 1970 {lab=ui_in[5]}
C {lab_pin.sym} -450 1970 0 0 {name=l512 sig_type=std_logic lab=ui_in[5]}
N -400 1990 -450 1990 {lab=VGND}
C {lab_pin.sym} -450 1990 0 0 {name=l513 sig_type=std_logic lab=VGND}
C {hs_pixel.sym} 200 1950 0 0 {name=xc5}
N 50 1820 0 1820 {lab=VDPWR}
C {lab_pin.sym} 0 1820 0 0 {name=l514 sig_type=std_logic lab=VDPWR}
N 50 1840 0 1840 {lab=pd_c5}
C {lab_pin.sym} 0 1840 0 0 {name=l515 sig_type=std_logic lab=pd_c5}
N 50 1860 0 1860 {lab=ua[5]}
C {lab_pin.sym} 0 1860 0 0 {name=l516 sig_type=std_logic lab=ua[5]}
N 50 1880 0 1880 {lab=VDB}
C {lab_pin.sym} 0 1880 0 0 {name=l517 sig_type=std_logic lab=VDB}
N 50 1900 0 1900 {lab=ua[3]}
C {lab_pin.sym} 0 1900 0 0 {name=l518 sig_type=std_logic lab=ua[3]}
N 50 1920 0 1920 {lab=ua[4]}
C {lab_pin.sym} 0 1920 0 0 {name=l519 sig_type=std_logic lab=ua[4]}
N 50 1940 0 1940 {lab=IB_SF}
C {lab_pin.sym} 0 1940 0 0 {name=l520 sig_type=std_logic lab=IB_SF}
N 50 1960 0 1960 {lab=ui_in[0]}
C {lab_pin.sym} 0 1960 0 0 {name=l521 sig_type=std_logic lab=ui_in[0]}
N 50 1980 0 1980 {lab=uio_in[6]}
C {lab_pin.sym} 0 1980 0 0 {name=l522 sig_type=std_logic lab=uio_in[6]}
N 50 2000 0 2000 {lab=uio_in[7]}
C {lab_pin.sym} 0 2000 0 0 {name=l523 sig_type=std_logic lab=uio_in[7]}
N 50 2020 0 2020 {lab=ui_in[1]}
C {lab_pin.sym} 0 2020 0 0 {name=l524 sig_type=std_logic lab=ui_in[1]}
N 50 2040 0 2040 {lab=ui_in[2]}
C {lab_pin.sym} 0 2040 0 0 {name=l525 sig_type=std_logic lab=ui_in[2]}
N 50 2060 0 2060 {lab=ui_in[3]}
C {lab_pin.sym} 0 2060 0 0 {name=l526 sig_type=std_logic lab=ui_in[3]}
N 50 2080 0 2080 {lab=VGND}
C {lab_pin.sym} 0 2080 0 0 {name=l527 sig_type=std_logic lab=VGND}
N 350 1900 400 1900 {lab=on_c5}
C {lab_pin.sym} 400 1900 0 1 {name=l528 sig_type=std_logic lab=on_c5}
N 350 1920 400 1920 {lab=off_c5}
C {lab_pin.sym} 400 1920 0 1 {name=l529 sig_type=std_logic lab=off_c5}
N 350 1940 400 1940 {lab=vlog_c5}
C {lab_pin.sym} 400 1940 0 1 {name=l530 sig_type=std_logic lab=vlog_c5}
N 350 1960 400 1960 {lab=vsf_c5}
C {lab_pin.sym} 400 1960 0 1 {name=l531 sig_type=std_logic lab=vsf_c5}
N 350 1980 400 1980 {lab=vdiff_c5}
C {lab_pin.sym} 400 1980 0 1 {name=l532 sig_type=std_logic lab=vdiff_c5}
N 350 2000 400 2000 {lab=col_c5}
C {lab_pin.sym} 400 2000 0 1 {name=l533 sig_type=std_logic lab=col_c5}
C {emu_sink.sym} 650 1950 0 0 {name=xec5}
N 500 1910 450 1910 {lab=pd_c5}
C {lab_pin.sym} 450 1910 0 0 {name=l534 sig_type=std_logic lab=pd_c5}
N 500 1930 450 1930 {lab=emu_src}
C {lab_pin.sym} 450 1930 0 0 {name=l535 sig_type=std_logic lab=emu_src}
N 500 1950 450 1950 {lab=ui_in[4]}
C {lab_pin.sym} 450 1950 0 0 {name=l536 sig_type=std_logic lab=ui_in[4]}
N 500 1970 450 1970 {lab=ui_in[5]}
C {lab_pin.sym} 450 1970 0 0 {name=l537 sig_type=std_logic lab=ui_in[5]}
N 500 1990 450 1990 {lab=VGND}
C {lab_pin.sym} 450 1990 0 0 {name=l538 sig_type=std_logic lab=VGND}
C {hs_pixel.sym} -1600 2200 0 0 {name=xc6}
N -1750 2070 -1800 2070 {lab=VDPWR}
C {lab_pin.sym} -1800 2070 0 0 {name=l539 sig_type=std_logic lab=VDPWR}
N -1750 2090 -1800 2090 {lab=pd_c6}
C {lab_pin.sym} -1800 2090 0 0 {name=l540 sig_type=std_logic lab=pd_c6}
N -1750 2110 -1800 2110 {lab=ua[5]}
C {lab_pin.sym} -1800 2110 0 0 {name=l541 sig_type=std_logic lab=ua[5]}
N -1750 2130 -1800 2130 {lab=VDB}
C {lab_pin.sym} -1800 2130 0 0 {name=l542 sig_type=std_logic lab=VDB}
N -1750 2150 -1800 2150 {lab=ua[3]}
C {lab_pin.sym} -1800 2150 0 0 {name=l543 sig_type=std_logic lab=ua[3]}
N -1750 2170 -1800 2170 {lab=ua[4]}
C {lab_pin.sym} -1800 2170 0 0 {name=l544 sig_type=std_logic lab=ua[4]}
N -1750 2190 -1800 2190 {lab=IB_SF}
C {lab_pin.sym} -1800 2190 0 0 {name=l545 sig_type=std_logic lab=IB_SF}
N -1750 2210 -1800 2210 {lab=ui_in[0]}
C {lab_pin.sym} -1800 2210 0 0 {name=l546 sig_type=std_logic lab=ui_in[0]}
N -1750 2230 -1800 2230 {lab=uio_in[6]}
C {lab_pin.sym} -1800 2230 0 0 {name=l547 sig_type=std_logic lab=uio_in[6]}
N -1750 2250 -1800 2250 {lab=uio_in[7]}
C {lab_pin.sym} -1800 2250 0 0 {name=l548 sig_type=std_logic lab=uio_in[7]}
N -1750 2270 -1800 2270 {lab=ui_in[1]}
C {lab_pin.sym} -1800 2270 0 0 {name=l549 sig_type=std_logic lab=ui_in[1]}
N -1750 2290 -1800 2290 {lab=ui_in[2]}
C {lab_pin.sym} -1800 2290 0 0 {name=l550 sig_type=std_logic lab=ui_in[2]}
N -1750 2310 -1800 2310 {lab=ui_in[3]}
C {lab_pin.sym} -1800 2310 0 0 {name=l551 sig_type=std_logic lab=ui_in[3]}
N -1750 2330 -1800 2330 {lab=VGND}
C {lab_pin.sym} -1800 2330 0 0 {name=l552 sig_type=std_logic lab=VGND}
N -1450 2150 -1400 2150 {lab=on_c6}
C {lab_pin.sym} -1400 2150 0 1 {name=l553 sig_type=std_logic lab=on_c6}
N -1450 2170 -1400 2170 {lab=off_c6}
C {lab_pin.sym} -1400 2170 0 1 {name=l554 sig_type=std_logic lab=off_c6}
N -1450 2190 -1400 2190 {lab=vlog_c6}
C {lab_pin.sym} -1400 2190 0 1 {name=l555 sig_type=std_logic lab=vlog_c6}
N -1450 2210 -1400 2210 {lab=vsf_c6}
C {lab_pin.sym} -1400 2210 0 1 {name=l556 sig_type=std_logic lab=vsf_c6}
N -1450 2230 -1400 2230 {lab=vdiff_c6}
C {lab_pin.sym} -1400 2230 0 1 {name=l557 sig_type=std_logic lab=vdiff_c6}
N -1450 2250 -1400 2250 {lab=col_c6}
C {lab_pin.sym} -1400 2250 0 1 {name=l558 sig_type=std_logic lab=col_c6}
C {emu_sink.sym} -1150 2200 0 0 {name=xec6}
N -1300 2160 -1350 2160 {lab=pd_c6}
C {lab_pin.sym} -1350 2160 0 0 {name=l559 sig_type=std_logic lab=pd_c6}
N -1300 2180 -1350 2180 {lab=emu_src}
C {lab_pin.sym} -1350 2180 0 0 {name=l560 sig_type=std_logic lab=emu_src}
N -1300 2200 -1350 2200 {lab=ui_in[4]}
C {lab_pin.sym} -1350 2200 0 0 {name=l561 sig_type=std_logic lab=ui_in[4]}
N -1300 2220 -1350 2220 {lab=ui_in[5]}
C {lab_pin.sym} -1350 2220 0 0 {name=l562 sig_type=std_logic lab=ui_in[5]}
N -1300 2240 -1350 2240 {lab=VGND}
C {lab_pin.sym} -1350 2240 0 0 {name=l563 sig_type=std_logic lab=VGND}
C {hs_pixel.sym} -700 2200 0 0 {name=xc7}
N -850 2070 -900 2070 {lab=VDPWR}
C {lab_pin.sym} -900 2070 0 0 {name=l564 sig_type=std_logic lab=VDPWR}
N -850 2090 -900 2090 {lab=pd_c7}
C {lab_pin.sym} -900 2090 0 0 {name=l565 sig_type=std_logic lab=pd_c7}
N -850 2110 -900 2110 {lab=ua[5]}
C {lab_pin.sym} -900 2110 0 0 {name=l566 sig_type=std_logic lab=ua[5]}
N -850 2130 -900 2130 {lab=VDB}
C {lab_pin.sym} -900 2130 0 0 {name=l567 sig_type=std_logic lab=VDB}
N -850 2150 -900 2150 {lab=ua[3]}
C {lab_pin.sym} -900 2150 0 0 {name=l568 sig_type=std_logic lab=ua[3]}
N -850 2170 -900 2170 {lab=ua[4]}
C {lab_pin.sym} -900 2170 0 0 {name=l569 sig_type=std_logic lab=ua[4]}
N -850 2190 -900 2190 {lab=IB_SF}
C {lab_pin.sym} -900 2190 0 0 {name=l570 sig_type=std_logic lab=IB_SF}
N -850 2210 -900 2210 {lab=ui_in[0]}
C {lab_pin.sym} -900 2210 0 0 {name=l571 sig_type=std_logic lab=ui_in[0]}
N -850 2230 -900 2230 {lab=uio_in[6]}
C {lab_pin.sym} -900 2230 0 0 {name=l572 sig_type=std_logic lab=uio_in[6]}
N -850 2250 -900 2250 {lab=uio_in[7]}
C {lab_pin.sym} -900 2250 0 0 {name=l573 sig_type=std_logic lab=uio_in[7]}
N -850 2270 -900 2270 {lab=ui_in[1]}
C {lab_pin.sym} -900 2270 0 0 {name=l574 sig_type=std_logic lab=ui_in[1]}
N -850 2290 -900 2290 {lab=ui_in[2]}
C {lab_pin.sym} -900 2290 0 0 {name=l575 sig_type=std_logic lab=ui_in[2]}
N -850 2310 -900 2310 {lab=ui_in[3]}
C {lab_pin.sym} -900 2310 0 0 {name=l576 sig_type=std_logic lab=ui_in[3]}
N -850 2330 -900 2330 {lab=VGND}
C {lab_pin.sym} -900 2330 0 0 {name=l577 sig_type=std_logic lab=VGND}
N -550 2150 -500 2150 {lab=on_c7}
C {lab_pin.sym} -500 2150 0 1 {name=l578 sig_type=std_logic lab=on_c7}
N -550 2170 -500 2170 {lab=off_c7}
C {lab_pin.sym} -500 2170 0 1 {name=l579 sig_type=std_logic lab=off_c7}
N -550 2190 -500 2190 {lab=vlog_c7}
C {lab_pin.sym} -500 2190 0 1 {name=l580 sig_type=std_logic lab=vlog_c7}
N -550 2210 -500 2210 {lab=vsf_c7}
C {lab_pin.sym} -500 2210 0 1 {name=l581 sig_type=std_logic lab=vsf_c7}
N -550 2230 -500 2230 {lab=vdiff_c7}
C {lab_pin.sym} -500 2230 0 1 {name=l582 sig_type=std_logic lab=vdiff_c7}
N -550 2250 -500 2250 {lab=col_c7}
C {lab_pin.sym} -500 2250 0 1 {name=l583 sig_type=std_logic lab=col_c7}
C {emu_sink.sym} -250 2200 0 0 {name=xec7}
N -400 2160 -450 2160 {lab=pd_c7}
C {lab_pin.sym} -450 2160 0 0 {name=l584 sig_type=std_logic lab=pd_c7}
N -400 2180 -450 2180 {lab=emu_src}
C {lab_pin.sym} -450 2180 0 0 {name=l585 sig_type=std_logic lab=emu_src}
N -400 2200 -450 2200 {lab=ui_in[4]}
C {lab_pin.sym} -450 2200 0 0 {name=l586 sig_type=std_logic lab=ui_in[4]}
N -400 2220 -450 2220 {lab=ui_in[5]}
C {lab_pin.sym} -450 2220 0 0 {name=l587 sig_type=std_logic lab=ui_in[5]}
N -400 2240 -450 2240 {lab=VGND}
C {lab_pin.sym} -450 2240 0 0 {name=l588 sig_type=std_logic lab=VGND}
C {hs_pixel.sym} 200 2200 0 0 {name=xc8}
N 50 2070 0 2070 {lab=VDPWR}
C {lab_pin.sym} 0 2070 0 0 {name=l589 sig_type=std_logic lab=VDPWR}
N 50 2090 0 2090 {lab=pd_c8}
C {lab_pin.sym} 0 2090 0 0 {name=l590 sig_type=std_logic lab=pd_c8}
N 50 2110 0 2110 {lab=ua[5]}
C {lab_pin.sym} 0 2110 0 0 {name=l591 sig_type=std_logic lab=ua[5]}
N 50 2130 0 2130 {lab=VDB}
C {lab_pin.sym} 0 2130 0 0 {name=l592 sig_type=std_logic lab=VDB}
N 50 2150 0 2150 {lab=ua[3]}
C {lab_pin.sym} 0 2150 0 0 {name=l593 sig_type=std_logic lab=ua[3]}
N 50 2170 0 2170 {lab=ua[4]}
C {lab_pin.sym} 0 2170 0 0 {name=l594 sig_type=std_logic lab=ua[4]}
N 50 2190 0 2190 {lab=IB_SF}
C {lab_pin.sym} 0 2190 0 0 {name=l595 sig_type=std_logic lab=IB_SF}
N 50 2210 0 2210 {lab=ui_in[0]}
C {lab_pin.sym} 0 2210 0 0 {name=l596 sig_type=std_logic lab=ui_in[0]}
N 50 2230 0 2230 {lab=uio_in[6]}
C {lab_pin.sym} 0 2230 0 0 {name=l597 sig_type=std_logic lab=uio_in[6]}
N 50 2250 0 2250 {lab=uio_in[7]}
C {lab_pin.sym} 0 2250 0 0 {name=l598 sig_type=std_logic lab=uio_in[7]}
N 50 2270 0 2270 {lab=ui_in[1]}
C {lab_pin.sym} 0 2270 0 0 {name=l599 sig_type=std_logic lab=ui_in[1]}
N 50 2290 0 2290 {lab=ui_in[2]}
C {lab_pin.sym} 0 2290 0 0 {name=l600 sig_type=std_logic lab=ui_in[2]}
N 50 2310 0 2310 {lab=ui_in[3]}
C {lab_pin.sym} 0 2310 0 0 {name=l601 sig_type=std_logic lab=ui_in[3]}
N 50 2330 0 2330 {lab=VGND}
C {lab_pin.sym} 0 2330 0 0 {name=l602 sig_type=std_logic lab=VGND}
N 350 2150 400 2150 {lab=on_c8}
C {lab_pin.sym} 400 2150 0 1 {name=l603 sig_type=std_logic lab=on_c8}
N 350 2170 400 2170 {lab=off_c8}
C {lab_pin.sym} 400 2170 0 1 {name=l604 sig_type=std_logic lab=off_c8}
N 350 2190 400 2190 {lab=vlog_c8}
C {lab_pin.sym} 400 2190 0 1 {name=l605 sig_type=std_logic lab=vlog_c8}
N 350 2210 400 2210 {lab=vsf_c8}
C {lab_pin.sym} 400 2210 0 1 {name=l606 sig_type=std_logic lab=vsf_c8}
N 350 2230 400 2230 {lab=vdiff_c8}
C {lab_pin.sym} 400 2230 0 1 {name=l607 sig_type=std_logic lab=vdiff_c8}
N 350 2250 400 2250 {lab=col_c8}
C {lab_pin.sym} 400 2250 0 1 {name=l608 sig_type=std_logic lab=col_c8}
C {emu_sink.sym} 650 2200 0 0 {name=xec8}
N 500 2160 450 2160 {lab=pd_c8}
C {lab_pin.sym} 450 2160 0 0 {name=l609 sig_type=std_logic lab=pd_c8}
N 500 2180 450 2180 {lab=emu_src}
C {lab_pin.sym} 450 2180 0 0 {name=l610 sig_type=std_logic lab=emu_src}
N 500 2200 450 2200 {lab=ui_in[4]}
C {lab_pin.sym} 450 2200 0 0 {name=l611 sig_type=std_logic lab=ui_in[4]}
N 500 2220 450 2220 {lab=ui_in[5]}
C {lab_pin.sym} 450 2220 0 0 {name=l612 sig_type=std_logic lab=ui_in[5]}
N 500 2240 450 2240 {lab=VGND}
C {lab_pin.sym} 450 2240 0 0 {name=l613 sig_type=std_logic lab=VGND}
T {array C: hs_pixel x 9 (3x3 lattice)} -1700 1540 0 0 0.4 0.4 {layer=4}
C {amux32.sym} 1800 350 0 0 {name=xmux}
N 1650 -30 1600 -30 {lab=VDPWR}
C {lab_pin.sym} 1600 -30 0 0 {name=l614 sig_type=std_logic lab=VDPWR}
N 1650 -10 1600 -10 {lab=vlog_a0}
C {lab_pin.sym} 1600 -10 0 0 {name=l615 sig_type=std_logic lab=vlog_a0}
N 1650 10 1600 10 {lab=vsf_a0}
C {lab_pin.sym} 1600 10 0 0 {name=l616 sig_type=std_logic lab=vsf_a0}
N 1650 30 1600 30 {lab=vdiff_a0}
C {lab_pin.sym} 1600 30 0 0 {name=l617 sig_type=std_logic lab=vdiff_a0}
N 1650 50 1600 50 {lab=col_a0}
C {lab_pin.sym} 1600 50 0 0 {name=l618 sig_type=std_logic lab=col_a0}
N 1650 70 1600 70 {lab=vlog_a1}
C {lab_pin.sym} 1600 70 0 0 {name=l619 sig_type=std_logic lab=vlog_a1}
N 1650 90 1600 90 {lab=vsf_a1}
C {lab_pin.sym} 1600 90 0 0 {name=l620 sig_type=std_logic lab=vsf_a1}
N 1650 110 1600 110 {lab=vdiff_a1}
C {lab_pin.sym} 1600 110 0 0 {name=l621 sig_type=std_logic lab=vdiff_a1}
N 1650 130 1600 130 {lab=col_a1}
C {lab_pin.sym} 1600 130 0 0 {name=l622 sig_type=std_logic lab=col_a1}
N 1650 150 1600 150 {lab=vlog_b0}
C {lab_pin.sym} 1600 150 0 0 {name=l623 sig_type=std_logic lab=vlog_b0}
N 1650 170 1600 170 {lab=vsf_b0}
C {lab_pin.sym} 1600 170 0 0 {name=l624 sig_type=std_logic lab=vsf_b0}
N 1650 190 1600 190 {lab=vdiff_b0}
C {lab_pin.sym} 1600 190 0 0 {name=l625 sig_type=std_logic lab=vdiff_b0}
N 1650 210 1600 210 {lab=VGND}
C {lab_pin.sym} 1600 210 0 0 {name=l626 sig_type=std_logic lab=VGND}
N 1650 230 1600 230 {lab=vlog_b1}
C {lab_pin.sym} 1600 230 0 0 {name=l627 sig_type=std_logic lab=vlog_b1}
N 1650 250 1600 250 {lab=vsf_b1}
C {lab_pin.sym} 1600 250 0 0 {name=l628 sig_type=std_logic lab=vsf_b1}
N 1650 270 1600 270 {lab=vdiff_b1}
C {lab_pin.sym} 1600 270 0 0 {name=l629 sig_type=std_logic lab=vdiff_b1}
N 1650 290 1600 290 {lab=VGND}
C {lab_pin.sym} 1600 290 0 0 {name=l630 sig_type=std_logic lab=VGND}
N 1650 310 1600 310 {lab=vlog_c0}
C {lab_pin.sym} 1600 310 0 0 {name=l631 sig_type=std_logic lab=vlog_c0}
N 1650 330 1600 330 {lab=vsf_c0}
C {lab_pin.sym} 1600 330 0 0 {name=l632 sig_type=std_logic lab=vsf_c0}
N 1650 350 1600 350 {lab=vdiff_c0}
C {lab_pin.sym} 1600 350 0 0 {name=l633 sig_type=std_logic lab=vdiff_c0}
N 1650 370 1600 370 {lab=col_c0}
C {lab_pin.sym} 1600 370 0 0 {name=l634 sig_type=std_logic lab=col_c0}
N 1650 390 1600 390 {lab=vlog_c1}
C {lab_pin.sym} 1600 390 0 0 {name=l635 sig_type=std_logic lab=vlog_c1}
N 1650 410 1600 410 {lab=vsf_c1}
C {lab_pin.sym} 1600 410 0 0 {name=l636 sig_type=std_logic lab=vsf_c1}
N 1650 430 1600 430 {lab=vdiff_c1}
C {lab_pin.sym} 1600 430 0 0 {name=l637 sig_type=std_logic lab=vdiff_c1}
N 1650 450 1600 450 {lab=col_c1}
C {lab_pin.sym} 1600 450 0 0 {name=l638 sig_type=std_logic lab=col_c1}
N 1650 470 1600 470 {lab=VGND}
C {lab_pin.sym} 1600 470 0 0 {name=l639 sig_type=std_logic lab=VGND}
N 1650 490 1600 490 {lab=VGND}
C {lab_pin.sym} 1600 490 0 0 {name=l640 sig_type=std_logic lab=VGND}
N 1650 510 1600 510 {lab=VGND}
C {lab_pin.sym} 1600 510 0 0 {name=l641 sig_type=std_logic lab=VGND}
N 1650 530 1600 530 {lab=VGND}
C {lab_pin.sym} 1600 530 0 0 {name=l642 sig_type=std_logic lab=VGND}
N 1650 550 1600 550 {lab=VGND}
C {lab_pin.sym} 1600 550 0 0 {name=l643 sig_type=std_logic lab=VGND}
N 1650 570 1600 570 {lab=VGND}
C {lab_pin.sym} 1600 570 0 0 {name=l644 sig_type=std_logic lab=VGND}
N 1650 590 1600 590 {lab=VGND}
C {lab_pin.sym} 1600 590 0 0 {name=l645 sig_type=std_logic lab=VGND}
N 1650 610 1600 610 {lab=VGND}
C {lab_pin.sym} 1600 610 0 0 {name=l646 sig_type=std_logic lab=VGND}
N 1650 630 1600 630 {lab=ui_in[6]}
C {lab_pin.sym} 1600 630 0 0 {name=l647 sig_type=std_logic lab=ui_in[6]}
N 1650 650 1600 650 {lab=ui_in[7]}
C {lab_pin.sym} 1600 650 0 0 {name=l648 sig_type=std_logic lab=ui_in[7]}
N 1650 670 1600 670 {lab=uio_in[0]}
C {lab_pin.sym} 1600 670 0 0 {name=l649 sig_type=std_logic lab=uio_in[0]}
N 1650 690 1600 690 {lab=uio_in[1]}
C {lab_pin.sym} 1600 690 0 0 {name=l650 sig_type=std_logic lab=uio_in[1]}
N 1650 710 1600 710 {lab=uio_in[2]}
C {lab_pin.sym} 1600 710 0 0 {name=l651 sig_type=std_logic lab=uio_in[2]}
N 1650 730 1600 730 {lab=VGND}
C {lab_pin.sym} 1600 730 0 0 {name=l652 sig_type=std_logic lab=VGND}
N 1950 350 2000 350 {lab=amon_i}
C {lab_pin.sym} 2000 350 0 1 {name=l653 sig_type=std_logic lab=amon_i}
C {obuf.sym} 1800 1050 0 0 {name=xbuf}
N 1650 1020 1600 1020 {lab=VDPWR}
C {lab_pin.sym} 1600 1020 0 0 {name=l654 sig_type=std_logic lab=VDPWR}
N 1650 1040 1600 1040 {lab=amon_i}
C {lab_pin.sym} 1600 1040 0 0 {name=l655 sig_type=std_logic lab=amon_i}
N 1650 1060 1600 1060 {lab=IB_BUF}
C {lab_pin.sym} 1600 1060 0 0 {name=l656 sig_type=std_logic lab=IB_BUF}
N 1650 1080 1600 1080 {lab=VGND}
C {lab_pin.sym} 1600 1080 0 0 {name=l657 sig_type=std_logic lab=VGND}
N 1950 1050 2000 1050 {lab=ua[1]}
C {lab_pin.sym} 2000 1050 0 1 {name=l658 sig_type=std_logic lab=ua[1]}
C {osel8.sym} 1800 1700 0 0 {name=xsel}
N 1650 1100 1600 1100 {lab=VDPWR}
C {lab_pin.sym} 1600 1100 0 0 {name=l659 sig_type=std_logic lab=VDPWR}
N 1650 1120 1600 1120 {lab=on_a0}
C {lab_pin.sym} 1600 1120 0 0 {name=l660 sig_type=std_logic lab=on_a0}
N 1650 1140 1600 1140 {lab=off_a0}
C {lab_pin.sym} 1600 1140 0 0 {name=l661 sig_type=std_logic lab=off_a0}
N 1650 1160 1600 1160 {lab=on_a1}
C {lab_pin.sym} 1600 1160 0 0 {name=l662 sig_type=std_logic lab=on_a1}
N 1650 1180 1600 1180 {lab=off_a1}
C {lab_pin.sym} 1600 1180 0 0 {name=l663 sig_type=std_logic lab=off_a1}
N 1650 1200 1600 1200 {lab=on_a2}
C {lab_pin.sym} 1600 1200 0 0 {name=l664 sig_type=std_logic lab=on_a2}
N 1650 1220 1600 1220 {lab=off_a2}
C {lab_pin.sym} 1600 1220 0 0 {name=l665 sig_type=std_logic lab=off_a2}
N 1650 1240 1600 1240 {lab=on_a3}
C {lab_pin.sym} 1600 1240 0 0 {name=l666 sig_type=std_logic lab=on_a3}
N 1650 1260 1600 1260 {lab=off_a3}
C {lab_pin.sym} 1600 1260 0 0 {name=l667 sig_type=std_logic lab=off_a3}
N 1650 1280 1600 1280 {lab=on_a4}
C {lab_pin.sym} 1600 1280 0 0 {name=l668 sig_type=std_logic lab=on_a4}
N 1650 1300 1600 1300 {lab=off_a4}
C {lab_pin.sym} 1600 1300 0 0 {name=l669 sig_type=std_logic lab=off_a4}
N 1650 1320 1600 1320 {lab=on_a5}
C {lab_pin.sym} 1600 1320 0 0 {name=l670 sig_type=std_logic lab=on_a5}
N 1650 1340 1600 1340 {lab=off_a5}
C {lab_pin.sym} 1600 1340 0 0 {name=l671 sig_type=std_logic lab=off_a5}
N 1650 1360 1600 1360 {lab=on_a6}
C {lab_pin.sym} 1600 1360 0 0 {name=l672 sig_type=std_logic lab=on_a6}
N 1650 1380 1600 1380 {lab=off_a6}
C {lab_pin.sym} 1600 1380 0 0 {name=l673 sig_type=std_logic lab=off_a6}
N 1650 1400 1600 1400 {lab=on_a7}
C {lab_pin.sym} 1600 1400 0 0 {name=l674 sig_type=std_logic lab=on_a7}
N 1650 1420 1600 1420 {lab=off_a7}
C {lab_pin.sym} 1600 1420 0 0 {name=l675 sig_type=std_logic lab=off_a7}
N 1650 1440 1600 1440 {lab=on_a8}
C {lab_pin.sym} 1600 1440 0 0 {name=l676 sig_type=std_logic lab=on_a8}
N 1650 1460 1600 1460 {lab=off_a8}
C {lab_pin.sym} 1600 1460 0 0 {name=l677 sig_type=std_logic lab=off_a8}
N 1650 1480 1600 1480 {lab=on_b0}
C {lab_pin.sym} 1600 1480 0 0 {name=l678 sig_type=std_logic lab=on_b0}
N 1650 1500 1600 1500 {lab=off_b0}
C {lab_pin.sym} 1600 1500 0 0 {name=l679 sig_type=std_logic lab=off_b0}
N 1650 1520 1600 1520 {lab=on_b1}
C {lab_pin.sym} 1600 1520 0 0 {name=l680 sig_type=std_logic lab=on_b1}
N 1650 1540 1600 1540 {lab=off_b1}
C {lab_pin.sym} 1600 1540 0 0 {name=l681 sig_type=std_logic lab=off_b1}
N 1650 1560 1600 1560 {lab=on_b2}
C {lab_pin.sym} 1600 1560 0 0 {name=l682 sig_type=std_logic lab=on_b2}
N 1650 1580 1600 1580 {lab=off_b2}
C {lab_pin.sym} 1600 1580 0 0 {name=l683 sig_type=std_logic lab=off_b2}
N 1650 1600 1600 1600 {lab=on_b3}
C {lab_pin.sym} 1600 1600 0 0 {name=l684 sig_type=std_logic lab=on_b3}
N 1650 1620 1600 1620 {lab=off_b3}
C {lab_pin.sym} 1600 1620 0 0 {name=l685 sig_type=std_logic lab=off_b3}
N 1650 1640 1600 1640 {lab=on_b4}
C {lab_pin.sym} 1600 1640 0 0 {name=l686 sig_type=std_logic lab=on_b4}
N 1650 1660 1600 1660 {lab=off_b4}
C {lab_pin.sym} 1600 1660 0 0 {name=l687 sig_type=std_logic lab=off_b4}
N 1650 1680 1600 1680 {lab=on_b5}
C {lab_pin.sym} 1600 1680 0 0 {name=l688 sig_type=std_logic lab=on_b5}
N 1650 1700 1600 1700 {lab=off_b5}
C {lab_pin.sym} 1600 1700 0 0 {name=l689 sig_type=std_logic lab=off_b5}
N 1650 1720 1600 1720 {lab=on_b6}
C {lab_pin.sym} 1600 1720 0 0 {name=l690 sig_type=std_logic lab=on_b6}
N 1650 1740 1600 1740 {lab=off_b6}
C {lab_pin.sym} 1600 1740 0 0 {name=l691 sig_type=std_logic lab=off_b6}
N 1650 1760 1600 1760 {lab=on_b7}
C {lab_pin.sym} 1600 1760 0 0 {name=l692 sig_type=std_logic lab=on_b7}
N 1650 1780 1600 1780 {lab=off_b7}
C {lab_pin.sym} 1600 1780 0 0 {name=l693 sig_type=std_logic lab=off_b7}
N 1650 1800 1600 1800 {lab=on_b8}
C {lab_pin.sym} 1600 1800 0 0 {name=l694 sig_type=std_logic lab=on_b8}
N 1650 1820 1600 1820 {lab=off_b8}
C {lab_pin.sym} 1600 1820 0 0 {name=l695 sig_type=std_logic lab=off_b8}
N 1650 1840 1600 1840 {lab=on_c0}
C {lab_pin.sym} 1600 1840 0 0 {name=l696 sig_type=std_logic lab=on_c0}
N 1650 1860 1600 1860 {lab=off_c0}
C {lab_pin.sym} 1600 1860 0 0 {name=l697 sig_type=std_logic lab=off_c0}
N 1650 1880 1600 1880 {lab=on_c1}
C {lab_pin.sym} 1600 1880 0 0 {name=l698 sig_type=std_logic lab=on_c1}
N 1650 1900 1600 1900 {lab=off_c1}
C {lab_pin.sym} 1600 1900 0 0 {name=l699 sig_type=std_logic lab=off_c1}
N 1650 1920 1600 1920 {lab=on_c2}
C {lab_pin.sym} 1600 1920 0 0 {name=l700 sig_type=std_logic lab=on_c2}
N 1650 1940 1600 1940 {lab=off_c2}
C {lab_pin.sym} 1600 1940 0 0 {name=l701 sig_type=std_logic lab=off_c2}
N 1650 1960 1600 1960 {lab=on_c3}
C {lab_pin.sym} 1600 1960 0 0 {name=l702 sig_type=std_logic lab=on_c3}
N 1650 1980 1600 1980 {lab=off_c3}
C {lab_pin.sym} 1600 1980 0 0 {name=l703 sig_type=std_logic lab=off_c3}
N 1650 2000 1600 2000 {lab=on_c4}
C {lab_pin.sym} 1600 2000 0 0 {name=l704 sig_type=std_logic lab=on_c4}
N 1650 2020 1600 2020 {lab=off_c4}
C {lab_pin.sym} 1600 2020 0 0 {name=l705 sig_type=std_logic lab=off_c4}
N 1650 2040 1600 2040 {lab=on_c5}
C {lab_pin.sym} 1600 2040 0 0 {name=l706 sig_type=std_logic lab=on_c5}
N 1650 2060 1600 2060 {lab=off_c5}
C {lab_pin.sym} 1600 2060 0 0 {name=l707 sig_type=std_logic lab=off_c5}
N 1650 2080 1600 2080 {lab=on_c6}
C {lab_pin.sym} 1600 2080 0 0 {name=l708 sig_type=std_logic lab=on_c6}
N 1650 2100 1600 2100 {lab=off_c6}
C {lab_pin.sym} 1600 2100 0 0 {name=l709 sig_type=std_logic lab=off_c6}
N 1650 2120 1600 2120 {lab=on_c7}
C {lab_pin.sym} 1600 2120 0 0 {name=l710 sig_type=std_logic lab=on_c7}
N 1650 2140 1600 2140 {lab=off_c7}
C {lab_pin.sym} 1600 2140 0 0 {name=l711 sig_type=std_logic lab=off_c7}
N 1650 2160 1600 2160 {lab=on_c8}
C {lab_pin.sym} 1600 2160 0 0 {name=l712 sig_type=std_logic lab=on_c8}
N 1650 2180 1600 2180 {lab=off_c8}
C {lab_pin.sym} 1600 2180 0 0 {name=l713 sig_type=std_logic lab=off_c8}
N 1650 2200 1600 2200 {lab=VGND}
C {lab_pin.sym} 1600 2200 0 0 {name=l714 sig_type=std_logic lab=VGND}
N 1650 2220 1600 2220 {lab=VGND}
C {lab_pin.sym} 1600 2220 0 0 {name=l715 sig_type=std_logic lab=VGND}
N 1650 2240 1600 2240 {lab=uio_in[3]}
C {lab_pin.sym} 1600 2240 0 0 {name=l716 sig_type=std_logic lab=uio_in[3]}
N 1650 2260 1600 2260 {lab=uio_in[4]}
C {lab_pin.sym} 1600 2260 0 0 {name=l717 sig_type=std_logic lab=uio_in[4]}
N 1650 2280 1600 2280 {lab=uio_in[5]}
C {lab_pin.sym} 1600 2280 0 0 {name=l718 sig_type=std_logic lab=uio_in[5]}
N 1650 2300 1600 2300 {lab=VGND}
C {lab_pin.sym} 1600 2300 0 0 {name=l719 sig_type=std_logic lab=VGND}
N 1950 1630 2000 1630 {lab=uo_out[0]}
C {lab_pin.sym} 2000 1630 0 1 {name=l720 sig_type=std_logic lab=uo_out[0]}
N 1950 1650 2000 1650 {lab=uo_out[1]}
C {lab_pin.sym} 2000 1650 0 1 {name=l721 sig_type=std_logic lab=uo_out[1]}
N 1950 1670 2000 1670 {lab=uo_out[2]}
C {lab_pin.sym} 2000 1670 0 1 {name=l722 sig_type=std_logic lab=uo_out[2]}
N 1950 1690 2000 1690 {lab=uo_out[3]}
C {lab_pin.sym} 2000 1690 0 1 {name=l723 sig_type=std_logic lab=uo_out[3]}
N 1950 1710 2000 1710 {lab=uo_out[4]}
C {lab_pin.sym} 2000 1710 0 1 {name=l724 sig_type=std_logic lab=uo_out[4]}
N 1950 1730 2000 1730 {lab=uo_out[5]}
C {lab_pin.sym} 2000 1730 0 1 {name=l725 sig_type=std_logic lab=uo_out[5]}
N 1950 1750 2000 1750 {lab=uo_out[6]}
C {lab_pin.sym} 2000 1750 0 1 {name=l726 sig_type=std_logic lab=uo_out[6]}
N 1950 1770 2000 1770 {lab=uo_out[7]}
C {lab_pin.sym} 2000 1770 0 1 {name=l727 sig_type=std_logic lab=uo_out[7]}
C {tielo.sym} 2700 -200 0 0 {name=xt_uio_out0}
N 2550 -210 2500 -210 {lab=VDPWR}
C {lab_pin.sym} 2500 -210 0 0 {name=l728 sig_type=std_logic lab=VDPWR}
N 2550 -190 2500 -190 {lab=VGND}
C {lab_pin.sym} 2500 -190 0 0 {name=l729 sig_type=std_logic lab=VGND}
N 2850 -200 2900 -200 {lab=uio_out[0]}
C {lab_pin.sym} 2900 -200 0 1 {name=l730 sig_type=std_logic lab=uio_out[0]}
C {tielo.sym} 2700 -70 0 0 {name=xt_uio_out1}
N 2550 -80 2500 -80 {lab=VDPWR}
C {lab_pin.sym} 2500 -80 0 0 {name=l731 sig_type=std_logic lab=VDPWR}
N 2550 -60 2500 -60 {lab=VGND}
C {lab_pin.sym} 2500 -60 0 0 {name=l732 sig_type=std_logic lab=VGND}
N 2850 -70 2900 -70 {lab=uio_out[1]}
C {lab_pin.sym} 2900 -70 0 1 {name=l733 sig_type=std_logic lab=uio_out[1]}
C {tielo.sym} 2700 60 0 0 {name=xt_uio_out2}
N 2550 50 2500 50 {lab=VDPWR}
C {lab_pin.sym} 2500 50 0 0 {name=l734 sig_type=std_logic lab=VDPWR}
N 2550 70 2500 70 {lab=VGND}
C {lab_pin.sym} 2500 70 0 0 {name=l735 sig_type=std_logic lab=VGND}
N 2850 60 2900 60 {lab=uio_out[2]}
C {lab_pin.sym} 2900 60 0 1 {name=l736 sig_type=std_logic lab=uio_out[2]}
C {tielo.sym} 2700 190 0 0 {name=xt_uio_out3}
N 2550 180 2500 180 {lab=VDPWR}
C {lab_pin.sym} 2500 180 0 0 {name=l737 sig_type=std_logic lab=VDPWR}
N 2550 200 2500 200 {lab=VGND}
C {lab_pin.sym} 2500 200 0 0 {name=l738 sig_type=std_logic lab=VGND}
N 2850 190 2900 190 {lab=uio_out[3]}
C {lab_pin.sym} 2900 190 0 1 {name=l739 sig_type=std_logic lab=uio_out[3]}
C {tielo.sym} 2700 320 0 0 {name=xt_uio_out4}
N 2550 310 2500 310 {lab=VDPWR}
C {lab_pin.sym} 2500 310 0 0 {name=l740 sig_type=std_logic lab=VDPWR}
N 2550 330 2500 330 {lab=VGND}
C {lab_pin.sym} 2500 330 0 0 {name=l741 sig_type=std_logic lab=VGND}
N 2850 320 2900 320 {lab=uio_out[4]}
C {lab_pin.sym} 2900 320 0 1 {name=l742 sig_type=std_logic lab=uio_out[4]}
C {tielo.sym} 2700 450 0 0 {name=xt_uio_out5}
N 2550 440 2500 440 {lab=VDPWR}
C {lab_pin.sym} 2500 440 0 0 {name=l743 sig_type=std_logic lab=VDPWR}
N 2550 460 2500 460 {lab=VGND}
C {lab_pin.sym} 2500 460 0 0 {name=l744 sig_type=std_logic lab=VGND}
N 2850 450 2900 450 {lab=uio_out[5]}
C {lab_pin.sym} 2900 450 0 1 {name=l745 sig_type=std_logic lab=uio_out[5]}
C {tielo.sym} 2700 580 0 0 {name=xt_uio_out6}
N 2550 570 2500 570 {lab=VDPWR}
C {lab_pin.sym} 2500 570 0 0 {name=l746 sig_type=std_logic lab=VDPWR}
N 2550 590 2500 590 {lab=VGND}
C {lab_pin.sym} 2500 590 0 0 {name=l747 sig_type=std_logic lab=VGND}
N 2850 580 2900 580 {lab=uio_out[6]}
C {lab_pin.sym} 2900 580 0 1 {name=l748 sig_type=std_logic lab=uio_out[6]}
C {tielo.sym} 2700 710 0 0 {name=xt_uio_out7}
N 2550 700 2500 700 {lab=VDPWR}
C {lab_pin.sym} 2500 700 0 0 {name=l749 sig_type=std_logic lab=VDPWR}
N 2550 720 2500 720 {lab=VGND}
C {lab_pin.sym} 2500 720 0 0 {name=l750 sig_type=std_logic lab=VGND}
N 2850 710 2900 710 {lab=uio_out[7]}
C {lab_pin.sym} 2900 710 0 1 {name=l751 sig_type=std_logic lab=uio_out[7]}
C {tielo.sym} 3250 -200 0 0 {name=xt_uio_oe0}
N 3100 -210 3050 -210 {lab=VDPWR}
C {lab_pin.sym} 3050 -210 0 0 {name=l752 sig_type=std_logic lab=VDPWR}
N 3100 -190 3050 -190 {lab=VGND}
C {lab_pin.sym} 3050 -190 0 0 {name=l753 sig_type=std_logic lab=VGND}
N 3400 -200 3450 -200 {lab=uio_oe[0]}
C {lab_pin.sym} 3450 -200 0 1 {name=l754 sig_type=std_logic lab=uio_oe[0]}
C {tielo.sym} 3250 -70 0 0 {name=xt_uio_oe1}
N 3100 -80 3050 -80 {lab=VDPWR}
C {lab_pin.sym} 3050 -80 0 0 {name=l755 sig_type=std_logic lab=VDPWR}
N 3100 -60 3050 -60 {lab=VGND}
C {lab_pin.sym} 3050 -60 0 0 {name=l756 sig_type=std_logic lab=VGND}
N 3400 -70 3450 -70 {lab=uio_oe[1]}
C {lab_pin.sym} 3450 -70 0 1 {name=l757 sig_type=std_logic lab=uio_oe[1]}
C {tielo.sym} 3250 60 0 0 {name=xt_uio_oe2}
N 3100 50 3050 50 {lab=VDPWR}
C {lab_pin.sym} 3050 50 0 0 {name=l758 sig_type=std_logic lab=VDPWR}
N 3100 70 3050 70 {lab=VGND}
C {lab_pin.sym} 3050 70 0 0 {name=l759 sig_type=std_logic lab=VGND}
N 3400 60 3450 60 {lab=uio_oe[2]}
C {lab_pin.sym} 3450 60 0 1 {name=l760 sig_type=std_logic lab=uio_oe[2]}
C {tielo.sym} 3250 190 0 0 {name=xt_uio_oe3}
N 3100 180 3050 180 {lab=VDPWR}
C {lab_pin.sym} 3050 180 0 0 {name=l761 sig_type=std_logic lab=VDPWR}
N 3100 200 3050 200 {lab=VGND}
C {lab_pin.sym} 3050 200 0 0 {name=l762 sig_type=std_logic lab=VGND}
N 3400 190 3450 190 {lab=uio_oe[3]}
C {lab_pin.sym} 3450 190 0 1 {name=l763 sig_type=std_logic lab=uio_oe[3]}
C {tielo.sym} 3250 320 0 0 {name=xt_uio_oe4}
N 3100 310 3050 310 {lab=VDPWR}
C {lab_pin.sym} 3050 310 0 0 {name=l764 sig_type=std_logic lab=VDPWR}
N 3100 330 3050 330 {lab=VGND}
C {lab_pin.sym} 3050 330 0 0 {name=l765 sig_type=std_logic lab=VGND}
N 3400 320 3450 320 {lab=uio_oe[4]}
C {lab_pin.sym} 3450 320 0 1 {name=l766 sig_type=std_logic lab=uio_oe[4]}
C {tielo.sym} 3250 450 0 0 {name=xt_uio_oe5}
N 3100 440 3050 440 {lab=VDPWR}
C {lab_pin.sym} 3050 440 0 0 {name=l767 sig_type=std_logic lab=VDPWR}
N 3100 460 3050 460 {lab=VGND}
C {lab_pin.sym} 3050 460 0 0 {name=l768 sig_type=std_logic lab=VGND}
N 3400 450 3450 450 {lab=uio_oe[5]}
C {lab_pin.sym} 3450 450 0 1 {name=l769 sig_type=std_logic lab=uio_oe[5]}
C {tielo.sym} 3250 580 0 0 {name=xt_uio_oe6}
N 3100 570 3050 570 {lab=VDPWR}
C {lab_pin.sym} 3050 570 0 0 {name=l770 sig_type=std_logic lab=VDPWR}
N 3100 590 3050 590 {lab=VGND}
C {lab_pin.sym} 3050 590 0 0 {name=l771 sig_type=std_logic lab=VGND}
N 3400 580 3450 580 {lab=uio_oe[6]}
C {lab_pin.sym} 3450 580 0 1 {name=l772 sig_type=std_logic lab=uio_oe[6]}
C {tielo.sym} 3250 710 0 0 {name=xt_uio_oe7}
N 3100 700 3050 700 {lab=VDPWR}
C {lab_pin.sym} 3050 700 0 0 {name=l773 sig_type=std_logic lab=VDPWR}
N 3100 720 3050 720 {lab=VGND}
C {lab_pin.sym} 3050 720 0 0 {name=l774 sig_type=std_logic lab=VGND}
N 3400 710 3450 710 {lab=uio_oe[7]}
C {lab_pin.sym} 3450 710 0 1 {name=l775 sig_type=std_logic lab=uio_oe[7]}
N 3850 -200 3890 -200 {lab=ena}
C {lab_pin.sym} 3850 -200 0 0 {name=l776 sig_type=std_logic lab=ena}
C {noconn.sym} 3890 -200 0 0 {name=nc0}
N 3850 -140 3890 -140 {lab=clk}
C {lab_pin.sym} 3850 -140 0 0 {name=l777 sig_type=std_logic lab=clk}
C {noconn.sym} 3890 -140 0 0 {name=nc1}
N 3850 -80 3890 -80 {lab=rst_n}
C {lab_pin.sym} 3850 -80 0 0 {name=l778 sig_type=std_logic lab=rst_n}
C {noconn.sym} 3890 -80 0 0 {name=nc2}
N 3850 -20 3890 -20 {lab=ua[6]}
C {lab_pin.sym} 3850 -20 0 0 {name=l779 sig_type=std_logic lab=ua[6]}
C {noconn.sym} 3890 -20 0 0 {name=nc3}
N 3850 40 3890 40 {lab=ua[7]}
C {lab_pin.sym} 3850 40 0 0 {name=l780 sig_type=std_logic lab=ua[7]}
C {noconn.sym} 3890 40 0 0 {name=nc4}
C {iopin.sym} -3400 -300 0 0 {name=p_VDPWR lab=VDPWR}
N -3400 -300 -3370 -300 {lab=VDPWR}
C {lab_pin.sym} -3370 -300 0 1 {name=l781 sig_type=std_logic lab=VDPWR}
C {iopin.sym} -3400 -260 0 0 {name=p_VGND lab=VGND}
N -3400 -260 -3370 -260 {lab=VGND}
C {lab_pin.sym} -3370 -260 0 1 {name=l782 sig_type=std_logic lab=VGND}
C {ipin.sym} -3400 -220 0 0 {name=p_ui_in[7:0] lab=ui_in[7:0]}
N -3400 -220 -3370 -220 {lab=ui_in[7:0]}
C {lab_pin.sym} -3370 -220 0 1 {name=l783 sig_type=std_logic lab=ui_in[7:0]}
C {ipin.sym} -3400 -180 0 0 {name=p_uio_in[7:0] lab=uio_in[7:0]}
N -3400 -180 -3370 -180 {lab=uio_in[7:0]}
C {lab_pin.sym} -3370 -180 0 1 {name=l784 sig_type=std_logic lab=uio_in[7:0]}
C {ipin.sym} -3400 -140 0 0 {name=p_ena lab=ena}
N -3400 -140 -3370 -140 {lab=ena}
C {lab_pin.sym} -3370 -140 0 1 {name=l785 sig_type=std_logic lab=ena}
C {ipin.sym} -3400 -100 0 0 {name=p_clk lab=clk}
N -3400 -100 -3370 -100 {lab=clk}
C {lab_pin.sym} -3370 -100 0 1 {name=l786 sig_type=std_logic lab=clk}
C {ipin.sym} -3400 -60 0 0 {name=p_rst_n lab=rst_n}
N -3400 -60 -3370 -60 {lab=rst_n}
C {lab_pin.sym} -3370 -60 0 1 {name=l787 sig_type=std_logic lab=rst_n}
C {opin.sym} 4500 -300 0 0 {name=p_uo_out[7:0] lab=uo_out[7:0]}
N 4470 -300 4500 -300 {lab=uo_out[7:0]}
C {lab_pin.sym} 4470 -300 0 0 {name=l788 sig_type=std_logic lab=uo_out[7:0]}
C {opin.sym} 4500 -260 0 0 {name=p_uio_out[7:0] lab=uio_out[7:0]}
N 4470 -260 4500 -260 {lab=uio_out[7:0]}
C {lab_pin.sym} 4470 -260 0 0 {name=l789 sig_type=std_logic lab=uio_out[7:0]}
C {opin.sym} 4500 -220 0 0 {name=p_uio_oe[7:0] lab=uio_oe[7:0]}
N 4470 -220 4500 -220 {lab=uio_oe[7:0]}
C {lab_pin.sym} 4470 -220 0 0 {name=l790 sig_type=std_logic lab=uio_oe[7:0]}
C {iopin.sym} 4500 -180 0 0 {name=p_ua[7:0] lab=ua[7:0]}
N 4470 -180 4500 -180 {lab=ua[7:0]}
C {lab_pin.sym} 4470 -180 0 0 {name=l791 sig_type=std_logic lab=ua[7:0]}
