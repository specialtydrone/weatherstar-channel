#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="/srv/3tbgreen/weather-channel"
LOG_DIR="$BASE_DIR/logs"
MUSIC_DIR="$BASE_DIR/music"
PLAYLIST="$BASE_DIR/playlist.txt"

DISPLAY_ID=":99"
WIDTH="1280"
HEIGHT="720"
FPS="30"
PORT="8090"
STREAM_URL="http://0.0.0.0:${PORT}/weather.ts"

mkdir -p "$LOG_DIR"

echo "Stopping old capture process, if any..."
"$BASE_DIR/stop-capture.sh" >/dev/null 2>&1 || true

echo "Building shuffled music playlist..."
find "$MUSIC_DIR" -type f \
  \( -iname "*.mp3" -o -iname "*.flac" -o -iname "*.m4a" -o -iname "*.wav" \) \
  | shuf \
  | sed "s|^|file '|; s|$|'|" \
  > "$PLAYLIST"

if [ ! -s "$PLAYLIST" ]; then
  echo "ERROR: No music files found in $MUSIC_DIR"
  exit 1
fi

echo "Starting HTTP video + music stream..."
ffmpeg \
  -f x11grab \
  -video_size "${WIDTH}x${HEIGHT}" \
  -framerate "$FPS" \
  -i "$DISPLAY_ID" \
  -stream_loop -1 \
  -f concat \
  -safe 0 \
  -i "$PLAYLIST" \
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
  "$STREAM_URL" \
  > "$LOG_DIR/capture.log" 2>&1 &

echo $! > "$BASE_DIR/capture.pid"

echo "Capture stream started."
echo "Local URL: http://127.0.0.1:${PORT}/weather.ts"
echo "LAN URL:   http://192.168.0.203:${PORT}/weather.ts"
