#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="/srv/3tbgreen/weather-channel"
DISPLAY_ID=":99"

echo "Stopping WeatherStar Chromium..."
pkill -f "chromium.*weatherstar" 2>/dev/null || true

echo "Stopping Xvfb on $DISPLAY_ID..."
pkill -f "Xvfb $DISPLAY_ID" 2>/dev/null || true

rm -f "$BASE_DIR/chromium.pid" "$BASE_DIR/xvfb.pid"

echo "WeatherStar stopped."
