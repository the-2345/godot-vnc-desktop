FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive DISPLAY=:99 VNC_PORT=5999 NOVNC_PORT=6080 RESOLUTION=1280x720x24

RUN apt-get update && apt-get install -y --no-install-recommends \
    tigervnc-standalone-server tigervnc-tools openbox python3 python3-websockify \
    libgl1 libgl1-mesa-dri libglib2.0-0 libx11-6 libxcursor1 libxinerama1 \
    libxrandr2 libxi6 libxrender1 libxfixes3 libxtst6 \
    libasound2t64 libpulse0 libdbus-1-3 libfontconfig1 \
    wget unzip git ca-certificates curl rsync pulseaudio pulseaudio-utils socat \
    && rm -rf /var/lib/apt/lists/*

RUN git clone --depth 1 https://github.com/novnc/noVNC.git /opt/novnc
COPY index.html /opt/novnc/index.html

RUN wget -q "https://github.com/godotengine/godot-builds/releases/download/4.6.2-stable/Godot_v4.6.2-stable_linux.x86_64.zip" -O /tmp/godot.zip && \
    unzip -q /tmp/godot.zip -d /opt/ && \
    mv /opt/Godot_v4.6.2-stable_linux.x86_64 /opt/godot && \
    chmod +x /opt/godot && rm /tmp/godot.zip

RUN useradd -m -s /bin/bash godot
COPY start.sh /opt/start.sh
RUN chmod +x /opt/start.sh
EXPOSE 6080
CMD ["/opt/start.sh"]
