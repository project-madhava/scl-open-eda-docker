#!/usr/bin/env bash
# ==============================================================================
# scl-env.sh - Switch active SCL PDK environment (0.8um CP8D or 1.2um C1D)
# ==============================================================================
# Usage:
#   source scl-env cp8d    # Select SCL 0.8 um (CP8D)
#   source scl-env c1d     # Select SCL 1.2 um (C1D)
# ==============================================================================

_scl_node="${1:-${SCL_NODE:-cp8d}}"
_scl_quiet="${2:-}"

export OPENLANE_ROOT="${OPENLANE_ROOT:-/opt/OpenLane}"
export OPENLANE_PATH="${OPENLANE_ROOT}"
export SCL_PDK_INSTALL_DIR="${SCL_PDK_INSTALL_DIR:-/opt/scl_pdks}"
export PDK_ROOT="${SCL_PDK_INSTALL_DIR}/open_pdks"
export KLAYOUT_HOME="/root/.klayout"

# If no explicit node arg was passed and default node is not installed, fall back
# automatically to whichever SCL PDK is installed in ${PDK_ROOT}.
if [ -z "${1:-}" ]; then
    if [ "${_scl_node}" = "cp8d" ] && [ ! -d "${PDK_ROOT}/scl_cp8d" ] && [ -d "${PDK_ROOT}/scl_c1d" ]; then
        _scl_node="c1d"
    elif [ "${_scl_node}" = "c1d" ] && [ ! -d "${PDK_ROOT}/scl_c1d" ] && [ -d "${PDK_ROOT}/scl_cp8d" ]; then
        _scl_node="cp8d"
    fi
fi

case "${_scl_node}" in
    cp8d|0.8|0.8um|800nm|scl_cp8d)
        export SCL_NODE="cp8d"
        export PDK="scl_cp8d"
        export STD_CELL_LIBRARY="digital_cp8d"
        export MY_DTECH_DIR_PATH="/root/my_dtech_cp8d"
        [ -f "${SCL_PDK_INSTALL_DIR}/config/xschemrc.cp8d" ] && {
            mkdir -p /root/.xschem
            ln -sfn "${SCL_PDK_INSTALL_DIR}/config/xschemrc.cp8d" /root/.xschem/xschemrc
        }
        ;;
    c1d|1.2|1.2um|1200nm|scl_c1d|sclc1d)
        export SCL_NODE="c1d"
        export PDK="scl_c1d"
        export STD_CELL_LIBRARY="digital_c1d"
        export MY_DTECH_DIR_PATH="/root/my_dtech"
        [ -f "${SCL_PDK_INSTALL_DIR}/config/xschemrc.c1d" ] && {
            mkdir -p /root/.xschem
            ln -sfn "${SCL_PDK_INSTALL_DIR}/config/xschemrc.c1d" /root/.xschem/xschemrc
        }
        ;;
    *)
        echo "Usage: source scl-env [cp8d|c1d]" >&2
        return 1 2>/dev/null || exit 1
        ;;
esac

export KLAYOUT_PATH="${PDK_ROOT}/${PDK}/libs.tech/klayout"
export KLAYOUT_DRC="${PDK_ROOT}/${PDK}/libs.tech/klayout/tech/drc/drc.lydrc"
export KLAYOUT_LVS="${PDK_ROOT}/${PDK}/libs.tech/klayout/tech/lvs/lvs.lylvs"
if [ "${SCL_NODE}" = "cp8d" ]; then
    export MAGIC_TECH="${PDK_ROOT}/${PDK}/libs.tech/magic/SCL_CP8D.tech"
else
    export MAGIC_TECH="${PDK_ROOT}/${PDK}/libs.tech/magic/SCL_C1D.tech"
fi

if [ "${_scl_quiet}" != "--quiet" ]; then
    echo "========================================================================"
    echo " Active SCL PDK Environment: ${PDK} (${SCL_NODE})"
    echo "========================================================================"
    echo " PDK_ROOT      : ${PDK_ROOT}"
    echo " PDK           : ${PDK}"
    echo " KLAYOUT_DRC   : ${KLAYOUT_DRC}"
    echo " KLAYOUT_LVS   : ${KLAYOUT_LVS}"
    echo " MAGIC_TECH    : ${MAGIC_TECH}"
    echo " OPENLANE_ROOT : ${OPENLANE_ROOT}"
    echo "========================================================================"
fi
