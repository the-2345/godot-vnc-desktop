#!/bin/bash
# Root only prepares the mounted disk and the password file; everything else runs as the godot user.
if [ "$(id -u)" = 0 ]; then
    [ -n "$VNC_PASS" ] || { echo "VNC_PASS is not set"; exit 1; }
    mkdir -p /home/godot/data/share /home/godot/data/config
    chown godot:godot /home/godot/data /home/godot/data/share /home/godot/data/config
    x11vnc -storepasswd "$VNC_PASS" /home/godot/.vncpass >/dev/null 2>&1
    chown godot:godot /home/godot/.vncpass && chmod 600 /home/godot/.vncpass
    printf 'vnc: localhost:%s\n%s: localhost:5998\n' "$VNC_PORT" "$(printf 'sound:%s' "$VNC_PASS" | sha256sum | cut -c1-40)" > /home/godot/.targets
    chown godot:godot /home/godot/.targets && chmod 600 /home/godot/.targets
    install -d -o godot -g godot -m 700 /tmp/run-godot
    unset VNC_PASS
    exec runuser -u godot -- env HOME=/home/godot XDG_RUNTIME_DIR=/tmp/run-godot XDG_DATA_HOME=/home/godot/data/share XDG_CONFIG_HOME=/home/godot/data/config "$0"
fi
cd /home/godot
keep() { while true; do "$@"; echo "restarting: $1"; sleep 2; done; }
keep Xvfb "$DISPLAY" -screen 0 "$RESOLUTION" -ac +extension GLX +render -noreset &
sleep 2
keep openbox --sm-disable &
keep x11vnc -display "$DISPLAY" -rfbport "$VNC_PORT" -rfbauth /home/godot/.vncpass -shared -forever -noxdamage -noxfixes -quiet &
keep pulseaudio -n --daemonize=no --exit-idle-time=-1 --log-level=error -L "module-native-protocol-unix" -L "module-null-sink sink_name=game rate=48000 channels=2" &
keep socat TCP-LISTEN:5998,bind=127.0.0.1,fork,reuseaddr EXEC:"parec --device=game.monitor --format=s16le --rate=32000 --channels=2 --latency-msec=40" &
keep websockify --web=/opt/novnc --token-plugin TokenFile --token-source /home/godot/.targets "$NOVNC_PORT" &
P=/home/godot/data/project
while true; do
    if [ -f "$P/project.godot" ] && [ ! -f /home/godot/data/hold ]; then
        /opt/godot -e --path "$P" --rendering-method gl_compatibility --audio-driver PulseAudio 2>&1 | tail -c 200000 > /home/godot/data/editor.log
    fi
    sleep 3
done
