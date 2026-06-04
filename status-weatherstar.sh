#!/usr/bin/env bash

echo "Xvfb:"
pgrep -af "Xvfb :99" || echo "not running"

echo
echo "Chromium:"
pgrep -af "chromium.*weatherstar" || echo "not running"

echo
echo "Visible Chromium windows:"
DISPLAY=:99 xdotool search --onlyvisible --class chromium getwindowname 2>/dev/null || echo "none"
