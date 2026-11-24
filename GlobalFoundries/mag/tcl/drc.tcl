# batch DRC of one cell with everything below it; prints every violation with its box (internal units, 0.005 um)
set project [lindex $argv $argc-1]
load $project.mag
select top cell
expand
drc euclidean on
drc style drc(full)
drc check
drc catchup
set drcresult [drc listall why]
set n 0
foreach {why boxes} $drcresult { puts "RULE: $why"; foreach b $boxes { puts "  $b"; incr n } }
puts "DRC errors: $n"
quit -noprompt
