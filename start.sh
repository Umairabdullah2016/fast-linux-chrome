#!/bin/sh
set -e

rm -f /tmp/.X1-lock /tmp/.X11-unix/X1

# Start virtual X11 display
Xvfb :1 -screen 0 "${SCREEN_RESOLUTION:-1024x600x16}" -ac +extension GLX +render -noreset &
sleep 1

# Start lightweight Openbox window manager
openbox &

# Optional VNC password (set VNC_PASSWORD in Render Environment tab)
if [ -n "$VNC_PASSWORD" ]; then
    mkdir -p /root/.vnc
    x11vnc -storepasswd "$VNC_PASSWORD" /root/.vnc/passwd
    VNC_AUTH="-rfbauth /root/.vnc/passwd"
else
    VNC_AUTH="-nopw"
fi

# Start VNC server on localhost:5900
x11vnc -display :1 $VNC_AUTH -listen 127.0.0.1 -rfbport 5900 -shared -forever -noxdamage &

# Bind websockify to Render's dynamic $PORT (Render sets PORT, commonly 10000)
websockify --web=/usr/share/novnc/ "0.0.0.0:${PORT:-10000}" localhost:5900 &
sleep 1

# Low-RAM Chromium flags for Render's 512 MB free instance
EXTRA_CHROME_FLAGS=""
if [ "${LOW_MEM:-true}" = "true" ]; then
    EXTRA_CHROME_FLAGS="--renderer-process-limit=1 --no-zygote --disable-extensions --disable-background-networking --js-flags=--max-old-space-size=128"
fi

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
