#!/bin/bash
# Aura macOS App Native Compilation and Packaging Script

set -e

APP_NAME="Aura"
APP_BUNDLE="${APP_NAME}.app"
CONTENTS_DIR="${APP_BUNDLE}/Contents"
MACOS_DIR="${CONTENTS_DIR}/MacOS"
RESOURCES_DIR="${CONTENTS_DIR}/Resources"

echo "=== Building ${APP_NAME}.app ==="

# 1. Recreate bundle directories
echo "Creating application bundle directory structure..."
rm -rf "$APP_BUNDLE"
mkdir -p "$MACOS_DIR"
mkdir -p "$RESOURCES_DIR"

# 2. Compile Swift files
echo "Compiling SwiftUI application using Swift Package Manager..."
swift build -c release

# Copy the compiled binary
cp .build/release/Aura "${MACOS_DIR}/${APP_NAME}"

# 3. Copy resources
echo "Adding assets and icons to Resources..."
if [ -f "AppIcon.icns" ]; then
    cp "AppIcon.icns" "${RESOURCES_DIR}/AppIcon.icns"
else
    echo "Warning: AppIcon.icns not found, skipping."
fi

# 4. Generate Info.plist
echo "Generating Info.plist configuration..."
cat <<EOF > "${CONTENTS_DIR}/Info.plist"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>${APP_NAME}</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon.icns</string>
    <key>CFBundleIdentifier</key>
    <string>co.aura-finance.aura</string>
    <key>CFBundleName</key>
    <string>${APP_NAME}</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
EOF

# 5. Ad-hoc sign the app so it runs locally on macOS (Intel/M1/M2/M3/M4)
echo "Signing the macOS application bundle locally..."
codesign --force --deep --sign - "$APP_BUNDLE"

echo "=== ${APP_NAME}.app built successfully! ==="
echo "You can launch the app by running: open ${APP_BUNDLE}"
