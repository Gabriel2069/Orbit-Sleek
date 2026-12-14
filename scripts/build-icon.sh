#!/bin/bash
# The approved vector is the only source of shipped icon geometry.
set -euo pipefail
cd "$(dirname "$0")/.."
DEST="${1:-.build/orbit-sleek-branding}"
mkdir -p "$DEST"
MASTER="$DEST/app_icon.png"
TEMP="$(mktemp -d)"
trap 'rm -rf "$TEMP"' EXIT
ICONSET="$TEMP/AppIcon.iconset"
mkdir -p "$ICONSET"
swift scripts/render-sleek-icon.swift branding/orbit-sleek/app-icon.svg "$MASTER"
for size in 16 32 128 256 512; do
    sips -z "$size" "$size" "$MASTER" --out "$ICONSET/icon_${size}x${size}.png" >/dev/null
    double=$((size * 2))
    sips -z "$double" "$double" "$MASTER" --out "$ICONSET/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o "$DEST/AppIcon.icns"
test -s "$DEST/AppIcon.icns"
echo "Generated $DEST/AppIcon.icns from approved Orbit Sleek SVG"
