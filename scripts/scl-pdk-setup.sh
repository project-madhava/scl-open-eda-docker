#!/usr/bin/env bash
# ==============================================================================
# scl-pdk-setup.sh - Unpack and integrate user-supplied SCL 0.8um (CP8D) and/or
#                    1.2um (C1D) PDK archives at container runtime.
# ==============================================================================
# Usage:
#   scl-pdk-setup [--link-only] [ZIP_DIR] [INSTALL_DIR]
#
# Defaults:
#   ZIP_DIR     = /pdks_zip
#   INSTALL_DIR = /opt/scl_pdks
# ==============================================================================
set -euo pipefail

LINK_ONLY=0
if [ "${1:-}" = "--link-only" ]; then
    LINK_ONLY=1
    shift
fi

ZIP_DIR="${1:-/pdks_zip}"
INSTALL_DIR="${2:-${SCL_PDK_INSTALL_DIR:-/opt/scl_pdks}}"
OPEN_PDKS="${INSTALL_DIR}/open_pdks"
CFG_DIR="${INSTALL_DIR}/config"
TMP_STAGE="/tmp/scl_pdk_stage"

link_user_env() {
    mkdir -p /root/.klayout/tech /root/.klayout/libraries /root/.xschem

    # Register BOTH 0.8um (scl_cp8d) and 1.2um (scl_c1d) in KLayout simultaneously
    if [ -d "${OPEN_PDKS}/scl_cp8d/libs.tech/klayout/tech" ]; then
        ln -sfn "${OPEN_PDKS}/scl_cp8d/libs.tech/klayout/tech" /root/.klayout/tech/scl_cp8d
        [ -f "${OPEN_PDKS}/scl_cp8d/libs.tech/klayout/klayoutrc" ] && \
            cp -f "${OPEN_PDKS}/scl_cp8d/libs.tech/klayout/klayoutrc" /root/.klayout/klayoutrc
        [ -f "${OPEN_PDKS}/scl_cp8d/libs.ref/PadFrame_cp8d/klayout/gds/io_pad_cp8d.gds" ] && \
            ln -sfn "${OPEN_PDKS}/scl_cp8d/libs.ref/PadFrame_cp8d/klayout/gds/io_pad_cp8d.gds" /root/.klayout/libraries/io_pad_cp8d.gds
        [ -f "${OPEN_PDKS}/scl_cp8d/libs.ref/digital_cp8d/gds/std_cells_cp8d.gds" ] && \
            ln -sfn "${OPEN_PDKS}/scl_cp8d/libs.ref/digital_cp8d/gds/std_cells_cp8d.gds" /root/.klayout/libraries/std_cells_cp8d.gds
        [ -f "${OPEN_PDKS}/scl_cp8d/libs.ref/digital_cp8d/gds/pads_cp8d.gds" ] && \
            ln -sfn "${OPEN_PDKS}/scl_cp8d/libs.ref/digital_cp8d/gds/pads_cp8d.gds" /root/.klayout/libraries/pads_cp8d.gds
    fi

    if [ -d "${OPEN_PDKS}/scl_c1d/libs.tech/klayout/tech" ]; then
        ln -sfn "${OPEN_PDKS}/scl_c1d/libs.tech/klayout/tech" /root/.klayout/tech/scl_c1d
        [ ! -f /root/.klayout/klayoutrc ] && [ -f "${OPEN_PDKS}/scl_c1d/libs.tech/klayout/klayoutrc" ] && \
            cp -f "${OPEN_PDKS}/scl_c1d/libs.tech/klayout/klayoutrc" /root/.klayout/klayoutrc
        [ -f "${OPEN_PDKS}/scl_c1d/libs.ref/PadFrame_C1D/klayout/gds/io_pad_c1d.gds" ] && \
            ln -sfn "${OPEN_PDKS}/scl_c1d/libs.ref/PadFrame_C1D/klayout/gds/io_pad_c1d.gds" /root/.klayout/libraries/io_pad_c1d.gds
        [ -f "${OPEN_PDKS}/scl_c1d/libs.ref/digital_c1d/gds/core_c1d.gds" ] && \
            ln -sfn "${OPEN_PDKS}/scl_c1d/libs.ref/digital_c1d/gds/core_c1d.gds" /root/.klayout/libraries/core_c1d.gds
        [ -f "${OPEN_PDKS}/scl_c1d/libs.ref/digital_c1d/gds/io_c1d.gds" ] && \
            ln -sfn "${OPEN_PDKS}/scl_c1d/libs.ref/digital_c1d/gds/io_c1d.gds" /root/.klayout/libraries/io_c1d.gds
    fi

    # Compatibility symlinks matching official SCL PDK documentation paths
    mkdir -p /root/open_source_scl_cp8d/xschem_projects_cp8d \
             /root/open_source_scl_cp8d/klayout_projects_cp8d \
             /root/open_source_scl_cp8d/magic_projects_cp8d \
             /root/open_source_scl_c1d/xschem_projects_c1d \
             /root/open_source_scl_c1d/klayout_projects_c1d \
             /root/open_source_scl_c1d/magic_projects_c1d
    ln -sfn "${OPEN_PDKS}" /root/open_source_scl_cp8d/open_pdks
    ln -sfn "${OPEN_PDKS}" /root/open_source_scl_c1d/open_pdks

    mkdir -p /root/my_dtech_cp8d/Open_Source_SCL_0.8micron_PDK_digital/open_source_scl_cp8d \
             /root/my_dtech/Open_Source_SCL_1.2micron_PDK_digital/open_source_scl_c1d
    ln -sfn "${OPEN_PDKS}" /root/my_dtech_cp8d/Open_Source_SCL_0.8micron_PDK_digital/open_source_scl_cp8d/open_pdks
    ln -sfn "${OPEN_PDKS}" /root/my_dtech/Open_Source_SCL_1.2micron_PDK_digital/open_source_scl_c1d/open_pdks

    # Expose project_scl_cp8d template in OpenLane/designs for official 0.8um workflow
    if [ -d "${OPEN_PDKS}/scl_cp8d/libs.ref/digital_cp8d/project_scl_cp8d" ] && [ ! -e /opt/OpenLane/designs/project_scl_cp8d ]; then
        cp -a "${OPEN_PDKS}/scl_cp8d/libs.ref/digital_cp8d/project_scl_cp8d" /opt/OpenLane/designs/project_scl_cp8d
    fi

    # Link default xschemrc according to SCL_NODE (with graceful fallback if only 1 node is installed)
    local node="${SCL_NODE:-cp8d}"
    if [ "${node}" = "c1d" ] && [ -f "${CFG_DIR}/xschemrc.c1d" ]; then
        ln -sfn "${CFG_DIR}/xschemrc.c1d" /root/.xschem/xschemrc
    elif [ -f "${CFG_DIR}/xschemrc.cp8d" ]; then
        ln -sfn "${CFG_DIR}/xschemrc.cp8d" /root/.xschem/xschemrc
    elif [ -f "${CFG_DIR}/xschemrc.c1d" ]; then
        ln -sfn "${CFG_DIR}/xschemrc.c1d" /root/.xschem/xschemrc
    fi
}

