#!/bin/bash
# Script to convert icon.png into AppIcon.icns for macOS app

set -e

ICON_FILE="icon.png"
ICONSET_DIR="AppIcon.iconset"

if [ ! -f "$ICON_FILE" ]; then
    echo "Error: $ICON_FILE not found."
    exit 1
fi

echo "Creating iconset directory..."
mkdir -p "$ICONSET_DIR"

echo "Generating multi-resolution PNGs..."
sips -s format png -z 16 16     "$ICON_FILE" --out "$ICONSET_DIR/icon_16x16.png" > /dev/null
sips -s format png -z 32 32     "$ICON_FILE" --out "$ICONSET_DIR/icon_16x16@2x.png" > /dev/null
sips -s format png -z 32 32     "$ICON_FILE" --out "$ICONSET_DIR/icon_32x32.png" > /dev/null
sips -s format png -z 64 64     "$ICON_FILE" --out "$ICONSET_DIR/icon_32x32@2x.png" > /dev/null
sips -s format png -z 128 128   "$ICON_FILE" --out "$ICONSET_DIR/icon_128x128.png" > /dev/null
sips -s format png -z 256 256   "$ICON_FILE" --out "$ICONSET_DIR/icon_128x128@2x.png" > /dev/null
sips -s format png -z 256 256   "$ICON_FILE" --out "$ICONSET_DIR/icon_256x256.png" > /dev/null
sips -s format png -z 512 512   "$ICON_FILE" --out "$ICONSET_DIR/icon_256x256@2x.png" > /dev/null
sips -s format png -z 512 512   "$ICON_FILE" --out "$ICONSET_DIR/icon_512x512.png" > /dev/null
sips -s format png -z 1024 1024 "$ICON_FILE" --out "$ICONSET_DIR/icon_512x512@2x.png" > /dev/null

echo "Compiling iconset to .icns format..."
iconutil -c icns "$ICONSET_DIR"

echo "Cleaning up temporary iconset directory..."
rm -rf "$ICONSET_DIR"

echo "Successfully generated AppIcon.icns!"
