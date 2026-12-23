#!/bin/sh
# Regenerate Resources/AppIcon.icns from Scripts/make_icon.swift.
set -e
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
swiftc "$ROOT/Scripts/make_icon.swift" -o "$TMP/make_icon"
(cd "$TMP" && ./make_icon)
mkdir "$TMP/AppIcon.iconset"
for s in 16 32 128 256 512; do
  sips -z $s $s "$TMP/icon_1024.png" --out "$TMP/AppIcon.iconset/icon_${s}x${s}.png" >/dev/null
  sips -z $((s*2)) $((s*2)) "$TMP/icon_1024.png" --out "$TMP/AppIcon.iconset/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns "$TMP/AppIcon.iconset" -o "$ROOT/Resources/AppIcon.icns"
rm -rf "$TMP"
echo "Wrote Resources/AppIcon.icns"
