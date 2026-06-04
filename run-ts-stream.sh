#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="/srv/3tbgreen/weather-channel"
DISPLAY_ID=":99"
WIDTH="1280"
HEIGHT="720"
FPS="30"
PORT="8090"

exec ffmpeg \
  -f x11grab \
  -video_size "${WIDTH}x${HEIGHT}" \
  -framerate "$FPS" \
  -i "$DISPLAY_ID" \
  -stream_loop -1 \
  -f concat \
  -safe 0 \
  -i "$BASE_DIR/playlist.txt" \
  -map 0:v:0 \
  -map 1:a:0 \
  -c:v libx264 \
  -preset veryfast \
  -pix_fmt yuv420p \
  -r "$FPS" \
  -g $((FPS * 2)) \
  -c:a aac \
  -b:a 160k \
  -f mpegts \
  -listen 1 \
  "http://0.0.0.0:${PORT}/weather.ts"
