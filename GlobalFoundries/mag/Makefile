# Magic project for the DAVIS tile -- GF180 (gf180mcuD) version of the Zero-to-ASIC Lab 3.2 Makefile
PROJECT_NAME ?= tt_um_singulardroid_davis
PDK ?= gf180mcuD
MAGIC_RC := $(PDK_ROOT)/$(PDK)/libs.tech/magic/$(PDK).magicrc
NETGEN_SETUP := $(PDK_ROOT)/$(PDK)/libs.tech/netgen/$(PDK)_setup.tcl
TEMPLATE_FILE := tt_analog_1x2.def
#TEMPLATE_FILE := tt_analog_1x2_pgvaa.def   # second analog supply VAPWR (not used)
DEF_URL := https://raw.githubusercontent.com/TinyTapeout/tt-support-tools/main/tech/gf180mcuD/def/analog

.PHONY: lvs magic gen check drc antenna update_gds clean gen-clean

magic:
	magic -rcfile $(MAGIC_RC) $(PROJECT_NAME).mag

$(TEMPLATE_FILE):
	wget $(DEF_URL)/$(TEMPLATE_FILE)

# The whole layout is generated: devices by the PDK generators, everything else as text (gen_tile.py).
# Options (environment): SHARE=0 no shared source/drain, ROTATE=0 no turned transistors, COMPACT=0 fixed 24/24/34 um columns,
# SPREAD=1 free width shared between the pixels, SQUARE=1 82.32 um pitch sideways as well (see gen_tile.py).
# The Tiny Tapeout template (pins, boundary, power stripes) is read from $(TEMPLATE_FILE) on every run.
gen: $(TEMPLATE_FILE)
	PDK_ROOT=$(PDK_ROOT) PDK=$(PDK) python3 gen_tile.py

# geometry, Magic DRC (hierarchical and flattened), device census against the schematic, capacitor extraction
check:
	PDK_ROOT=$(PDK_ROOT) PDK=$(PDK) python3 check_tile.py

gen-clean:
	rm -f D_*.mag B_*.mag PIX_*.mag $(PROJECT_NAME).mag placement.json check_report.txt
	rm -rf _chk __pycache__

$(PROJECT_NAME).lvs.spice: $(PROJECT_NAME).mag
	magic -rcfile $(MAGIC_RC) -noconsole -dnull tcl/extract_for_lvs.tcl $(PROJECT_NAME)
	rm -f *.ext

antenna:
	magic -rcfile $(MAGIC_RC) -noconsole -dnull tcl/antenna.tcl $(PROJECT_NAME)
	rm -f *.ext

drc:
	magic -rcfile $(MAGIC_RC) -noconsole -dnull tcl/drc.tcl $(PROJECT_NAME)

$(PROJECT_NAME).sim.spice: $(PROJECT_NAME).mag
	magic -rcfile $(MAGIC_RC) -noconsole -dnull tcl/extract_for_sim.tcl $(PROJECT_NAME)
	rm -f *.ext

lvs.report: $(PROJECT_NAME).lvs.spice ../../src/project.v ../xschem/simulation/$(PROJECT_NAME).spice
	NETGEN_SETUP=$(NETGEN_SETUP) netgen -batch eval "set project $(PROJECT_NAME) ; source tcl/lvs_netgen.tcl"

lvs: lvs.report
	@propOk=1; match=0; port=1; \
	if grep -q "match uniquely" lvs.report; then match=1; fi; \
	if grep -q "Property errors were found" lvs.report; then propOk=0; fi; \
	if grep -q "failed pin matching" lvs.report; then match=0; fi; \
	if grep -q "Final result: Netlists do not match" lvs.report; then match=0; fi; \
	if grep -q "port errors" lvs.report; then port=0; fi; \
	if grep -q "Final result: Circuits match uniquely\." lvs.report; then match=1; fi; \
	if [ $$match -eq 1 ] && [ $$propOk -eq 1 ] && [ $$port -eq 1 ]; then echo "LVS OK"; exit 0; \
	else echo "LVS FAIL: match=$$match properties=$$propOk port=$$port"; exit 1; fi

update_gds:
	mkdir -p ../../gds ../../lef
	magic -rcfile $(MAGIC_RC) -noconsole -dnull tcl/update_gds_lef.tcl $(PROJECT_NAME)

clean:
	rm -f lvs.report *.lvs.spice *.nodes *.ext
	rm -rf _chk
