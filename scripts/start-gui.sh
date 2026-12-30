#!/usr/bin/env bash
set -euo pipefail

export DISPLAY=:1
RESOLUTION="${VNC_RESOLUTION:-1600x960}"
PORT="${NOVNC_PORT:-6080}"

# Clean stale lock files
rm -f /tmp/.X1-lock /tmp/.X11-unix/X1

if ! pgrep -x Xtigervnc >/dev/null 2>&1; then
    mkdir -p /root/.vnc
    cat > /root/.vnc/xstartup <<'EOF'
#!/bin/sh
unset SESSION_MANAGER
unset DBUS_SESSION_BUS_ADDRESS
exec fluxbox
EOF
    chmod +x /root/.vnc/xstartup

    Xtigervnc :1 \
        -geometry "${RESOLUTION}" \
        -depth 24 \
        -SecurityTypes None \
        -rfbport 5901 \
        -localhost yes \
        >/tmp/vnc.log 2>&1 &

    # Wait for X display
    for _ in $(seq 1 30); do
        if xdpyinfo -display :1 >/dev/null 2>&1; then
            break
        fi
        sleep 0.25
    done

    DISPLAY=:1 fluxbox >/tmp/fluxbox.log 2>&1 &
fi

if ! pgrep -f "websockify.*:${PORT}" >/dev/null 2>&1; then
    websockify --web=/usr/share/novnc/ "${PORT}" localhost:5901 >/tmp/novnc.log 2>&1 &
    # Wait for noVNC HTTP server to bind
    for _ in $(seq 1 30); do
        if curl -fsSI "http://127.0.0.1:${PORT}/vnc.html" >/dev/null 2>&1; then
            break
        fi
        sleep 0.5
    done
fi

echo "========================================================================"
echo " Browser GUI (noVNC) ready at: http://localhost:${PORT}/vnc.html"
echo " Right-click desktop -> launch KLayout, Xschem, GTKWave, OpenROAD GUI"
echo "========================================================================"
