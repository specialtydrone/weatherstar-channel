#!/usr/bin/env bash

echo "HLS web server:"
pgrep -af "python3 -m http.server 8091" || echo "not running"

echo
echo "HLS URL:"
echo "http://192.168.0.203:8091/weather.m3u8"
