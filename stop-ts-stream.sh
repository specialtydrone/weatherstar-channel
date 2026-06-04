#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="/srv/3tbgreen/weather-channel"
PID_FILE="$BASE_DIR/ts-stream.pid"

echo "Stopping TS stream..."

if [ -f "$PID_FILE" ]; then
  PID="$(cat "$PID_FILE")"
  if kill -0 "$PID" 2>/dev/null; then
    kill "$PID"
    sleep 1
  fi
  rm -f "$PID_FILE"
fi

pkill -f "ffmpeg.*8090/weather.ts" 2>/dev/null || true

echo "TS stream stopped."
