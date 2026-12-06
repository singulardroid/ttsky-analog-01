<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## How it works

This tile holds 27 event-camera pixels on GF180MCU at 3.3 V: three 3x3 arrays, one for each of three pixel
architectures, plus the circuits needed to test them without light. It is a research and educational project
that rebuilds published neuromorphic-sensor architectures in the open. Results are simulations only; there is
no guarantee that the silicon works.

An event pixel does not send frames. It sends an **ON** event when the light it sees gets brighter by a set
fraction, and an **OFF** event when it gets darker.

![Tile block diagram](img/tile_blocks.svg)

| Array | Pixel | What it is | Contrast per event (simulated) |
|---|---|---|---|
| A (A0–A8) | DAVIS | event pixel plus a 4T global-shutter frame (APS) readout on the same photodiode | about 20 % |
| B (B0–B8) | DVS | the classic event-only pixel: pixel A without the frame readout | about 20 % |
| C (C0–C8) | high-sensitivity DAVIS | amplifier gain 50, auto-zeroed comparators, thresholds set by capacitors | about 4–5 % in the schematic; about 6 % ON and 11 % OFF in the layout (see the known limits) |

Each pixel has:

- an 8x8 µm photodiode and a **logarithmic photoreceptor** with loop compensation, so the output voltage follows
  the log of the light;
- a **source follower** that buffers the photoreceptor;
- a switched-capacitor **differencing amplifier** (gain about −9 in A and B, about −50 in C) that remembers the
  level at the last reset and amplifies only the change since then;
- **ON/OFF comparators** that compare the change with the thresholds VON and VOFF and drive the event outputs.

![DAVIS pixel (first revision; the tile uses the same pixel with loop compensation added)](img/davis_pixel.svg)

The pixels do not reset themselves. An ON or OFF output stays high until the board pulses **RST**, which resets
the differencing amplifiers of all 27 pixels at once. Pixel C needs two more lines after every reset: **AZ**
(auto-zero of its comparators) and **EVEN** (event enable).

If the Tiny Tapeout package is opaque, no light reaches the die. A **photocurrent emulator** therefore feeds
each pixel a current of about IPH/450 from the `ua[0]` pin (1 µA in gives about 2.4 nA per pixel). The STEP
input adds +50 % to all pixel currents, which looks to the pixels like a light step.

A **bias generator** makes the amplifier and buffer bias currents from a 1 µA master current on `ua[2]`. VON,
VOFF and VPR are pins, not on-chip voltages, because the simulations show they must be trimmed per process corner.
Arrays A and B need different threshold voltages than array C, and all three share the same two pins, so the
arrays are tested one family at a time.

An **output selector** puts 8 of the 54 event lines on `uo[7:0]`. G2 G1 G0 choose a group of four pixels:

| G2 G1 G0 | `uo[1:0]` | `uo[3:2]` | `uo[5:4]` | `uo[7:6]` |
|---|---|---|---|---|
| 0 | A0 | A1 | A2 | A3 |
| 1 | A4 | A5 | A6 | A7 |
| 2 | A8 | B0 | B1 | B2 |
| 3 | B3 | B4 | B5 | B6 |
| 4 | B7 | B8 | C0 | C1 |
| 5 | C2 | C3 | C4 | C5 |
| 6 | C6 | C7 | C8 | low |
| 7 | low | low | low | low |

In each pair the even pin is ON and the odd pin is OFF (`uo[0]` = ON, `uo[1]` = OFF of the first pixel).

A **32-to-1 analog multiplexer** and an **output buffer** route one internal node of one pixel to `ua[1]` (AMON).
S4 S3 select the array (0 = A, 1 = B, 2 = C), S2 selects pixel 0 or 1 of that array, and S1 S0 select the node
(0 = VLOG photoreceptor, 1 = VSF source follower, 2 = VDIFF amplifier output, 3 = COL frame output).

The tile has 1474 MOS transistors and draws about 85 µA in simulation (IPH 1 µA). Simulated at the typical
corner from the schematic, with a board model that pulses RST after every event, all 27 pixels answer the +50 %
step and the step back with events (for the extracted layout see the known limits). In this simulation the thresholds of array C were set separately from those
of A and B, which the chip cannot do.

