#!/usr/bin/env bash

BASE_DIR="/srv/3tbgreen/weather-channel"
HLS_DIR="$BASE_DIR/hls"

echo "FFmpeg HLS capture:"
pgrep -af "ffmpeg.*x11grab.*weather.m3u8" || echo "not running"

echo
echo "HLS files:"
ls -lh "$HLS_DIR" 2>/dev/null || echo "missing"

echo
echo "HLS URL:"
echo "http://192.168.0.203:8091/weather.m3u8"
