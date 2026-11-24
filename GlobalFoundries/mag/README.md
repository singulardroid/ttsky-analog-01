# Magic layout of the DAVIS tile (GF180, Tiny Tapeout TTGF26c)

Zero-to-ASIC Lab 3.2 flow, adapted from magic_challenge/mag to gf180mcuD.
Run everything from this folder inside IIC-OSIC-TOOLS after `sak-pdk gf180mcuD`.

    make gen          # python3 gen_tile.py: writes every .mag file in this folder (see below)
    make check        # python3 check_tile.py: geometry, Magic DRC, device census, capacitor extraction
    make magic        # open the tile
    make drc          # batch DRC, prints every violation with its box (internal units, 0.005 um)
    make lvs          # layout vs. ../xschem/simulation/tt_um_singulardroid_davis.spice (after routing)
    make update_gds   # writes ../../gds and ../../lef for submission
    make gen-clean    # remove everything generated

Template facts (tt-support-tools tech/gf180mcuD): 1x2 tile = 346.64 x 325.36 um, pins on Metal4,
digital IO along the top edge, ua[0..7] along the bottom edge, project top metal = Metal4 (Metal5 is the
Tiny Tapeout power grid). Power stripes VDPWR / VGND run on the left on Metal4 (x 1..3 and 4..6 um).

## Stage 1: placement, nothing connected

The layout is generated, not drawn by hand. `gen_tile.py` reads the device list from the schematic netlist
(`../ver/lib/cells_xschem.spice`) and the floorplan constants at the top of the script, and writes:

| files | what |
|---|---|
| `D_n_*`, `D_p_*` | one cell per transistor size, drawn by the PDK device generator (no own guard ring) |
| `D_pd_8x8` | photodiode: 8 x 8 um n-well in a p+ ring |
| `D_mom_<fF>f_<w>x<h>` | MOM finger capacitors on Metal1-4 |
| `PIX_A_davis`, `PIX_B_dvs`, `PIX_C_hs` | one pixel as a vertical column |
| `B_*` | periphery blocks: bias generator, emulator mirror, monitor mux, output buffer, output selector, tie-low |
| `tt_um_singulardroid_davis` | the tile: Tiny Tapeout template + 27 pixel columns + periphery |
| `placement.json` | every placed rectangle in um (input for drawings) |

Floorplan (revision 3): three interleaved 3 x 3 lattices, 82.32 um pitch both ways = the period of the Tiny
Tapeout Metal5 power grid (three 14.5 um stripes per period). In every pixel column, from the bottom:
photodiode (centred in the open window between the stripes), photoreceptor capacitors, transistors
(NMOS cluster left, PMOS cluster right, under the stripes), amplifier capacitors.

The Metal5 stripes and the areas kept free for later blocks (readout slot, bias trunk, threshold dividers)
are drawn on the comment layer of the tile; that layer is not written to GDS.

Notes
- The 16 fF storage capacitor Cs is drawn as an NMOS 2/2. The per-pixel emulator sink (top-level `xe*` in the
  schematic) is placed inside its pixel column.
- Parallel devices (m) are drawn as fingers of one device; more than 10 are split (Mpsf m=28 -> 10 + 9 + 9).
- Contact pads smaller than the Metal1 minimum area (rule M1.3) get a small Metal1 landing pad.
- Capacitor area is reserved at 0.55 fF/um2; Magic extracts 17-36 % more. Fingers are trimmed after routing.
- The device cells in the repo were drawn with Magic 8.3.464; `make gen-clean gen` redraws them with the
  installed Magic and PDK.
