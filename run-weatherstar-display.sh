#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="/srv/3tbgreen/weather-channel"
LOG_DIR="$BASE_DIR/logs"
PROFILE_DIR="/tmp/weatherstar-chromium-profile"
DISPLAY_ID=":99"
export DISPLAY="$DISPLAY_ID"
WIDTH="1280"
HEIGHT="720"
WEATHER_URL="https://weatherstar.netbymatt.com/"

mkdir -p "$LOG_DIR"

pkill -f "chromium.*weatherstar" 2>/dev/null || true
pkill -f "Xvfb $DISPLAY_ID" 2>/dev/null || true
rm -rf "$PROFILE_DIR"
mkdir -p "$PROFILE_DIR"

Xvfb "$DISPLAY_ID" -screen 0 "${WIDTH}x${HEIGHT}x24" \
  > "$LOG_DIR/xvfb.log" 2>&1 &

XVFB_PID="$!"

sleep 2

chromium \
  --disable-gpu \
  --no-first-run \
  --no-default-browser-check \
  --disable-session-crashed-bubble \
  --disable-infobars \
  --disable-features=TranslateUI \
  --user-data-dir="$PROFILE_DIR" \
  --disable-crash-reporter \
  --disable-component-update \
  --window-size="${WIDTH},${HEIGHT}" \
  "$WEATHER_URL" \
  > "$LOG_DIR/chromium.log" 2>&1 &

CHROMIUM_PID="$!"

sleep 10

WIN_ID=""

for i in {1..30}; do
  WIN_ID="$(xdotool search --onlyvisible --name 'WeatherStar 4000+' | head -n 1 || true)"
  if [ -n "$WIN_ID" ]; then
    break
  fi
  sleep 1
done

if [ -n "$WIN_ID" ]; then
  echo "WeatherStar window ID: $WIN_ID"
  echo "Sending fullscreen key and hiding cursor..."

  for i in {1..3}; do
    xdotool windowfocus "$WIN_ID" || true
    sleep 1
    xdotool key --window "$WIN_ID" f || true
    sleep 2
    xdotool mousemove "$((WIDTH - 1))" "$((HEIGHT - 1))" || true
    sleep 1
  done
fi

wait "$CHROMIUM_PID"
kill "$XVFB_PID" 2>/dev/null || true
