# ==============================================================================
# Makefile — Convenience commands for SCL Open-Source EDA Docker Toolchain
# ==============================================================================
PDKS_DIR      ?= ./pdks
WORKSPACE_DIR ?= ./workspace
SCL_NODE      ?= cp8d
NOVNC_PORT    ?= 6080
BUILD_JOBS    ?= 4

export PDKS_DIR WORKSPACE_DIR SCL_NODE NOVNC_PORT BUILD_JOBS

.PHONY: help build shell gui verify reinit-pdk clean-pdk-volume check-pdks

help:
	@echo "SCL Open-Source EDA Docker Toolchain (0.8 um CP8D & 1.2 um C1D)"
	@echo ""
	@echo "Usage:"
	@echo "  make check-pdks        Check if SCL PDK zip archive(s) are present in $(PDKS_DIR)"
	@echo "  make build             Build the NDA-safe Docker image locally (no PDKs baked in)"
	@echo "  make gui               Launch interactive shell + Browser GUI (http://localhost:$(NOVNC_PORT)/vnc.html)"
	@echo "  make shell             Launch headless interactive CLI shell (GUI=0)"
	@echo "  make verify            Run full end-to-end analog + digital toolchain self-test"
	@echo "  make reinit-pdk        Force re-extraction of PDK zips from $(PDKS_DIR)"
	@echo "  make clean-pdk-volume  Remove persistent extracted PDK Docker volume"
	@echo ""
	@echo "Optional overrides:"
	@echo "  PDKS_DIR=/path/to/pdks  WORKSPACE_DIR=/path/to/work  SCL_NODE=cp8d|c1d  NOVNC_PORT=6080"

check-pdks:
	@echo "Checking $(PDKS_DIR) for SCL PDK zip archive(s)..."
	@if ls "$(PDKS_DIR)"/*.zip >/dev/null 2>&1; then \
		ls -lh "$(PDKS_DIR)"/*.zip; \
	else \
		echo "No .zip files found in $(PDKS_DIR)/ yet."; \
		echo "Download them from https://verify.echiphub.in/ and drop them into $(PDKS_DIR)/."; \
	fi

build:
	docker compose build

gui:
	GUI=1 docker compose run --rm --service-ports scl-eda

shell:
	GUI=0 docker compose run --rm scl-eda

verify:
	GUI=0 docker compose run --rm scl-eda verify-toolchain

reinit-pdk:
	GUI=0 FORCE_PDK_SETUP=1 docker compose run --rm scl-eda bash -c "source scl-env $(SCL_NODE)"

clean-pdk-volume:
	docker compose down -v
