#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="/srv/3tbgreen/weather-channel"
LOG_DIR="$BASE_DIR/logs"
MUSIC_DIR="$BASE_DIR/music"
PLAYLIST="$BASE_DIR/playlist.txt"
HLS_DIR="$BASE_DIR/hls"

DISPLAY_ID=":99"
WIDTH="1280"
HEIGHT="720"
FPS="30"

mkdir -p "$LOG_DIR" "$HLS_DIR"

echo "Stopping old HLS capture process, if any..."
"$BASE_DIR/stop-capture.sh" >/dev/null 2>&1 || true

echo "Cleaning old HLS files..."
rm -f "$HLS_DIR"/weather*.ts "$HLS_DIR"/weather.m3u8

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

echo "Waiting for WeatherStar display to be ready..."
for i in {1..60}; do
  if DISPLAY="$DISPLAY_ID" xdotool search --onlyvisible --name 'WeatherStar 4000+' >/dev/null 2>&1; then
    echo "WeatherStar window found. Waiting for display to settle..."
    sleep 20
    break
  fi
  sleep 1
done

if ! DISPLAY="$DISPLAY_ID" xdotool search --onlyvisible --name 'WeatherStar 4000+' >/dev/null 2>&1; then
  echo "ERROR: WeatherStar window not found on $DISPLAY_ID"
  exit 1
fi

echo "Starting HLS video + music capture..."

ffmpeg \
  -f x11grab \
  -video_size "${WIDTH}x${HEIGHT}" \
  -framerate "$FPS" \
  -draw_mouse 0 \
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
  -f hls \
  -hls_time 4 \
  -hls_list_size 6 \
  -hls_flags delete_segments+omit_endlist \
  -hls_segment_filename "$HLS_DIR/weather%05d.ts" \
  "$HLS_DIR/weather.m3u8" \
  > "$LOG_DIR/capture.log" 2>&1 &

echo $! > "$BASE_DIR/capture.pid"

echo "HLS capture started."
echo "Playlist: $HLS_DIR/weather.m3u8"
echo "URL: http://192.168.0.203:8091/weather.m3u8"