![Simulated events of all 27 pixels](img/tile_events.png)

### Known limits of this tile

- **Eight monitor inputs are not connected.** The routing did not reach VSF and COL of pixels A0, A1, C0 and C1.
  Selecting them (S1 S0 = 1 or 3 with array A or C) leaves the buffer input floating. VLOG and VDIFF of A0, A1,
  C0, C1 and VLOG, VSF, VDIFF of B0, B1 are connected.
- **The frame (APS) value cannot be read out.** COL was the only path from the frame readout to a pin, and it is
  one of the unconnected inputs. RST_B, TX_B and SEL still reach the pixels, so the frame circuit can be exercised,
  but only its effect on the events can be seen.
- **Pixel A can give false events during a frame exposure.** In the simulation of the extracted layout, pixel A
  gave 2 events in constant light while RST_B and TX_B were pulsed. For event measurements keep the APS in reset.
- **One global reset.** Events that arrive in other pixels while RST is high are lost.
- **Pixel C works in its designed control order only with a narrow margin.** In the first layout the control
  lines coupled into the floating nodes of the pixel and it gave an OFF event at every enable. The pixel was wired
  again with these lines kept apart (AZB into the amplifier input 1.63 fF → 0.38 fF, AZ into the photoreceptor
  output 1.82 fF → 0.18 fF). In the simulation of the extracted layout the designed order (RST released first, AZ
  3 µs later, EVEN 2 µs after that) now works at 1 nA: quiet in constant light, 2 ON and 1 OFF events for a ±50 %
  step, thresholds about 6 % ON and 11 % OFF. The margin is small: 10 % more coupling on one wire brings the false
  events back, and at 100 pA the pixel gives a few false events in the first 110 µs after start-up. If it misbehaves
  on silicon, use the other order (AZ released first, then RST, then EVEN, see "How to test"), which works at 1 nA
  and at 100 pA in simulation. The photoreceptor bandwidth is about 16 kHz instead of 40 kHz in the schematic, the
  amplifier gain 27.8 dB instead of 30 dB. Typical corner only, without wire resistance.
- Four antenna diodes (bare n+ diffusion to substrate) sit on RST, RST_B, TX_B and SEL. They add about 1.3 µm² of
  junction to each of these inputs and nothing else.
- All three pixels were simulated from the extracted layout at the typical corner. Corners, temperature and
  mismatch were not simulated on the layout.

## How to test

Power and bias:

1. Apply 1 µA into `ua[2]` (IBIAS) and 1 µA into `ua[0]` (IPH).
2. Set `ua[5]` (VPR) to about 2.7 V.
3. Hold `ui[1]` (RST_B) and `ui[2]` (TX_B) low so the APS stays in reset (event-only mode), and `ui[3]` (SEL) low.
4. Set `ui[4]` (EMU_EN) high to turn on the emulated photocurrent.

Events, arrays A and B:

1. Set `ua[3]` (VON) to about 2.47 V and `ua[4]` (VOFF) to about 2.31 V.
2. Choose a group with G2 G1 G0 (`uio[5:3]`), for example 0 for pixels A0–A3.
3. Pulse `ui[0]` (RST) high for at least 10 µs to reset all differencing amplifiers.
4. Raise `ui[5]` (STEP). The ON outputs of the group (`uo[0]`, `uo[2]`, `uo[4]`, `uo[6]`) should go high.
5. Pulse RST again, then lower STEP. The OFF outputs (`uo[1]`, `uo[3]`, `uo[5]`, `uo[7]`) should go high.
6. Pulse RST after every event; the outputs stay high until then. Repeat for groups 1 to 4.
7. If events fire with no step, or not at all, trim VON and VOFF per chip. While A and B are tested, ignore the
   outputs of array C.

Events, array C:

