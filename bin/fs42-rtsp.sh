#!/bin/sh
set -eu

# Load environment from repo .env if present
if [ -f "/home/andi/FieldStation42/.env" ]; then
    # shellcheck disable=SC1090
    . "/home/andi/FieldStation42/.env"
fi

# Fallbacks
: "${DISPLAY:=:99}"
VIDEO_SIZE=$(printf "%s" "${XVFB_GEOMETRY:-640x480x24}" | cut -d'x' -f1-2)

# Wait for the X display socket to appear and accept connections
DISP_NO=$(printf "%s" "$DISPLAY" | sed 's/^://')
while [ ! -e "/tmp/.X11-unix/X${DISP_NO}" ] || ! xdpyinfo -display "$DISPLAY" >/dev/null 2>&1; do
    sleep 1
done

exec /usr/bin/ffmpeg -f x11grab -framerate 30 -video_size "$VIDEO_SIZE" -i "$DISPLAY" \
    -f pulse -i default \
    -rtsp_transport tcp -map 0:v -map 1:a \
    -c:v libx264 -preset veryfast -tune zerolatency -pix_fmt yuv420p \
    -c:a aac -b:a 128k -ar 44100 \
    -f rtsp rtsp://192.168.0.253:8554/channel1
