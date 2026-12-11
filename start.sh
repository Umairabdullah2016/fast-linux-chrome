#!/bin/bash
set -e

WEB_PORT="${PORT:-6080}"

mkdir -p /run/dbus
dbus-daemon --system --fork || true

Xvfb :1 -screen 0 1280x720x24 +extension GLX +render -noreset &
sleep 1

eval $(dbus-launch --sh-syntax)
openbox &

# Keep x11vnc strictly on 127.0.0.1:5900 so external clients/probes cannot hit it directly
x11vnc -display :1 -localhost -listen 127.0.0.1 -forever -shared -rfbport 5900 -nopw &
sleep 0.5

# Serve noVNC and bridge WebSockets on Render's $PORT
websockify --web=/usr/share/novnc "0.0.0.0:${WEB_PORT}" 127.0.0.1:5900 &

# Launch Google Chrome with container-safe flags
exec google-chrome \
  --no-sandbox \
  --disable-setuid-sandbox \
  --disable-dev-shm-usage \
  --user-data-dir=/tmp/chrome-profile \
  --start-maximized \
  about:blank
