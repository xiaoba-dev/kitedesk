#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
swift build -c release --product KiteDesk
bin="$(swift build -c release --show-bin-path)"
stage="$(mktemp -d .build/community-XXXXXX)"
app="$stage/KiteDesk.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
swift scripts/Icon.swift
iconutil -c icns .build/KiteDesk.iconset -o "$app/Contents/Resources/KiteDesk.icns"
install -m 755 "$bin/KiteDesk" "$app/Contents/MacOS/KiteDesk"
cp Resources/Info.plist "$app/Contents/"
cp Tests/Fixtures/board-c.png "$app/Contents/Resources/Sample.png"
plutil -lint "$app/Contents/Info.plist"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
echo "$PWD/$app"
