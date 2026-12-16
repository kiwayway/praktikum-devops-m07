# === Stage 1: Tahap instalasi dependensi terisolasi (builder) ===
FROM python:3.11-slim AS builder
WORKDIR /build
COPY requirements.txt .
RUN pip install --no-cache-dir --no-compile --prefix=/install -r requirements.txt
# === Stage 2: Tahap runtime produksi minimal & non-root ===
FROM python:3.11-slim
LABEL org.opencontainers.image.title="sentra-api" \
      org.opencontainers.image.vendor="Politeknik Negeri Batam" \
      org.opencontainers.image.authors="Rikky Hidayad"
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    HOST=0.0.0.0 \
    PORT=5000
RUN groupadd --system sentra \
    && useradd --system --gid sentra --home-dir /app --no-create-home sentra
WORKDIR /app
COPY --from=builder /install /usr/local
COPY --chown=sentra:sentra src/ ./src/
EXPOSE 5000
USER sentra
HEALTHCHECK --interval=15s --timeout=3s --start-period=5s --retries=3 \
  CMD python3 -c "import urllib.request as u, sys; sys.exit(0 if u.urlopen('http://127.0.0.1:5000/health').status == 200 else 1)"
CMD ["python3", "src/app.py"]