if [ "${LINK_ONLY}" = "1" ]; then
    link_user_env
    exit 0
fi

mkdir -p "${OPEN_PDKS}" "${CFG_DIR}"
rm -rf "${TMP_STAGE}"
mkdir -p "${TMP_STAGE}"

# Locate PDK zip archives robustly:
#   1. Match by filename (handles Unicode µ vs μ, spaces, browser "(1)" suffixes)
#   2. Fallback: inspect zip entry names so renamed archives still work!
ZIP_08="$(find "${ZIP_DIR}" -maxdepth 2 -type f \( -iname '*0.8*pdk*.zip' -o -iname '*0_8*pdk*.zip' -o -iname '*800*nm*.zip' -o -iname '*cp8d*.zip' \) | head -n 1 || true)"
ZIP_12="$(find "${ZIP_DIR}" -maxdepth 2 -type f \( -iname '*1.2*pdk*.zip' -o -iname '*1_2*pdk*.zip' -o -iname '*1200*nm*.zip' -o -iname '*c1d*.zip' \) | head -n 1 || true)"

if [ -z "${ZIP_08}" ] || [ -z "${ZIP_12}" ]; then
    while IFS= read -r zf; do
        [ -n "${zf}" ] || continue
        entries="$(unzip -Z1 "${zf}" 2>/dev/null || true)"
        if [ -z "${ZIP_08}" ] && echo "${entries}" | grep -qiE 'cp8d|0\.8micron'; then
            ZIP_08="${zf}"
        elif [ -z "${ZIP_12}" ] && echo "${entries}" | grep -qiE 'scl_?c1d|1\.2micron|PadFrame_C1D'; then
            ZIP_12="${zf}"
        fi
    done < <(find "${ZIP_DIR}" -maxdepth 2 -type f -iname '*.zip' | sort)
