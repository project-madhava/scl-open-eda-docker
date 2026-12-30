#!/usr/bin/env bash
# ==============================================================================
# scl-openlane.sh - Run OpenLane 1.0 (2023.09.07) natively inside this container
# ==============================================================================
# Usage:
#   scl-openlane [--node cp8d|c1d] <flow.tcl arguments...>
# Example:
#   scl-openlane --node cp8d -design /workspace/my_proj -tag RUN -interactive
# ==============================================================================
set -euo pipefail

NODE="${SCL_NODE:-cp8d}"
if [ "${1:-}" = "--node" ] || [ "${1:-}" = "-n" ]; then
    NODE="$2"
    shift 2
fi

source /usr/local/bin/scl-env.sh "${NODE}" --quiet
cd /opt/OpenLane
exec ./flow.tcl -ignore_mismatches "$@"
