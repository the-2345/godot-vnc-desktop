#!/bin/bash
# Root only prepares the mounted disk and the password file; everything else runs as the godot user.
if [ "$(id -u)" = 0 ]; then
    [ -n "$VNC_PASS" ] || { echo "VNC_PASS is not set"; exit 1; }
    mkdir -p /home/godot/data/share /home/godot/data/config
    chown godot:godot /home/godot/data /home/godot/data/share /home/godot/data/config
    printf '%s' "$VNC_PASS" | tigervncpasswd -f > /home/godot/.vncpass
    chown godot:godot /home/godot/.vncpass && chmod 600 /home/godot/.vncpass
    printf 'vnc: localhost:%s\n%s: localhost:5998\n' "$VNC_PORT" "$(printf 'sound48:%s' "$VNC_PASS" | sha256sum | cut -c1-40)" > /home/godot/.targets
    chown godot:godot /home/godot/.targets && chmod 600 /home/godot/.targets
    install -d -o godot -g godot -m 700 /tmp/run-godot
    unset VNC_PASS
    exec runuser -u godot -- env HOME=/home/godot XDG_RUNTIME_DIR=/tmp/run-godot XDG_DATA_HOME=/home/godot/data/share XDG_CONFIG_HOME=/home/godot/data/config "$0"
fi
cd /home/godot
keep() { while true; do "$@"; echo "restarting: $1"; sleep 2; done; }
# Screen and VNC server in one: only finished pictures are sent (no torn frames), up to 60 a second, without waiting for the browser's request.
keep Xtigervnc "$DISPLAY" -geometry "${RESOLUTION%x*}" -depth 24 -rfbport "$VNC_PORT" -PasswordFile /home/godot/.vncpass -SecurityTypes VncAuth -UseBlacklist=0 -localhost -AlwaysShared -AcceptSetDesktopSize=0 -FrameRate 60 -desktop "Fusion Godot" -ac +extension GLX +render -noreset &
sleep 2
keep openbox --sm-disable &
keep pulseaudio -n --daemonize=no --exit-idle-time=-1 --log-level=error -L "module-native-protocol-unix" -L "module-null-sink sink_name=game rate=48000 channels=2" &
keep socat TCP-LISTEN:5998,bind=127.0.0.1,fork,reuseaddr EXEC:"parec --device=game.monitor --format=s16le --rate=48000 --channels=2 --latency-msec=30" &
keep websockify --web=/opt/novnc --token-plugin TokenFile --token-source /home/godot/.targets "$NOVNC_PORT" &
P=/home/godot/data/project
while true; do
    if [ -f "$P/project.godot" ] && [ ! -f /home/godot/data/hold ]; then
        PULSE_LATENCY_MSEC=60 /opt/godot -e --path "$P" --rendering-method gl_compatibility --audio-driver PulseAudio 2>&1 | tail -c 200000 > /home/godot/data/editor.log
    fi
    sleep 3
done
