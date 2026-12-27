#!/bin/bash
set -euo pipefail

# Developer-only harness. It launches a signed copy of the app with a private
# data folder and synthetic fixture folder, never the real Desktop.
#
# Usage: scripts/qa-launch.sh [scenario|none] [light|dark] [1360x860]
# Requires a debug build in dist/ (scripts/build-app.sh debug).

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCENARIO="${1:-none}"
APPEARANCE="${2:-light}"
SIZE="${3:-1360x860}"
SOURCE="${QA_SOURCE_DIR:-$ROOT/qa/fixtures/source}"
STATE="${QA_STATE_DIR:-$ROOT/qa/state}"
QA_APP="$ROOT/qa/截图册 QA.app"

if [ "$SCENARIO" = "none" ]; then SCENARIO=""; fi

pkill -f "$QA_APP/Contents/MacOS/ShotShelf" 2>/dev/null || true
defaults delete com.carl.shotshelf.qa >/dev/null 2>&1 || true
sleep 0.5

rm -rf "$QA_APP"
cp -R "$ROOT/dist/截图册.app" "$QA_APP"
# A separate bundle identifier lets the QA copy run alongside a real installed
# instance without LaunchServices handing us the user's window.
plutil -replace CFBundleIdentifier -string "com.carl.shotshelf.qa" "$QA_APP/Contents/Info.plist"
mkdir -p "$ROOT/.build"
python3 - "$ROOT/.build/qa-env.json" "$SOURCE" "$STATE" "$SCENARIO" "$APPEARANCE" "$SIZE" <<'PY'
import json, sys
path, source, state, scenario, appearance, size = sys.argv[1:]
data = {
    "SHOTSHELF_SOURCE_DIR": source,
    "SHOTSHELF_DATA_DIR": state,
    "SHOTSHELF_APPEARANCE": appearance,
    "SHOTSHELF_QA_SIZE": size,
}
if scenario:
    data["SHOTSHELF_QA_SCENARIO"] = scenario
with open(path, "w", encoding="utf-8") as handle:
    json.dump(data, handle, ensure_ascii=False)
PY
plutil -insert LSEnvironment -json "$(cat "$ROOT/.build/qa-env.json")" "$QA_APP/Contents/Info.plist"
codesign --force --deep --sign - --timestamp=none "$QA_APP" >/dev/null
codesign --verify --deep --strict "$QA_APP"

open -na "$QA_APP"
sleep 1
echo "Launched isolated QA app: scenario=${SCENARIO:-none} appearance=$APPEARANCE size=$SIZE"
echo "Source: $SOURCE"
echo "State:  $STATE"
pgrep -fl "$QA_APP/Contents/MacOS/ShotShelf" || true
