FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
ENV DISPLAY=:1
ENV PORT=6080

RUN apt-get update && apt-get install -y --no-install-recommends \
    xvfb openbox x11vnc novnc websockify \
    dbus dbus-x11 x11-utils mesa-vulkan-drivers libgl1-mesa-dri \
    ca-certificates curl gnupg procps lxterminal \
    && rm -rf /var/lib/apt/lists/*

# Populate /etc/machine-id so Chrome does not report an empty machine-id
RUN rm -f /etc/machine-id \
    && systemd-machine-id-setup --commit || dbus-uuidgen --ensure=/etc/machine-id

# Install Google Chrome from Google's official apt repository
RUN install -m 0755 -d /etc/apt/keyrings \
    && curl -fsSL https://dl.google.com/linux/linux_signing_key.pub | gpg --dearmor -o /etc/apt/keyrings/google-chrome.gpg \
    && chmod a+r /etc/apt/keyrings/google-chrome.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/google-chrome.gpg] http://dl.google.com/linux/chrome/deb/ stable main" > /etc/apt/sources.list.d/google-chrome.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends google-chrome-stable \
    && rm -rf /var/lib/apt/lists/*

COPY start.sh /start.sh
RUN chmod +x /start.sh

EXPOSE 6080
CMD ["/start.sh"]
