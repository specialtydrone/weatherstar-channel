# WeatherStar IPTV Channel

Custom WeatherStar 4000-style IPTV channel for Plex, powered by Chromium, Xvfb, FFmpeg, and Threadfin.

---

## Overview

This system:

- Runs WeatherStar in headless Chromium
- Displays it on a virtual X display (`:99`)
- Captures the display using FFmpeg
- Mixes in background music from a playlist
- Encodes H.264 video + AAC audio
- Serves an MPEG-TS stream on port 8090
- Exposes the channel to Plex via Threadfin

---

## Stream URL

Direct stream:

http://192.168.0.203:8090/weather.ts

Threadfin Channel:

104 - WeatherStar

---

## Services

### WeatherStar Display

Creates:

- Xvfb display `:99`
- Chromium browser
- Fullscreen WeatherStar page

Status:

```bash
sudo systemctl status weatherstar-display.service
```

Restart:

```bash
sudo systemctl restart weatherstar-display.service
```

---

### WeatherStar Stream

Captures the display and combines it with music.

Status:

```bash
sudo systemctl status weatherstar-ts-stream.service
```

Restart:

```bash
sudo systemctl restart weatherstar-ts-stream.service
```

---

## Restart Everything

If something looks wrong:

```bash
sudo systemctl restart weatherstar-display.service
sleep 20
sudo systemctl restart weatherstar-ts-stream.service
```

---

## Verification

Check services:

```bash
systemctl status weatherstar-display.service --no-pager
systemctl status weatherstar-ts-stream.service --no-pager
```

Check listening port:

```bash
ss -tlnp | grep 8090
```

Expected:

```text
LISTEN 0 1 0.0.0.0:8090
```

Verify stream:

```bash
ffprobe http://127.0.0.1:8090/weather.ts
```

Quick test in VLC:

```text
http://192.168.0.203:8090/weather.ts
```

---

## Project Structure

```text
weather-channel/
├── music/
├── playlist.txt
├── README.md
│
├── run-weatherstar-display.sh
├── run-ts-stream.sh
│
├── start-weatherstar.sh
├── stop-weatherstar.sh
├── status-weatherstar.sh
│
├── start-ts-stream.sh
├── stop-ts-stream.sh
├── status-ts-stream.sh
│
├── start-hls-server.sh
├── stop-hls-server.sh
├── status-hls-server.sh
│
├── start-capture.sh
├── stop-capture.sh
├── status-capture.sh
│
└── systemd/
```

---

## Systemd Services

Display:

```text
weatherstar-display.service
```

Stream:

```text
weatherstar-ts-stream.service
```

Both services are enabled at boot.

Verify:

```bash
systemctl is-enabled weatherstar-display.service
systemctl is-enabled weatherstar-ts-stream.service
```

Expected:

```text
enabled
enabled
```

---

## Known Good Git History

```text
8efe1b4  First stable WeatherStar IPTV channel
4a3713a  Harden startup timing and Chromium recovery
61af664  Use fresh Chromium profile on display startup
```

Show history:

```bash
git log --oneline
```

Create recovery tag:

```bash
git tag stable-2026-06-04
```

---

## Recovery

### Stream is black

```bash
sudo systemctl restart weatherstar-display.service
sleep 20
sudo systemctl restart weatherstar-ts-stream.service
```

### Audio missing

```bash
sudo systemctl restart weatherstar-ts-stream.service
```

### WeatherStar not fullscreen

```bash
sudo systemctl restart weatherstar-display.service
sleep 20
sudo systemctl restart weatherstar-ts-stream.service
```

### Check logs

Display:

```bash
journalctl -u weatherstar-display.service -n 100
```

Stream:

```bash
journalctl -u weatherstar-ts-stream.service -n 100
```

---

## Future Improvements

- Docker containerization
- NVIDIA NVENC encoding
- Intel Quick Sync encoding
- Multiple custom channels
- Automatic health monitoring
- Threadfin replacement
- Local XMLTV generation

---

## Notes

Current configuration has been tested for:

- Service restart recovery
- Stream restart recovery
- Display restart recovery
- Full machine reboot recovery
- Plex playback recovery
- Chromium crash-session recovery
- Fullscreen initialization
- Cursor hiding

Status: Stable
