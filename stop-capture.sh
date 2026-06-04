#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="/srv/3tbgreen/weather-channel"
PID_FILE="$BASE_DIR/capture.pid"

echo "Stopping FFmpeg capture..."

if [ -f "$PID_FILE" ]; then
  PID="$(cat "$PID_FILE")"
  if kill -0 "$PID" 2>/dev/null; then
    kill "$PID"
    sleep 1
  fi
  rm -f "$PID_FILE"
fi

pkill -f "ffmpeg -f x11grab" 2>/dev/null || true

echo "Capture stopped."
