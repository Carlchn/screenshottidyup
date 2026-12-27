#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

mkdir -p .build/tmp .build/clang-module-cache .build/module-cache .build/cache .build/config .build/security dist
export TMPDIR="$ROOT/.build/tmp"
export CLANG_MODULE_CACHE_PATH="$ROOT/.build/clang-module-cache"
export SWIFTPM_MODULECACHE_OVERRIDE="$ROOT/.build/module-cache"

if [ ! -f "$ROOT/Resources/AppIcon.icns" ]; then
    "$ROOT/scripts/build-icns.sh"
fi

APP_NAME="截图册"
APP="$ROOT/dist/${APP_NAME}.app"
CONFIG="${1:-release}"

swift build -c "$CONFIG" --disable-sandbox \
    --scratch-path .build \
    --cache-path .build/cache \
    --config-path .build/config \
    --security-path .build/security

BIN_DIR="$(swift build -c "$CONFIG" --disable-sandbox --scratch-path .build --cache-path .build/cache --config-path .build/config --security-path .build/security --show-bin-path)"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN_DIR/ShotShelf" "$APP/Contents/MacOS/ShotShelf"
cp "$ROOT/Resources/Info.plist" "$APP/Contents/Info.plist"
cp "$ROOT/Resources/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"
printf 'APPL????' > "$APP/Contents/PkgInfo"
chmod 755 "$APP/Contents/MacOS/ShotShelf"
chmod 644 "$APP/Contents/Info.plist" "$APP/Contents/Resources/AppIcon.icns" "$APP/Contents/PkgInfo"
find "$APP" -type d -exec chmod 755 {} +

plutil -lint "$APP/Contents/Info.plist" >/dev/null
codesign --force --deep --sign - --timestamp=none "$APP" >/dev/null
codesign --verify --deep --strict "$APP"
touch "$APP"

echo "Built $APP"
echo "Bundle ID: $(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$APP/Contents/Info.plist")"
echo "Executable: $(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$APP/Contents/Info.plist")"
