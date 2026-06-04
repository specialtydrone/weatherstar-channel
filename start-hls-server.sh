#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="/srv/3tbgreen/weather-channel"
HLS_DIR="$BASE_DIR/hls"
LOG_DIR="$BASE_DIR/logs"

mkdir -p "$LOG_DIR"

echo "Stopping old HLS server if running..."
"$BASE_DIR/stop-hls-server.sh" >/dev/null 2>&1 || true

cd "$HLS_DIR"

echo "Starting HLS web server..."

python3 -m http.server 8091 --bind 0.0.0.0 \
  > "$LOG_DIR/hls-server.log" 2>&1 &

echo $! > "$BASE_DIR/hls-server.pid"

echo "HLS server started."
echo "URL: http://192.168.0.203:8091/weather.m3u8"
