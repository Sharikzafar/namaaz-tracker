#!/bin/zsh
set -euo pipefail
cd "${0:A:h}"
if [[ "$(uname -s)" != Darwin || "$(uname -m)" != arm64 ]]; then
  print -u2 "This test script targets Apple Silicon macOS."
  exit 1
fi
SDK="$(/usr/bin/xcrun --sdk macosx --show-sdk-path)"
mkdir -p Build
/usr/bin/xcrun swiftc -swift-version 5 -target arm64-apple-macosx14.0 -sdk "$SDK" Sources/PrayerLog.swift Sources/ModelTests.swift -o Build/ModelTests
./Build/ModelTests
