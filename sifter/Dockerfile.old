FROM python:3.11-slim
RUN apt-get update && apt-get install -y \
    inotify-tools beets chromaprint-fpcalc ffmpeg \
    && rm -rf /var/lib/apt/lists/*
COPY sifter.sh /sifter.sh
COPY config.yaml /root/.config/beets/config.yaml
RUN chmod +x /sifter.sh
CMD ["/sifter.sh"]
