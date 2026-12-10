FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
ENV DISPLAY=:1

RUN apt-get update && apt-get install -y --no-install-recommends \
    xvfb openbox x11vnc novnc websockify \
    flatpak dbus-x11 mesa-vulkan-drivers libgl1-mesa-dri \
    ca-certificates curl procps lxterminal \
    && rm -rf /var/lib/apt/lists/*

# Add Flathub and install Sober (Linux Roblox runtime)
RUN flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo \
    && flatpak install -y flathub org.vinegarhq.Sober

COPY start.sh /start.sh
RUN chmod +x /start.sh

EXPOSE 6080
CMD ["/start.sh"]
