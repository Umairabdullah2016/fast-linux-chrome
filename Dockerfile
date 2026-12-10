FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive
ENV DISPLAY=:1
ENV SCREEN_RESOLUTION=1280x720x24
ENV LOW_MEM=false

RUN apt-get update && apt-get install -y --no-install-recommends \
    xvfb \
    openbox \
    x11vnc \
    novnc \
    websockify \
    chromium \
    lxterminal \
    fonts-liberation \
    ca-certificates \
    procps \
    && rm -rf /var/lib/apt/lists/*

# Redirect root / to auto-connecting noVNC client
RUN printf '<!DOCTYPE html><html><head><meta http-equiv="refresh" content="0; url=/vnc.html?autoconnect=true&resize=scale"></head><body></body></html>\n' > /usr/share/novnc/index.html

COPY start.sh /start.sh
RUN chmod +x /start.sh

EXPOSE 6080

CMD ["/start.sh"]
