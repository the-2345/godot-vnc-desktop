#!/bin/bash
set -e

echo "[1/5] Starting Xvfb on :99..."
Xvfb :99 -screen 0 ${RESOLUTION} -ac +extension GLX +render -noreset &
sleep 1

echo "[2/5] Starting openbox window manager..."
DISPLAY=:99 openbox --sm-disable &
sleep 0.5

echo "[3/5] Starting x11vnc..."
x11vnc -display :99 -rfbport ${VNC_PORT} \
    -passwd "${VNC_PASS}" \
    -shared -forever -noxdamage -noxfixes &
sleep 1

echo "[4/5] Starting noVNC on port ${NOVNC_PORT}..."
websockify --web=/opt/novnc ${NOVNC_PORT} localhost:${VNC_PORT} &
sleep 1

echo "[5/5] Starting Godot editor..."
# Check if project dir exists, otherwise create a minimal one
if [ -d /home/godot/project ]; then
    DISPLAY=:99 /opt/godot -e --path /home/godot/project &
else
    DISPLAY=:99 /opt/godot --project-manager &
fi

echo "========================================"
echo "  Desktop ready on port ${NOVNC_PORT}"
echo "  Password: ${VNC_PASS}"
echo "========================================"

# Keep alive
wait -n
