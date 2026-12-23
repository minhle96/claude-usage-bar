#!/bin/sh
# Build build/ClaudeUsageBar.app. "Scripts/build.sh install" also copies it to ~/Applications.
set -e
cd "$(dirname "$0")/.."
APP=build/ClaudeUsageBar.app
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp Resources/Info.plist "$APP/Contents/"
cp Resources/AppIcon.icns "$APP/Contents/Resources/"
swiftc -O Sources/ClaudeUsageBar/*.swift -o "$APP/Contents/MacOS/ClaudeUsageBar"
codesign --force --sign - "$APP"
if [ "$1" = "install" ]; then
  mkdir -p "$HOME/Applications"
  rm -rf "$HOME/Applications/ClaudeUsageBar.app"
  cp -R "$APP" "$HOME/Applications/"
  echo "Installed to ~/Applications/ClaudeUsageBar.app"
else
  echo "Built $APP"
fi
