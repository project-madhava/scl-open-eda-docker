#!/usr/bin/env bash
# ==============================================================================
# scl-lvs.sh - Headless batch KLayout LVS runner for SCL 0.8um & 1.2um
# ==============================================================================
# Usage:
#   scl-lvs <layout.gds> <schematic.cdl> [top_cell] [report.lvsdb] [--node cp8d|c1d]
# ==============================================================================
set -euo pipefail

if [ $# -lt 2 ]; then
    echo "Usage: scl-lvs <layout.gds> <schematic.cdl> [top_cell] [report.lvsdb] [--node cp8d|c1d]" >&2
    exit 1
fi

GDS=""
CDL=""
TOP_CELL=""
REPORT=""
NODE="${SCL_NODE:-cp8d}"
POS=0

while [ $# -gt 0 ]; do
    case "$1" in
        --node|-n)
            NODE="$2"
            shift 2
            ;;
        --top|-t)
            TOP_CELL="$2"
            shift 2
            ;;
        --report|-r)
            REPORT="$2"
            shift 2
            ;;
        *)
            case "${POS}" in
                0) GDS="$1" ;;
                1) CDL="$1" ;;
                2) TOP_CELL="$1" ;;
                3) REPORT="$1" ;;
            esac
            POS=$((POS + 1))
            shift
            ;;
    esac
done

source /usr/local/bin/scl-env.sh "${NODE}" --quiet

GDS_ABS="$(realpath "${GDS}")"
CDL_ABS="$(realpath "${CDL}")"
GDS_DIR="$(dirname "${GDS_ABS}")"
CDL_DIR="$(dirname "${CDL_ABS}")"
BASE="$(basename "${GDS_ABS}" .gds)"
REPORT_ABS="$(realpath -m "${REPORT:-${GDS_DIR}/${BASE}.lvsdb}")"
EXTRACTED_ABS="${GDS_DIR}/${BASE}_extracted.cir"

# Stage standard PDK CDL dependencies next to CDL if missing
for dep in \
    "${PDK_ROOT}/${PDK}/libs.ref/scl_io_lib/cdl/res_model.subckt" \
    "${PDK_ROOT}/${PDK}/libs.ref/digital_${SCL_NODE}/cdl/core_iolib_${SCL_NODE}.cdl"; do
    if [ -f "${dep}" ] && [ ! -e "${CDL_DIR}/$(basename "${dep}")" ]; then
        ln -sf "${dep}" "${CDL_DIR}/$(basename "${dep}")"
    fi
done

CMD=(klayout -b \
    -rd "input=${GDS_ABS}" \
    -rd "schematic1=${CDL_ABS}" \
    -rd "target_netlist1=${EXTRACTED_ABS}" \
    -rd "report=${REPORT_ABS}")
if [ -n "${TOP_CELL}" ]; then
    CMD+=(-rd "top_cell=${TOP_CELL}")
fi
CMD+=(-r "${KLAYOUT_LVS}")

echo "[scl-lvs] Running LVS (${PDK}): ${GDS_ABS} vs ${CDL_ABS}"
(cd "${GDS_DIR}" && "${CMD[@]}")
echo "[scl-lvs] Extracted netlist: ${EXTRACTED_ABS}"
echo "[scl-lvs] LVS report DB    : ${REPORT_ABS}"
