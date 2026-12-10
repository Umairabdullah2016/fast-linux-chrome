#!/bin/sh
set -e

# Clean up stale X11 locks on container restart
rm -f /tmp/.X1-lock /tmp/.X11-unix/X1

# Start virtual X11 display
Xvfb :1 -screen 0 "${SCREEN_RESOLUTION:-1280x720x24}" -ac +extension GLX +render -noreset &
sleep 1

# Start lightweight Openbox window manager
openbox &

# Configure VNC authentication (set VNC_PASSWORD env var in cloud dashboard)
if [ -n "$VNC_PASSWORD" ]; then
    mkdir -p /root/.vnc
    x11vnc -storepasswd "$VNC_PASSWORD" /root/.vnc/passwd
    VNC_AUTH="-rfbauth /root/.vnc/passwd"
else
    VNC_AUTH="-nopw"
fi

# Start VNC server bound only to localhost (exposed safely through websockify)
x11vnc -display :1 $VNC_AUTH -listen 127.0.0.1 -rfbport 5900 -shared -forever -noxdamage &

# Start noVNC web proxy on dynamic cloud $PORT (defaults to 6080 locally)
websockify --web=/usr/share/novnc/ "0.0.0.0:${PORT:-6080}" localhost:5900 &
sleep 1

# Optional low-RAM flags for 512 MB free-tier containers (set LOW_MEM=true)
EXTRA_CHROME_FLAGS=""
if [ "$LOW_MEM" = "true" ]; then
    EXTRA_CHROME_FLAGS="--renderer-process-limit=1 --no-zygote --disable-extensions --disable-background-networking"
fi

# Launch Chromium
chromium \
  --no-sandbox \
  --disable-dev-shm-usage \
  --disable-gpu \
  --start-maximized \
  --no-first-run \
  --disable-default-apps \
  $EXTRA_CHROME_FLAGS \
  "${START_URL:-https://example.com}" &

wait
