![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg)

# DAVIS event-camera pixel tile on GF180MCU (Tiny Tapeout)

Open-source experiments with DVS, DAVIS and other neuromorphic event-camera
pixels, rebuilt from the published papers.

## Abstract

In 2026, frame-based vision still spends most of its compute and energy outside
the sensor: every pixel is read out at every frame, whether it changed or not.
Neuromorphic, event-based sensors invert this. Each pixel reports only when the
light it sees changes. The research behind them is more than 20 years old, and
companies now ship event sensors (Prophesee, Sony with Prophesee, iniVation,
Samsung, SynSense, CelePixel). Their architectures trace back to the published
papers, but the commercial designs stay patented or closed.

This project rebuilds those architectures in the open, for experimental,
non-commercial use, and puts them on silicon through
[Tiny Tapeout](https://tinytapeout.com) on the GlobalFoundries GF180MCU process.

## Disclaimer

- There is no guarantee that anything here works.
- Silicon results are not expected before August–September 2027.
- The schematics are experimental. They were built only from published papers,
  by someone with almost no semiconductor background. This is a student project.
- Licensed under Apache-2.0 (see `LICENSE`). No patent rights are granted.

## Process

The project started on SKY130 (the repository name comes from the Tiny Tapeout
SKY130 template). It now targets **GF180MCU (`gf180mcuD`)** only, on the Tiny
Tapeout GF shuttle **TTGF26c**. The SKY130 version is discontinued and will not
be published.

| | |
|---|---|
| PDK | GF180MCU `gf180mcuD`, 3.3 V devices, models `sm141064` |
| Supply | VDPWR 3.3 V |
| Tile size | 1x2 Tiny Tapeout tiles |
| Top cell | `tt_um_singulardroid_davis` |
| Top metal for the design | Metal4 (no MIM; capacitors are metal fingers) |

## What is on the tile

`tt_um_singulardroid_davis` contains (228 MOS transistors, about 54 µA):

- **4 DAVIS pixels (2x2).** Each pixel has an 8x8 µm photodiode, a logarithmic
  photoreceptor, a source follower, a switched-capacitor differencing
  amplifier, ON/OFF comparators, and a 4T global-shutter APS readout with its
  own column sink.
- **Photocurrent emulator bank.** The Tiny Tapeout package is an opaque QFN, so
  no light reaches the die. A current mirror bank feeds each pixel IPH/500 from
  the `ua[0]` pin, with a +50 % STEP switch to create a light change.
- **Bias generator.** Derives the amplifier and buffer bias currents from a
  1 µA master current on `ua[2]`.
- **16-to-1 analog monitor multiplexer and output buffer.** Routes any internal
  node of any pixel (photoreceptor, follower, differencing amplifier, APS
  column) to `ua[1]`.

Thresholds (VON, VOFF) and the photoreceptor bias (VPR) are pins rather than
on-chip voltages, because the simulations show they must be trimmed per
process corner.

### Pinout

| Pin | Name | Function |
|---|---|---|
| `ua[0]` | IPH | emulator reference current, 1–100 µA into the pin (10 µA → 20 nA per pixel) |
| `ua[1]` | AMON | buffered analog monitor output |
| `ua[2]` | IBIAS | master bias current, 1 µA into the pin |
| `ua[3]` | VON | ON threshold voltage (~2.5 V) |
| `ua[4]` | VOFF | OFF threshold voltage (~2.25 V) |
| `ua[5]` | VPR | photoreceptor bias voltage (~2.7 V) |
| `ui[0]` | RST | differencing-amplifier reset, all pixels (active high) |
| `ui[1]` | RST_B | APS reset (active low; hold low for DVS-only operation) |
| `ui[2]` | TX_B | APS global shutter (active low) |
| `ui[3]` | SEL | APS row select |
| `ui[4]` | EMU_EN | emulator current on |
| `ui[5]` | STEP | +50 % emulator step on all 4 pixels |
| `ui[6]`, `ui[7]` | S0, S1 | monitor node select |
| `uio[0]`, `uio[1]` | S2, S3 | monitor pixel select (inputs) |
| `uo[0..7]` | ON0 OFF0 ON1 OFF1 ON2 OFF2 ON3 OFF3 | event outputs of pixels 0–3 |

`uio[7:2]` are unused, and `uio_out` / `uio_oe` are tied low. `ena`, `clk` and
`rst_n` are not connected.

## Simulation results

These are schematic-level simulations only (ngspice, GF180MCU `sm141064`
models, typical corner, 3.3 V). All testbenches were last re-run on
11 Nov 2026 in IIC-OSIC-TOOLS 2026.10.

Blocks:

| Block | Result |
|---|---|
| Photocurrent emulator | mirror ratio 0.0130–0.0104 from 10 nA to 99 µA; floor 1.7 pA |
| Source follower | gain 0.79, level shift 0.88 V |
| Log photoreceptor | Vlog 0.94–1.33 V for 0.1 nA to 1 µA |
| Differencing amplifier | gain −9.4 |
| ON/OFF comparators | ON trips at 0.62 V with VON = 2.5 V; OFF at 0.78 V with VOFF = 2.25 V |

Whole tile (IPH 10 µA, IBIAS 1 µA, STEP +50 %):

| Corner | VON / VOFF | Result |
|---|---|---|
| typical | 2.50 / 2.25 V | ON after 2.1 µs, OFF after 1.0 µs on all pixels, no false events |
| fast (ff) | 2.60 / 2.35 V | ON 0.4 µs, OFF 0.3 µs, no false events |
| slow (ss) | 2.35 / 2.10 V | ON 21 µs, OFF 14 µs, no false events |
| APS frame | — | column 2.14 V after reset → 0.22 V after a 4 µs exposure |

**Status:** schematics and simulations are done. The GF180 layout (Metal1–4)
is not started, so the `gds` check fails until `gds/` and `lef/` exist.

## Repository layout

```
info.yaml              Tiny Tapeout project description and pinout
src/project.v          top-level Verilog stub (black box for the analog tile)
docs/info.md           datasheet text used by the Tiny Tapeout docs build
gds/, lef/             layout of tt_um_singulardroid_davis (to come)
GlobalFoundries/       the GF180 design
  xschem/              schematics (.sch) and symbols (.sym) of every block and the tile,
                       testbenches tb_*.sch, generator scripts, run_all.sh
  sim/plots.py         result plots
  docs/index.html      block-by-block design notes and results
  docs/tile.html       the tile: floorplan, pin map, simulation
  docs/img, docs/plots schematic drawings and simulation plots
.github/workflows/     Tiny Tapeout docs and gds checks
```

## Reproducing the simulations

All tools come from the IIC-OSIC-TOOLS Docker image:

| | |
|---|---|
| Image | `hpretl/iic-osic-tools:2026.10` |
| Digest | `sha256:306585de35d198e70ea58950f77147c86f56c698726a19afea9f1c83009557be` |
| Tools used | xschem, ngspice, Magic, KLayout, netgen, PDK `gf180mcuD` |

Inside the container:

```bash
sak-pdk gf180mcuD
cd GlobalFoundries/xschem
./run_all.sh                 # every testbench; or ./run_all.sh tb_logpr
python3 ../sim/plots.py
```

Netlists go to `GlobalFoundries/xschem/simulation/` and logs to
`GlobalFoundries/xschem/logs/`. Both are generated and not committed.

## Patents and intended use

This is a research and educational project. Nothing here is offered for sale.
The DVS patent family (US7728269) expired on 29 May 2026. The DAVIS patent
US9631974 / EP2795894B1 (University of Zürich) is in force until
19 Dec 2032. Do not fabricate or use the DAVIS pixel commercially without a
licence. This is not legal advice.

## References

1. M. Mahowald, C. Mead, "The Silicon Retina," *Scientific American* 264(5):76–82, 1991. doi:[10.1038/scientificamerican0591-76](https://doi.org/10.1038/scientificamerican0591-76)
2. T. Delbrück, C. Mead, "Adaptive photoreceptor with wide dynamic range," ISCAS 1994, pp. 339–342. doi:[10.1109/ISCAS.1994.409266](https://doi.org/10.1109/ISCAS.1994.409266)
3. K. Boahen, "Point-to-point connectivity between neuromorphic chips using address events," *IEEE TCAS-II* 47(5):416–434, 2000. doi:[10.1109/82.842110](https://doi.org/10.1109/82.842110)
4. P. Lichtsteiner, C. Posch, T. Delbruck, "A 128×128 120 dB 15 µs Latency Asynchronous Temporal Contrast Vision Sensor," *IEEE JSSC* 43(2):566–576, 2008. doi:[10.1109/JSSC.2007.914337](https://doi.org/10.1109/JSSC.2007.914337)
5. C. Posch, D. Matolin, R. Wohlgenannt, "A QVGA 143 dB Dynamic Range Frame-Free PWM Image Sensor With Lossless Pixel-Level Video Compression and Time-Domain CDS," *IEEE JSSC* 46(1):259–275, 2011. doi:[10.1109/JSSC.2010.2085952](https://doi.org/10.1109/JSSC.2010.2085952)
6. C. Brandli, R. Berner, M. Yang, S.-C. Liu, T. Delbruck, "A 240×180 130 dB 3 µs Latency Global Shutter Spatiotemporal Vision Sensor," *IEEE JSSC* 49(10):2333–2341, 2014. doi:[10.1109/JSSC.2014.2342715](https://doi.org/10.1109/JSSC.2014.2342715)
7. C. Posch, T. Serrano-Gotarredona, B. Linares-Barranco, T. Delbruck, "Retinomorphic Event-Based Vision Sensors: Bioinspired Cameras With Spiking Output," *Proc. IEEE* 102(10):1470–1484, 2014. doi:[10.1109/JPROC.2014.2346153](https://doi.org/10.1109/JPROC.2014.2346153)
8. B. Son et al., "A 640×480 dynamic vision sensor with a 9 µm pixel and 300 Meps address-event representation," ISSCC 2017, pp. 66–67. doi:[10.1109/ISSCC.2017.7870263](https://doi.org/10.1109/ISSCC.2017.7870263)
9. T. Finateu et al., "A 1280×720 Back-Illuminated Stacked Temporal Contrast Event-Based Vision Sensor with 4.86 µm Pixels, 1.066 GEPS Readout, Programmable Event-Rate Controller and Compressive Data-Formatting Pipeline," ISSCC 2020, pp. 112–114. doi:[10.1109/ISSCC19947.2020.9063149](https://doi.org/10.1109/ISSCC19947.2020.9063149)
10. G. Gallego et al., "Event-Based Vision: A Survey," *IEEE TPAMI* 44(1):154–180, 2022. doi:[10.1109/TPAMI.2020.3008413](https://doi.org/10.1109/TPAMI.2020.3008413), arXiv:[1904.08405](https://arxiv.org/abs/1904.08405)

## Author

singular.droid

## About Tiny Tapeout

[Tiny Tapeout](https://tinytapeout.com) is an educational project that makes it
easier and cheaper to get designs manufactured on a real chip. See the
[analog specs](https://tinytapeout.com/specs/analog/) and the
[FAQ](https://tinytapeout.com/faq/).
