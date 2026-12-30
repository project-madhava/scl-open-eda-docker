#!/usr/bin/env bash
# ==============================================================================
# scl-pex.sh - Headless Magic R+C+CC parasitic extraction for SCL 0.8um & 1.2um
# ==============================================================================
# Usage:
#   scl-pex <layout.gds> <top_cell> [output_dir] [--node cp8d|c1d] [--no-extresist]
# ==============================================================================
set -euo pipefail

if [ $# -lt 2 ]; then
    echo "Usage: scl-pex <layout.gds> <top_cell> [output_dir] [--node cp8d|c1d] [--no-extresist]" >&2
    exit 1
fi

GDS=""
TOP_CELL=""
OUTDIR=""
NODE="${SCL_NODE:-cp8d}"
NO_EXTRESIST=0
POS=0

while [ $# -gt 0 ]; do
    case "$1" in
        --node|-n)
            NODE="$2"
            shift 2
            ;;
        --no-extresist)
            NO_EXTRESIST=1
            shift
            ;;
        *)
            case "${POS}" in
                0) GDS="$1" ;;
                1) TOP_CELL="$1" ;;
                2) OUTDIR="$1" ;;
            esac
            POS=$((POS + 1))
            shift
            ;;
    esac
done

source /usr/local/bin/scl-env.sh "${NODE}" --quiet

# Avoid Tcl < 9 high-FD warning inside Docker containers
ulimit -n 1024 2>/dev/null || true

GDS_ABS="$(realpath "${GDS}")"
OUTDIR="${OUTDIR:-$(dirname "${GDS_ABS}")/pex_${TOP_CELL}}"
mkdir -p "${OUTDIR}/extfiles"

run_magic_pex() {
    local with_r="$1"
    (
        cd "${OUTDIR}"
        rm -rf extfiles && mkdir -p extfiles
        if [ "${with_r}" = "1" ]; then
            magic -dnull -noconsole -norcfile -T "${MAGIC_TECH}" > magic_pex.log 2>&1 <<EOF
crashbackups stop
drc off
gds read ${GDS_ABS}
load ${TOP_CELL}
select top cell
extract path extfiles
extract halo 0
extract all
ext2sim labels on
ext2sim -p extfiles
extresist tolerance 1.0
extresist all
ext2spice scale off
ext2spice short none
ext2spice merge aggressive
ext2spice cthresh 0.01
ext2spice extresist on
ext2spice subcircuits top on
ext2spice format ngspice
ext2spice -p extfiles -o extfiles/${TOP_CELL}.pex.spice
quit -noprompt
EOF
        else
            magic -dnull -noconsole -norcfile -T "${MAGIC_TECH}" > magic_pex.log 2>&1 <<EOF
crashbackups stop
drc off
gds read ${GDS_ABS}
load ${TOP_CELL}
select top cell
extract path extfiles
extract halo 0
extract all
ext2spice scale off
ext2spice short none
ext2spice merge aggressive
ext2spice cthresh 0.01
ext2spice subcircuits top on
ext2spice format ngspice
ext2spice -p extfiles -o extfiles/${TOP_CELL}.pex.spice
quit -noprompt
EOF
        fi
    )
}

echo "[scl-pex] Extracting parasitics (${PDK}) for cell '${TOP_CELL}' from ${GDS_ABS}"
PEX_FILE="${OUTDIR}/extfiles/${TOP_CELL}.pex.spice"

if [ "${NO_EXTRESIST}" = "1" ]; then
    run_magic_pex 0
else
    if ! run_magic_pex 1 || [ ! -s "${PEX_FILE}" ]; then
        echo "[scl-pex] WARNING: Magic extresist failed on '${TOP_CELL}' (common on trivial/rescaled cells); falling back to C+CC extraction." >&2
        run_magic_pex 0
    fi
fi

if [ -s "${PEX_FILE}" ]; then
    echo "[scl-pex] Success: ${PEX_FILE} ($(wc -l < "${PEX_FILE}") lines)"
else
    echo "[scl-pex] ERROR: PEX output missing or empty. See ${OUTDIR}/magic_pex.log" >&2
    tail -n 30 "${OUTDIR}/magic_pex.log" >&2
    exit 1
fi
