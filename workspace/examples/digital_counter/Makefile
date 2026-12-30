# Starter Digital Example: 4-bit counter (runs inside scl-open-eda container)
NODE     ?= cp8d
PDK_ROOT ?= /opt/scl_pdks/open_pdks

ifeq ($(NODE),c1d)
  LIB_FILE := $(PDK_ROOT)/scl_c1d/libs.ref/digital_c1d/lib/c1d_core_typ.lib
  STD_V    := $(PDK_ROOT)/scl_c1d/libs.ref/digital_c1d/verilog/c1d.v
else
  LIB_FILE := $(PDK_ROOT)/scl_cp8d/libs.ref/digital_cp8d/lib/cp8d_core_typ.lib
  STD_V    := $(PDK_ROOT)/scl_cp8d/libs.ref/digital_cp8d/verilog/cp8d.v
endif

.PHONY: all sim synth gls clean

all: sim synth gls

build:
	mkdir -p build

sim: build
	iverilog -g2001 -Wall -o build/tb_cnt4.vvp cnt4.v tb_cnt4.v
	vvp build/tb_cnt4.vvp

synth: build
	@test -f "$(LIB_FILE)" || (echo "ERROR: SCL $(NODE) PDK not found at $(LIB_FILE). Drop PDK zip into ./pdks/ and restart container." && exit 1)
	yosys -p "read_liberty -lib $(LIB_FILE); read_verilog cnt4.v; synth -top cnt4; dfflibmap -liberty $(LIB_FILE); abc -liberty $(LIB_FILE); opt_clean; stat -liberty $(LIB_FILE); write_verilog -noattr build/cnt4_$(NODE)_syn.v"

gls: synth
	@test -f "$(STD_V)" || (echo "ERROR: Standard-cell Verilog model not found at $(STD_V)." && exit 1)
	iverilog -Dfunctional -o build/tb_cnt4_gls.vvp "$(STD_V)" "build/cnt4_$(NODE)_syn.v" tb_cnt4.v
	vvp build/tb_cnt4_gls.vvp

clean:
	rm -rf build
