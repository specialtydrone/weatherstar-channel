#!/usr/bin/env bash

echo "TS stream:"
pgrep -af "ffmpeg.*8090/weather.ts" || echo "not running"

echo
echo "Listening port:"
ss -tlnp | grep ':8090' || echo "not listening"

echo
echo "URL:"
echo "http://192.168.0.203:8090/weather.ts"
