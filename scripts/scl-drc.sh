#!/usr/bin/env bash
# ==============================================================================
# scl-drc.sh - Headless batch KLayout DRC runner for SCL 0.8um & 1.2um
# ==============================================================================
# Usage:
#   scl-drc <layout.gds> [top_cell] [report.txt] [--node cp8d|c1d]
# ==============================================================================
set -euo pipefail

if [ $# -lt 1 ]; then
    echo "Usage: scl-drc <layout.gds> [top_cell] [report.txt] [--node cp8d|c1d]" >&2
    exit 1
fi

GDS=""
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
                1) TOP_CELL="$1" ;;
                2) REPORT="$1" ;;
            esac
            POS=$((POS + 1))
            shift
            ;;
    esac
done

source /usr/local/bin/scl-env.sh "${NODE}" --quiet

GDS_ABS="$(realpath "${GDS}")"
GDS_DIR="$(dirname "${GDS_ABS}")"
REPORT="${REPORT:-${GDS_DIR}/scl_drc.txt}"
REPORT_ABS="$(realpath -m "${REPORT}")"

CMD=(klayout -b -rd "input=${GDS_ABS}" -rd "report1=${REPORT_ABS}")
if [ -n "${TOP_CELL}" ]; then
    CMD+=(-rd "top_cell=${TOP_CELL}")
fi
CMD+=(-r "${KLAYOUT_DRC}")

echo "[scl-drc] Running DRC (${PDK}) on ${GDS_ABS}"
"${CMD[@]}"

# Summarize violation counts from KLayout XML report database
python3 - "${REPORT_ABS}" <<'PY'
import sys, xml.etree.ElementTree as ET
from collections import Counter

rpt = sys.argv[1]
tree = ET.parse(rpt)
root = tree.getroot()
counts = Counter()
for item in root.findall(".//items/item"):
    cat = item.findtext("category", "unknown").strip("'")
    counts[cat] += 1

total = sum(counts.values())
print("========================================================================")
print(f" DRC Summary: {rpt}")
print(f" Total flagged items: {total}")
print("========================================================================")
for cat, cnt in counts.most_common():
    print(f"  {cnt:6d}  {cat}")
PY