1. Choose group 4, 5 or 6. While C is tested, ignore the outputs of arrays A and B.
2. Designed order first: set VON to about 0.32 V and VOFF to about 0.5 V. After every event pulse RST high for
   10 µs with `uio[6]` (AZ) high and `uio[7]` (EVEN) low; lower RST; lower AZ about 3 µs later; raise EVEN about
   2 µs after that. Events appear only while EVEN is high.
3. Raise and lower STEP as for A and B. One +50 % step should give one or two ON events, the step back one OFF event.
4. If the pixel fires on its own, switch to the other order: after every event raise RST and AZ and lower EVEN,
   then release AZ first, RST second, EVEN last. Start with VON 0.5 V and VOFF 2.0 V and holds of 50 µs (AZ),
   200 µs (RST) and 120 µs (EVEN after RST fell) at 1 nA; at 100 pA use 0.3 ms, 2.5 ms and 2 ms. In this order the
   ON threshold at VON 0.5 V is wide (about 16 %); trim VON per chip.
5. Drive RST with a fast edge (faster than 100 ns) in both orders.

Analog monitor:

- Select the array with S4 S3 (`uio[2:1]`), the pixel with S2 (`uio[0]`) and the node with S1 S0 (`ui[7:6]`), then
  measure `ua[1]` (AMON). The buffer follows the selected node to within about 8 mV in simulation.
- Use nodes 0 (VLOG) and 2 (VDIFF) on arrays A and C, and nodes 0 to 2 on array B. The other codes are not
  connected (see the known limits) or tied to ground.

Frame (APS) circuit, arrays A and C:

1. Start with RST_B and TX_B low (APS in reset).
2. Raise RST_B to start the exposure, then raise TX_B to end it; the global shutter holds the value in every pixel.
3. The value itself cannot be read on this tile. What can be measured is how much these pulses disturb the events
   and the VLOG node.
4. Lower RST_B and TX_B again before the next event measurement.

| Pin | Name | Function |
|---|---|---|
| `ua[0]` | IPH | emulator reference current, 0.1–100 µA into the pin |
| `ua[1]` | AMON | buffered analog monitor output |
| `ua[2]` | IBIAS | master bias current, 1 µA into the pin |
| `ua[3]` | VON | ON threshold voltage (A, B about 2.47 V; C about 0.32 V) |
| `ua[4]` | VOFF | OFF threshold voltage (A, B about 2.31 V; C about 0.5 V) |
| `ua[5]` | VPR | photoreceptor bias voltage (about 2.7 V) |
| `ui[0]` | RST | differencing-amplifier reset, all pixels (active high) |
| `ui[1]` | RST_B | APS reset, arrays A and C (active low) |
| `ui[2]` | TX_B | APS global shutter, arrays A and C (active low) |
| `ui[3]` | SEL | APS row select, arrays A and C |
| `ui[4]` | EMU_EN | emulator current on |
| `ui[5]` | STEP | +50 % emulator step |
| `ui[6]`, `ui[7]` | S0, S1 | monitor node select |
| `uio[0]` | S2 | monitor pixel select (input) |
| `uio[1]`, `uio[2]` | S3, S4 | monitor array select (inputs) |
| `uio[3]`, `uio[4]`, `uio[5]` | G0, G1, G2 | output group select (inputs) |
| `uio[6]` | AZ | pixel C auto-zero (input) |
| `uio[7]` | EVEN | pixel C event enable (input) |
| `uo[0..7]` | ON0 OFF0 … ON3 OFF3 | event outputs of the four pixels in the selected group |

All eight `uio` pins are inputs; the tile never drives them. `clk`, `ena` and `rst_n` are not used.

## External hardware

- Two adjustable current sources (or a voltage source with a series resistor): 1 µA for IBIAS and 0.1–100 µA for IPH.
- Three adjustable voltages from 0 to 3.3 V (a DAC or potentiometers) for VON, VOFF and VPR.
- A microcontroller or the Tiny Tapeout demo board to pulse RST (and AZ, EVEN for array C) after every event and to
  set the group and monitor selects.
- An oscilloscope or logic analyser on `uo[7:0]` for events, and a high-impedance probe on `ua[1]` for the monitor.
