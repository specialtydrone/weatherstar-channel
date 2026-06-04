#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="/srv/3tbgreen/weather-channel"

echo "Starting WeatherStar display..."
"$BASE_DIR/start-weatherstar.sh"

echo
echo "Starting HLS capture..."
"$BASE_DIR/start-capture.sh"

echo
echo "Starting HLS server..."
"$BASE_DIR/start-hls-server.sh"

echo
echo "Weather channel started."
echo "URL: http://192.168.0.203:8091/weather.m3u8"
