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

# Launch Sober (will prompt to download/install the Roblox APK on first run)
flatpak run org.vinegarhq.Sober
