#!/usr/bin/env bash
set -euo pipefail

INSTALL_DIR="${SCL_PDK_INSTALL_DIR:-/opt/scl_pdks}"
ZIP_DIR="/pdks_zip"
FINGERPRINT_FILE="${INSTALL_DIR}/.pdk_zip_fingerprint"

compute_zip_fingerprint() {
    # Deterministic fingerprint of mounted PDK zip names + sizes (fast, works on ro mounts)
    find "${ZIP_DIR}" -maxdepth 2 -type f -iname '*.zip' -printf '%f:%s\n' 2>/dev/null | sort | sha256sum | awk '{print $1}'
}

ZIP_COUNT=0
if [ -d "${ZIP_DIR}" ]; then
    ZIP_COUNT="$(find "${ZIP_DIR}" -maxdepth 2 -type f -iname '*.zip' 2>/dev/null | wc -l | tr -d ' ')"
fi

if [ "${ZIP_COUNT}" -gt 0 ]; then
    CUR_FP="$(compute_zip_fingerprint)"
    OLD_FP=""
    [ -f "${FINGERPRINT_FILE}" ] && OLD_FP="$(cat "${FINGERPRINT_FILE}" 2>/dev/null || true)"

    if [ ! -f "${INSTALL_DIR}/.pdk_setup_done" ] || [ "${CUR_FP}" != "${OLD_FP}" ] || [ "${FORCE_PDK_SETUP:-0}" = "1" ]; then
        echo "[scl-eda] Detected ${ZIP_COUNT} PDK archive(s) in ${ZIP_DIR} — running automatic PDK setup..."
        /usr/local/bin/scl-pdk-setup.sh "${ZIP_DIR}" "${INSTALL_DIR}"
        echo "${CUR_FP}" > "${FINGERPRINT_FILE}"
    else
        # Re-link ~/.klayout, ~/.xschem, ~/open_source_scl_* in fresh container overlay
        /usr/local/bin/scl-pdk-setup.sh --link-only "${ZIP_DIR}" "${INSTALL_DIR}"
    fi
elif [ -f "${INSTALL_DIR}/.pdk_setup_done" ]; then
    # PDKs were previously extracted into the persistent Docker volume
    /usr/local/bin/scl-pdk-setup.sh --link-only "${ZIP_DIR}" "${INSTALL_DIR}"
else
    cat <<'MSG'
========================================================================
 SCL Open-Source EDA Container — No SCL PDK archives detected yet
========================================================================
 All open-source EDA tools (iverilog, yosys, openroad, klayout, xschem,
 ngspice, magic, netgen, gtkwave, OpenLane) are ready to use.

 To enable the SCL 0.8 um (CP8D) and/or 1.2 um (C1D) PDKs:
   1. Download the official PDK zip archive(s) from https://verify.echiphub.in/
   2. Drop the .zip file(s) into your host ./pdks/ folder (mounted at /pdks_zip)
   3. Restart the container (or run `scl-pdk-setup`) — setup runs automatically!
========================================================================
MSG
fi

# Start browser-accessible VNC/noVNC desktop if GUI=1
if [ "${GUI:-0}" = "1" ]; then
    /usr/local/bin/start-gui.sh
fi

exec "$@"