fi

if [ -z "${ZIP_08}" ] && [ -z "${ZIP_12}" ]; then
    echo "[scl-pdk-setup] ERROR: No SCL 0.8um (CP8D) or 1.2um (C1D) PDK zip files found in ${ZIP_DIR}" >&2
    echo "  Download the PDK archive(s) from https://verify.echiphub.in/ and drop them into ./pdks/." >&2
    exit 1
fi

# ------------------------------------------------------------------------------
# 1. Setup SCL 0.8 um (CP8D) PDK
# ------------------------------------------------------------------------------
if [ -n "${ZIP_08}" ]; then
    echo "[scl-pdk-setup] Installing SCL 0.8 um (CP8D) from: $(basename "${ZIP_08}")"
    mkdir -p "${TMP_STAGE}/08_top" "${TMP_STAGE}/08_analog" "${TMP_STAGE}/08_digital" "${TMP_STAGE}/08_pad"
    unzip -q -o "${ZIP_08}" -d "${TMP_STAGE}/08_top"

    ANALOG_08_ZIP="$(find "${TMP_STAGE}/08_top" -type f -iname '*Open_Source_SCL_0.8*.zip' | head -n 1 || true)"
    DIGITAL_08_ZIP="$(find "${TMP_STAGE}/08_top" -type f -iname '*my_dtech_cp8d*.zip' | head -n 1 || true)"
    PAD_08_ZIP="$(find "${TMP_STAGE}/08_top" -type f -iname '*Padframe_database*.zip' | head -n 1 || true)"

    TARGET_08="${OPEN_PDKS}/scl_cp8d"
    rm -rf "${TARGET_08}"
    mkdir -p "${TARGET_08}"

    if [ -n "${ANALOG_08_ZIP}" ]; then
        unzip -q -o "${ANALOG_08_ZIP}" -d "${TMP_STAGE}/08_analog"
        SRC_08_ANALOG="$(find "${TMP_STAGE}/08_analog" -type d -name 'scl_cp8d' | head -n 1)"
        cp -a "${SRC_08_ANALOG}/." "${TARGET_08}/"
    fi

    if [ -n "${DIGITAL_08_ZIP}" ]; then
        unzip -q -o "${DIGITAL_08_ZIP}" -d "${TMP_STAGE}/08_digital"
        SRC_08_DIGITAL="$(find "${TMP_STAGE}/08_digital" -type d -name 'scl_cp8d' | head -n 1)"
        cp -a "${SRC_08_DIGITAL}/." "${TARGET_08}/"
    fi

    if [ -n "${PAD_08_ZIP}" ]; then
        unzip -q -o "${PAD_08_ZIP}" -d "${TMP_STAGE}/08_pad"
        SRC_08_PAD="$(find "${TMP_STAGE}/08_pad" -type d -name 'Padframe_database' | head -n 1)"
        mkdir -p "${TARGET_08}/libs.ref/PadFrame_cp8d"
        cp -a "${SRC_08_PAD}/." "${TARGET_08}/libs.ref/PadFrame_cp8d/"
        if [ -f "${TARGET_08}/libs.ref/PadFrame_cp8d/klayout/gds/io_pad_cp8d.gds" ]; then
            mkdir -p "${TARGET_08}/libs.tech/klayout/tech/libraries"
            cp -f "${TARGET_08}/libs.ref/PadFrame_cp8d/klayout/gds/io_pad_cp8d.gds" \
                  "${TARGET_08}/libs.tech/klayout/tech/libraries/io_pad_cp8d.gds"
        fi
    fi

    # Fix ngpsice/ngspice spelling symlink so both work
    if [ -d "${TARGET_08}/libs.tech/ngpsice" ] && [ ! -e "${TARGET_08}/libs.tech/ngspice" ]; then
        ln -sfn ngpsice "${TARGET_08}/libs.tech/ngspice"
    fi

    # Generate clean xschemrc for 0.8um (normalized LF line endings & unified paths)
    if [ -f "${TARGET_08}/config/xschemrc" ]; then
        tr -d '\r' < "${TARGET_08}/config/xschemrc" \
            | sed "s|set PDK_ROOT .*|set PDK_ROOT ${OPEN_PDKS}|g" \
            | sed "s|set WORKING_DIR .*|set WORKING_DIR /workspace|g" \
            > "${CFG_DIR}/xschemrc.cp8d"
    fi

    # Update cp8d_pdk_env_setting.source paths for container
    ENV_08="${TARGET_08}/libs.ref/digital_cp8d/project_scl_cp8d/cp8d_pdk_env_setting.source"
    if [ -f "${ENV_08}" ]; then
        sed -i "s|export OPENLANE_PATH=.*|export OPENLANE_PATH=/opt/OpenLane|g" "${ENV_08}"
        sed -i "s|export PDK_ROOT=.*|export PDK_ROOT=${OPEN_PDKS}|g" "${ENV_08}"
    fi

    echo "[scl-pdk-setup] SCL 0.8 um (scl_cp8d) installed at ${TARGET_08}"
