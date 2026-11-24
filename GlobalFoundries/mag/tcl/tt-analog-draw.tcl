# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2024-2026 Tiny Tapeout LTD -- Author: Uri Shaked
# GF180 (gf180mcuD) analog project init, from tt-support-tools tech/gf180mcuD/def/analog/magic_init_project.tcl,
# parameterised like the magic_challenge version:  magic ... tcl/tt-analog-draw.tcl <template.def> <top_cell>
set TOP_LEVEL_CELL [lindex $argv $argc-1]
set TEMPLATE_FILE  [lindex $argv $argc-2]
set POWER_STRIPE_WIDTH 2um                 ;# The minimum width is 0.8um

# Power stripes: NET name, x position. Add more stripes per net as needed.
set POWER_STRIPES {
    VDPWR 1um
    VGND  4um
}
if {[string first "pgvaa" $TEMPLATE_FILE] > 0} {
    puts "pgvaa template in use: adding VAPWR stripe"
    lappend POWER_STRIPES VAPWR 7um
}

def read $TEMPLATE_FILE
cellname rename tt_um_template $TOP_LEVEL_CELL

proc draw_power_stripe {name x} {
    global POWER_STRIPE_WIDTH
    box $x 5um $x 320.36um
    box width $POWER_STRIPE_WIDTH
    paint metal4
    label $name FreeSans 0.25u -metal4
    port make
    port use [expr {$name eq "VGND" ? "ground" : "power"}]
    port class bidirectional
    port connections n s e w
}
foreach {name x} $POWER_STRIPES {
    puts "Drawing power stripe $name at $x"
    draw_power_stripe $name $x
}
save ${TOP_LEVEL_CELL}.mag
quit -noprompt
