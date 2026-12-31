#!/bin/zsh
set -euo pipefail
cd "${0:A:h}"
if [[ "$(uname -s)" != Darwin || "$(uname -m)" != arm64 ]]; then
  print -u2 "Namaaz Tracker 1.0 requires an Apple Silicon Mac (macOS 14 or newer)."
  exit 1
fi
SDK="$(/usr/bin/xcrun --sdk macosx --show-sdk-path)"
APP="$PWD/Build/Namaaz Tracker.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
./test.sh
cp Resources/Info.plist "$APP/Contents/Info.plist"
/usr/bin/xcrun swiftc -swift-version 5 -target arm64-apple-macosx14.0 -sdk "$SDK" Sources/PrayerLog.swift Sources/NamaazTrackerApp.swift -o "$APP/Contents/MacOS/NamaazTracker"
/usr/bin/codesign --force --sign - "$APP"
/usr/bin/codesign --verify --strict "$APP"
print "Built: $APP"
print "Ad-hoc signed local build; not notarized. No app installed or launched."
