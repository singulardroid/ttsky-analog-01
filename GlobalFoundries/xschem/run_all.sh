#!/bin/bash
# Netlist every testbench with xschem (batch) and run it in ngspice.
# Usage (IIC-OSIC-TOOLS, after `sak-pdk gf180mcuD`):  ./run_all.sh [tb_name ...]
cd "$(dirname "$0")"
mkdir -p simulation logs
TBS=${@:-tb_photo_emul tb_sf_buf tb_logpr tb_diffamp tb_cmp_onoff tb_obuf tb_davis_px tb_tt_um_singulardroid_davis}
for tb in $TBS; do
  xschem --rcfile xschemrc -n -s -q -x -o simulation $tb.sch >/dev/null 2>&1 || { echo "netlist FAILED: $tb"; continue; }
  (cd simulation && ngspice -b $tb.spice > ../logs/$tb.log 2>&1)
  echo "=== $tb"
  grep -E "^[a-z_0-9]+ += |^[a-z_0-9.()]+ = |rror" logs/$tb.log | grep -v -E "^(vout|iout|vin|v1#|Doing)" 
done
