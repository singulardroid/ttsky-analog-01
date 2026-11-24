# netgen LVS: layout (extracted by Magic) vs. schematic (xschem "LVS netlist" of the top schematic)
set layout [readnet spice $project.lvs.spice]
set source [readnet spice /dev/null]
# top level black-box verilog (pin list of the tile)
readnet verilog ../../src/project.v $source
# the analog circuit: xschem -> Simulation -> LVS netlist -> Netlist, written to ../xschem/simulation/
readnet spice ../xschem/simulation/$project.spice $source
set setup $::env(NETGEN_SETUP)
lvs "$layout $project" "$source $project" $setup lvs.report -blackbox
