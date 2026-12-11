#!/bin/bash
set -e

export DISPLAY=:1
WEB_PORT="${PORT:-6080}"

mkdir -p /run/dbus /tmp/chrome-profile
dbus-daemon --system --fork || true

Xvfb :1 -screen 0 1280x720x24 +extension GLX +render -noreset &

# Wait until X11 is accepting connections on :1 before launching desktop apps
for _ in $(seq 1 50); do
  if xdpyinfo -display :1 >/dev/null 2>&1; then
    break
  fi
  sleep 0.1
done

eval $(dbus-launch --sh-syntax)
openbox &

# Bind x11vnc strictly to localhost so external clients/probes cannot hit it directly
x11vnc -display :1 -localhost -listen 127.0.0.1 -forever -shared -rfbport 5900 -nopw &
sleep 0.5

# Serve noVNC and bridge WebSockets on Render's $PORT
websockify --web=/usr/share/novnc "0.0.0.0:${WEB_PORT}" 127.0.0.1:5900 &

# Launch Google Chrome with container-safe flags
exec google-chrome \
  --display=:1 \
  --no-sandbox \
  --disable-setuid-sandbox \
  --disable-dev-shm-usage \
  --no-first-run \
  --disable-background-networking \
  --enable-features=UseOzonePlatform \
  --ozone-platform=x11 \
  --user-data-dir=/tmp/chrome-profile \
  --start-maximized \
  about:blank
