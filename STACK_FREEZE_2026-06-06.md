WeatherStar Stack Freeze

Date: 2026-06-06

Executive Summary

The core project objective has been achieved.

WeatherStar can now be ingested by both Plex and Jellyfin through a stable IPTV pipeline.

Confirmed working:

Dispatcharr preview
Jellyfin playback
Plex Web playback
Plex macOS client playback

Known failure:

Plex Apple TV client playback

This is now considered a client compatibility issue rather than an ingestion or transport issue.

Stable Architecture

WeatherStar Web App
→ Chromium
→ Xvfb (:99)
→ FFmpeg Capture
→ HLS Playlist + Segments
→ HLS-to-TS Proxy
→ Dispatcharr
→ HDHomeRun Emulation
→ Plex / Jellyfin

Current Services
weatherstar-display.service

Purpose:

Runs Xvfb
Launches Chromium
Displays WeatherStar fullscreen

Status:

Stable
Running continuously
weatherstar-ts-stream.service

Purpose:

Captures X11 display
Mixes WeatherStar video with music playlist
Produces HLS output

Status:

Stable
Running continuously
Active Ports

8090
Legacy MPEG-TS stream

8091
HLS server

8092
HLS-to-TS proxy

9191
Dispatcharr

8409
ErsatzTV

34400
Threadfin

WeatherStar URLs

HLS Playlist

http://192.168.0.203:8091/weather.m3u8

M3U Playlist

http://192.168.0.203:8091/weather-channel.m3u

XMLTV Guide

http://192.168.0.203:8091/weatherstar.xml

TS Proxy

http://192.168.0.203:8092/weather.ts

Dispatcharr

Install Location

/srv/3tbgreen/dispatcharr

Web UI

http://192.168.0.203:9191

HDHomeRun Endpoint

http://192.168.0.203:9191/hdhr

Critical Dispatcharr Finding

Dispatcharr did not function correctly until the official AIO environment variables were added.

Required configuration:

environment:

DISPATCHARR_ENV=aio
REDIS_HOST=localhost
CELERY_BROKER_URL=redis://localhost:6379/0
DISPATCHARR_LOG_LEVEL=info

After adding these settings:

Plex could add the tuner
Jellyfin could add the tuner
HDHomeRun endpoints became functional

This was the major breakthrough that enabled successful integration.

XMLTV Guide

Plex requires guide data during DVR setup.

Current guide source:

http://192.168.0.203:8091/weatherstar.xml

Guide contents:

Channel ID 105
WeatherStar
Long-running placeholder programme

Current implementation is sufficient for Plex DVR setup.

HLS Migration

Original architecture:

FFmpeg
→ Direct HTTP MPEG-TS

Result:

VLC worked
IPTV integrations were inconsistent
Difficult to debug

New architecture:

FFmpeg
→ HLS

Result:

More resilient
Easier to inspect
Easier to remux
Better compatibility with downstream systems

The migration to HLS is considered successful.

HLS-to-TS Proxy

File:

hls-to-ts-server.py

Purpose:

Accept HTTP clients
Spawn FFmpeg remux process
Convert HLS into MPEG-TS stream

Critical fixes discovered during development:

HEAD support required
Correct Content-Type required
Proper client disconnect handling required

Without these fixes Dispatcharr preview would fail.

Threadfin Status

Threadfin remains installed.

Status:

Operational
No longer primary architecture

Reason:

Dispatcharr ultimately provided a cleaner and more reliable integration path.

Threadfin should remain available until the new architecture survives reboot testing and additional validation.

Current Playback Matrix

Dispatcharr Preview
PASS

VLC
PASS

Jellyfin
PASS

Plex Web
PASS

Plex macOS Client
PASS

Plex Apple TV
FAIL

Repository State

Latest commit:

5b54717
Add HLS capture pipeline and TS proxy

Recommended tag:

stable-dispatcharr-migration

Files added:

hls-to-ts-server.py

Files modified:

start-capture.sh
Operational Guidance

Do not remove any of the following yet:

Threadfin
Legacy port 8090 stream
HLS output pipeline
HLS-to-TS proxy
Dispatcharr control/testing channels

These components should remain in place until:

Reboot testing is complete
Services are fully systemd-managed
A new stable release is tagged
Primary Lessons Learned
Direct FFmpeg HTTP streaming is fragile.
HLS is a more reliable internal transport format.
Plex ingestion is working.
Dispatcharr is preferable to Threadfin for this project.
Plex requires XMLTV guide data during DVR setup.
The remaining playback issue is isolated to the Plex Apple TV client.

End of freeze document.
