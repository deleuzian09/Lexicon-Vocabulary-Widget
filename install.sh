#!/bin/bash
# Builds The Lexicon and installs it in your Applications folder.
set -euo pipefail
cd "$(dirname "$0")"

if ! xcodebuild -version >/dev/null 2>&1; then
  echo "Xcode is required. Install it from the App Store, open it once, then run:"
  echo "  sudo xcode-select -s /Applications/Xcode.app/Contents/Developer"
  exit 1
fi

echo "Building (a few minutes)…"
xcodebuild -project Lexicon.xcodeproj -target Lexicon -configuration Release \
  SYMROOT="$PWD/build" -quiet build

dest="/Applications/Lexicon.app"
if [ -d "$dest" ]; then
  id=$(defaults read "$dest/Contents/Info" CFBundleIdentifier 2>/dev/null || true)
  if [ "$id" != "com.lexiconwidget.app" ]; then
    echo "A different app is already at $dest. Nothing was replaced."
    exit 1
  fi
  rm -rf "$dest"
fi
ditto build/Release/Lexicon.app "$dest"
rm -rf build
open "$dest"
echo "Done. Right-click your desktop → Edit Widgets → search “Lexicon”."
