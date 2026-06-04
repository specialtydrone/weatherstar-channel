#!/usr/bin/env bash

BASE_DIR="/srv/3tbgreen/weather-channel"

echo "=== WeatherStar Display ==="
"$BASE_DIR/status-weatherstar.sh"

echo
echo "=== HLS Capture ==="
"$BASE_DIR/status-capture.sh"

echo
echo "=== HLS Server ==="
"$BASE_DIR/status-hls-server.sh"
