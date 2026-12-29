FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
ENV DISPLAY=:99
ENV VNC_PORT=5999
ENV NOVNC_PORT=6080
ENV VNC_PASS=godot123
ENV RESOLUTION=1280x720x24

# Install all deps in one layer
RUN apt-get update && apt-get install -y --no-install-recommends \
    xvfb x11vnc openbox python3 python3-pip python3-websockify \
    libgl1 libglib2.0-0 libx11-6 libxcursor1 libxinerama1 \
    libxrandr2 libxi6 libxrender1 libxfixes3 libxtst6 \
    libasound2t64 libpulse0 libdbus-1-3 libfontconfig1 \
    wget unzip git ca-certificates curl \
    && rm -rf /var/lib/apt/lists/*

# Install noVNC
RUN git clone --depth 1 https://github.com/novnc/noVNC.git /opt/novnc && \
    ln -s /opt/novnc/vnc.html /opt/novnc/index.html

# Download Godot 4.7.2
RUN wget -q "https://github.com/godotengine/godot-builds/releases/download/4.7.2-stable/Godot_v4.7.2-stable_linux.x86_64.zip" -O /tmp/godot.zip && \
    unzip /tmp/godot.zip -d /opt/ && \
    mv /opt/Godot_v4.7.2-stable_linux.x86_64 /opt/godot && \
    chmod +x /opt/godot && \
    rm /tmp/godot.zip

# Create workspace
RUN useradd -m -s /bin/bash godot
WORKDIR /home/godot

# Start script
COPY start.sh /opt/start.sh
RUN chmod +x /opt/start.sh

USER godot
EXPOSE 6080

CMD ["/opt/start.sh"]
