#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_NAME="Timiao"
VERSION="1.0.0"
BUILD_DIR="$ROOT_DIR/.build/release"
DIST_DIR="$ROOT_DIR/dist"
APP_BUNDLE="$DIST_DIR/${APP_NAME}.app"

echo "==> Building ${APP_NAME} (Release, size-optimized)..."
cd "$ROOT_DIR"
if [[ -d "/Applications/Xcode.app/Contents/Developer" ]]; then
    export DEVELOPER_DIR="/Applications/Xcode.app/Contents/Developer"
fi
swift build -c release -Xswiftc -Osize

echo "==> Assembling ${APP_BUNDLE}..."
pkill -x "${APP_NAME}" 2>/dev/null || true
rm -rf "$APP_BUNDLE"
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"

cp "$BUILD_DIR/$APP_NAME" "$APP_BUNDLE/Contents/MacOS/$APP_NAME"
strip -x "$APP_BUNDLE/Contents/MacOS/$APP_NAME" 2>/dev/null || true

# Copy bundled assets directly into Contents/Resources/Resources
cp -R "$ROOT_DIR/Sources/Timiao/Resources" "$APP_BUNDLE/Contents/Resources/Resources"

# Generate AppIcon.icns from Logo.png if sips & iconutil are available
LOGO_PNG="$ROOT_DIR/Sources/Timiao/Resources/Image/Icon/Logo.png"
if [[ -f "$LOGO_PNG" ]] && command -v sips >/dev/null && command -v iconutil >/dev/null; then
    ICONSET_DIR="$(mktemp -d)/AppIcon.iconset"
    mkdir -p "$ICONSET_DIR"
    for size in 16 32 64 128 256 512; do
        sips -z "$size" "$size" "$LOGO_PNG" --out "$ICONSET_DIR/icon_${size}x${size}.png" >/dev/null 2>&1 || true
        double=$((size * 2))
        sips -z "$double" "$double" "$LOGO_PNG" --out "$ICONSET_DIR/icon_${size}x${size}@2x.png" >/dev/null 2>&1 || true
    done
    iconutil -c icns "$ICONSET_DIR" -o "$APP_BUNDLE/Contents/Resources/AppIcon.icns" 2>/dev/null || true
    rm -rf "$(dirname "$ICONSET_DIR")"
fi

# Write Info.plist (LSUIElement=true keeps app in Menu Bar + floating card without Dock clutter)
cat > "$APP_BUNDLE/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>zh_CN</string>
    <key>CFBundleDisplayName</key>
    <string>时喵 Timiao</string>
    <key>CFBundleExecutable</key>
    <string>Timiao</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIdentifier</key>
    <string>com.timiao.cattimer</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>Timiao</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>${VERSION}</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSSupportsAutomaticGraphicsSwitching</key>
    <true/>
</dict>
</plist>
EOF

# Ad-hoc sign so macOS Gatekeeper / local launch runs smoothly
codesign --force --deep --sign - "$APP_BUNDLE" 2>/dev/null || true

# Also create distributable zip
ZIP_PATH="$DIST_DIR/Timiao-macOS-v${VERSION}.zip"
rm -f "$ZIP_PATH"
(cd "$DIST_DIR" && zip -qry "$(basename "$ZIP_PATH")" "${APP_NAME}.app")

echo "==> Done!"
du -sh "$APP_BUNDLE" "$APP_BUNDLE/Contents/MacOS/$APP_NAME" "$ZIP_PATH"
