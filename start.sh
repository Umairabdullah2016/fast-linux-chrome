#!/bin/bash
set -e

mkdir -p /run/dbus
dbus-daemon --system --fork || true

Xvfb :1 -screen 0 1280x720x24 +extension GLX +render -noreset &
sleep 1

eval $(dbus-launch --sh-syntax)
openbox &
x11vnc -display :1 -forever -shared -rfbport 5900 -nopw &
websockify --web=/usr/share/novnc 6080 localhost:5900 &

# Launch Google Chrome with container-safe flags so it doesn't crash on Render's sandbox/shared memory
exec google-chrome \
  --no-sandbox \
  --disable-setuid-sandbox \
  --disable-dev-shm-usage \
  --user-data-dir=/tmp/chrome-profile \
  --start-maximized \
  about:blank