fi

# ------------------------------------------------------------------------------
# 2. Setup SCL 1.2 um (C1D) PDK
# ------------------------------------------------------------------------------
if [ -n "${ZIP_12}" ]; then
    echo "[scl-pdk-setup] Installing SCL 1.2 um (C1D) from: $(basename "${ZIP_12}")"
    mkdir -p "${TMP_STAGE}/12_top" "${TMP_STAGE}/12_analog" "${TMP_STAGE}/12_digital" "${TMP_STAGE}/12_pad"
    unzip -q -o "${ZIP_12}" -d "${TMP_STAGE}/12_top"

    ANALOG_12_ZIP="$(find "${TMP_STAGE}/12_top" -type f -iname '*Open_Source_SCL_1.2*.zip' | head -n 1 || true)"
    DIGITAL_12_ZIP="$(find "${TMP_STAGE}/12_top" -type f -iname '*my_dtech*.zip' | head -n 1 || true)"
    PAD_12_ZIP="$(find "${TMP_STAGE}/12_top" -type f -iname '*PadFrame_C1D*.zip' | head -n 1 || true)"

    TARGET_12="${OPEN_PDKS}/scl_c1d"
    rm -rf "${TARGET_12}"
    mkdir -p "${TARGET_12}"

    if [ -n "${ANALOG_12_ZIP}" ]; then
        unzip -q -o "${ANALOG_12_ZIP}" -d "${TMP_STAGE}/12_analog"
        SRC_12_ANALOG="$(find "${TMP_STAGE}/12_analog" -type d -name 'scl_c1d' | head -n 1)"
        cp -a "${SRC_12_ANALOG}/." "${TARGET_12}/"
    fi

    if [ -n "${DIGITAL_12_ZIP}" ]; then
        unzip -q -o "${DIGITAL_12_ZIP}" -d "${TMP_STAGE}/12_digital"
        SRC_12_DIGITAL="$(find "${TMP_STAGE}/12_digital" -type d -name 'sclc1d' | head -n 1)"
        cp -a "${SRC_12_DIGITAL}/." "${TARGET_12}/"
        # Preserve top-level open_pdks/config.tcl if present
        TOP_CFG_12="$(find "${TMP_STAGE}/12_digital" -path '*/open_pdks/config.tcl' | head -n 1 || true)"
        [ -n "${TOP_CFG_12}" ] && cp -f "${TOP_CFG_12}" "${OPEN_PDKS}/config_c1d.tcl"
    fi

    if [ -n "${PAD_12_ZIP}" ]; then
        unzip -q -o "${PAD_12_ZIP}" -d "${TMP_STAGE}/12_pad"
        SRC_12_PAD="$(find "${TMP_STAGE}/12_pad" -type d -name 'PadFrame_C1D' | head -n 1)"
        mkdir -p "${TARGET_12}/libs.ref/PadFrame_C1D"
        cp -a "${SRC_12_PAD}/." "${TARGET_12}/libs.ref/PadFrame_C1D/"
        if [ -f "${TARGET_12}/libs.ref/PadFrame_C1D/klayout/gds/io_pad_c1d.gds" ]; then
            mkdir -p "${TARGET_12}/libs.tech/klayout/tech/libraries"
            cp -f "${TARGET_12}/libs.ref/PadFrame_C1D/klayout/gds/io_pad_c1d.gds" \
                  "${TARGET_12}/libs.tech/klayout/tech/libraries/io_pad_c1d.gds"
        fi
    fi

    # Symlink sclc1d -> scl_c1d so both digital (sclc1d) and analog (scl_c1d) conventions work
    ln -sfn scl_c1d "${OPEN_PDKS}/sclc1d"

    # Fix ngpsice/ngspice spelling symlink
    if [ -d "${TARGET_12}/libs.tech/ngpsice" ] && [ ! -e "${TARGET_12}/libs.tech/ngspice" ]; then
        ln -sfn ngpsice "${TARGET_12}/libs.tech/ngspice"
    fi

    # Rewrite placeholder `/././my_dtech/...` paths in 1.2um digital config & script templates
    find "${TARGET_12}" -type f \( -name "config.tcl" -o -name "*.tcl" -o -name "source_klayout" -o -name "sh_py_script" \) -print0 \
        | while IFS= read -r -d '' f; do
            sed -i \
                -e "s|/\\./\\./my_dtech/Open_Source_SCL_1\\.2micron_PDK_digital/open_source_scl_c1d/open_pdks|${OPEN_PDKS}|g" \
                -e "s|/\\./\\./\\./my_dtech/Open_Source_SCL_1\\.2micron_PDK_digital/open_source_scl_c1d/open_pdks|${OPEN_PDKS}|g" \
                -e "s|/home/scl/[^\"' ]*/open_pdks|${OPEN_PDKS}|g" \
                -e "s|/\\./\\./OpenLane|/opt/OpenLane|g" \
                "$f" || true
        done

    # Generate clean xschemrc for 1.2um
    if [ -f "${TARGET_12}/config/xschemrc" ]; then
        tr -d '\r' < "${TARGET_12}/config/xschemrc" \
            | sed "s|set PDK_ROOT .*|set PDK_ROOT ${OPEN_PDKS}|g" \
            | sed "s|set WORKING_DIR .*|set WORKING_DIR /workspace|g" \
            > "${CFG_DIR}/xschemrc.c1d"
    fi

    echo "[scl-pdk-setup] SCL 1.2 um (scl_c1d / sclc1d) installed at ${TARGET_12}"
fi

rm -rf "${TMP_STAGE}"
link_user_env
touch "${INSTALL_DIR}/.pdk_setup_done"
echo "[scl-pdk-setup] Done! Use 'source scl-env cp8d' (0.8um) or 'source scl-env c1d' (1.2um)."
