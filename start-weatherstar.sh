#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="/srv/3tbgreen/weather-channel"
LOG_DIR="$BASE_DIR/logs"

DISPLAY_ID=":99"
WIDTH="1280"
HEIGHT="720"
WEATHER_URL="https://weatherstar.netbymatt.com/"

mkdir -p "$LOG_DIR"

echo "Stopping old WeatherStar browser, if any..."
pkill -f "chromium.*weatherstar" 2>/dev/null || true

echo "Starting Xvfb if needed..."
if ! pgrep -f "Xvfb $DISPLAY_ID" >/dev/null; then
  Xvfb "$DISPLAY_ID" -screen 0 "${WIDTH}x${HEIGHT}x24" \
    > "$LOG_DIR/xvfb.log" 2>&1 &
  echo $! > "$BASE_DIR/xvfb.pid"
  sleep 2
else
  echo "Xvfb already running on $DISPLAY_ID"
fi

echo "Starting Chromium..."
DISPLAY="$DISPLAY_ID" chromium \
  --disable-gpu \
  --window-size="${WIDTH},${HEIGHT}" \
  "$WEATHER_URL" \
  > "$LOG_DIR/chromium.log" 2>&1 &

echo $! > "$BASE_DIR/chromium.pid"

echo "Waiting for WeatherStar window to finish loading..."
WIN_ID=""

for i in {1..30}; do
  WIN_ID="$(DISPLAY="$DISPLAY_ID" xdotool search --onlyvisible --name 'WeatherStar 4000+' | head -n 1 || true)"
  if [ -n "$WIN_ID" ]; then
    break
  fi
  sleep 1
done

if [ -z "$WIN_ID" ]; then
  echo "ERROR: Could not find loaded WeatherStar Chromium window."
  DISPLAY="$DISPLAY_ID" xdotool search --onlyvisible --class chromium getwindowname 2>/dev/null || true
  exit 1
fi

echo "WeatherStar window ID: $WIN_ID"

echo "Sending fullscreen key..."
DISPLAY="$DISPLAY_ID" xdotool windowfocus "$WIN_ID"
sleep 1
DISPLAY="$DISPLAY_ID" xdotool key f
sleep 2

echo "Moving cursor out of the way..."
DISPLAY="$DISPLAY_ID" xdotool mousemove "$((WIDTH - 1))" "$((HEIGHT - 1))"

echo "WeatherStar display is ready on $DISPLAY_ID at ${WIDTH}x${HEIGHT}."
