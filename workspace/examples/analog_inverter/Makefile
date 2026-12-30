# Starter Analog Example: 5V CMOS Inverter Transient Smoke Test (Ngspice 45.2)
NODE     ?= cp8d
PDK_ROOT ?= /opt/scl_pdks/open_pdks

ifeq ($(NODE),c1d)
  PDK_DIR := $(PDK_ROOT)/scl_c1d
  L_NMOS  := 1.2u
  L_PMOS  := 1.5u
else
  PDK_DIR := $(PDK_ROOT)/scl_cp8d
  L_NMOS  := 0.8u
  L_PMOS  := 0.8u
endif

MODEL_HDR := $(PDK_DIR)/libs.tech/ngspice/model/hspice/models49/header.lib

.PHONY: sim clean

build:
	mkdir -p build

sim: build
	@test -f "$(MODEL_HDR)" || (echo "ERROR: SCL $(NODE) SPICE models not found at $(MODEL_HDR). Drop PDK zip into ./pdks/ and restart container." && exit 1)
	@printf '* SCL %s 5V CMOS Inverter Transient Example\n' "$(NODE)" > build/inv_$(NODE).spice
	@printf '.lib %s NOM\n' "$(MODEL_HDR)" >> build/inv_$(NODE).spice
	@printf 'VDD vdd 0 DC 5.0\n' >> build/inv_$(NODE).spice
	@printf 'VIN in  0 PULSE(0 5 1n 0.2n 0.2n 5n 10n)\n' >> build/inv_$(NODE).spice
	@printf 'MP1 out in vdd vdd P W=6u L=%s\n' "$(L_PMOS)" >> build/inv_$(NODE).spice
	@printf 'MN1 out in 0   0   N W=3u L=%s\n' "$(L_NMOS)" >> build/inv_$(NODE).spice
	@printf 'CL  out 0  50f\n' >> build/inv_$(NODE).spice
	@printf '.tran 0.1n 20n\n' >> build/inv_$(NODE).spice
	@printf '.control\nrun\nmeas tran vout_high MAX v(out) from=0.1n to=0.9n\nmeas tran vout_low  MIN v(out) from=3n to=5n\nquit 0\n.endc\n.end\n' >> build/inv_$(NODE).spice
	ngspice -b build/inv_$(NODE).spice | tee build/inv_$(NODE).log
	@grep -qi "vout_high" build/inv_$(NODE).log && grep -qi "vout_low" build/inv_$(NODE).log
	@echo "[PASS] Analog CMOS inverter Ngspice simulation ($(NODE)) succeeded!"

clean:
	rm -rf build
