# ver/ — ngspice verification harness for the GF180 DAVIS tile

Everything here simulates the xschem netlists in `lib/cells_xschem.spice` (written by
`../xschem/build_pixels_v2.py` + `xschem -n`) with ngspice 42 and the GF180MCU-D models.

    python3 run_pixel.py A2 50      # pixel A rev 2 (davis_pixel_v2): DC, steps, ramps, AC, noise, APS,
                                    # threshold sweep, per-corner trim, 50 Monte Carlo runs -> results/A2.json
    python3 run_pixel.py B2 50      # pixel B (dvs_pixel)
    python3 run_pixel.py C 50       # pixel C (hs_pixel)
    python3 run_pixel.py C trim     # trim only (per corner / temperature), keeps the rest of results/C.json
    python3 block_tests.py          # emulator, biasgen, obuf, amux -> results/blocks.json
    python3 tile_readout.py         # whole 27-pixel tile with a behavioural board -> results/readout.json
    python3 charts.py A2            # charts for one pixel -> results/chart_A2_*.png
    python3 make_page.py            # results/verification.html (self-contained)

Testbench conventions (pixel_tests.py / harness.py), all learned the hard way:

* Gear integration (`.option method=gear`). Trapezoidal rings after every reset edge in this
  circuit: µA-level phantom currents through the reset-switch gate, supply currents not conserved,
  paired/irregular events. Sparse solver (KLU fails the operating point of pixel C on down ramps).
* Every transient starts with `uic` and holds RST for the first 0.2–1 ms (the compensated
  photoreceptor takes ~100 µs to start from zero). The initial operating point of pixel C plus the
  behavioural acknowledge does not converge otherwise.
* Behavioural board acknowledge: an ON/OFF edge charges a 10 fF monostable (µA current source,
  tanh-bounded) that drives RST for T_ACK = 10 µs, then AZ (3 µs) and EVEN (2 µs) for pixel C.
  The A/B threshold depends on the ack width (0.235 at 0.3 µs, 0.21 at 1 µs, 0.175 at 3 µs,
  0.16 at 10 µs, VON 2.46 V): the amplifier reset settles in ~3 µs, so the ack is part of the
  threshold calibration. One-polarity ramp sweeps acknowledge on their own line only, so a
  saturated other comparator cannot hold the pixel in reset.
* VDB and IB_SF come from the real `biasgen` (IBIAS 1 µA; the other 26 pixels' SF diodes as an
  m=27 dummy); the pixel has its own supply `Vpix` for power measurement.
* theta = mean ln-contrast per event along a decade ramp (100 pA -> 1 nA in 10 ms); events are
  rising edges with 2 µs dead time; wrong = events of the other polarity inside a ramp.
* Trim (find_trim): VON first (coarse 50 mV sweep + fine 10 mV sweep), then VOFF with the trimmed
  VON applied; interpolation in log(theta) to the target (0.2 for A/B, 0.045 for C).
* Noise: `.noise` at the post-reset operating point; for C the auto-zero nodes gon/goff and X are
  parked through 1 TΩ ties at their AZ-closed values (they float in DC).
* Monte Carlo: `.param sw_stat_mismatch=1` + `set rndseed=N`; the PDK has no capacitor mismatch,
  so pixel C's spread is only the (auto-zeroed) transistor part.
