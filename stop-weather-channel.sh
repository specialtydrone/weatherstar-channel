#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="/srv/3tbgreen/weather-channel"

echo "Stopping HLS server..."
"$BASE_DIR/stop-hls-server.sh"

echo
echo "Stopping HLS capture..."
"$BASE_DIR/stop-capture.sh"

echo
echo "Stopping WeatherStar display..."
"$BASE_DIR/stop-weatherstar.sh"

echo
echo "Weather channel stopped."
