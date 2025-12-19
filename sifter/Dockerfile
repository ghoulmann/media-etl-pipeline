FROM python:3.11-slim

# 1. Use --fix-missing to handle transient network issues
# 2. Add libchromaprint-tools which is the standard package name for fpcalc on many Debian builds
RUN apt-get update --fix-missing && apt-get install -y --no-install-recommends \
    inotify-tools \
    beets \
    ffmpeg \
    libchromaprint-tools \
    && rm -rf /var/lib/apt/lists/*

# Create the config directory explicitly to avoid permission issues
RUN mkdir -p /root/.config/beets/

COPY sifter.sh /sifter.sh
COPY config.yaml /root/.config/beets/config.yaml

RUN chmod +x /sifter.sh

CMD ["/sifter.sh"]
