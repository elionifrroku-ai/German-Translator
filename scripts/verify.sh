#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if command -v swift >/dev/null 2>&1; then
  echo "==> swift test"
  swift test --parallel
else
  echo "swift is not installed; skipping package tests"
fi
if command -v xcodebuild >/dev/null 2>&1; then
  echo "==> xcodebuild GermanTranslator"
  xcodebuild \
    -project GermanTranslator.xcodeproj \
    -scheme GermanTranslator \
    -destination 'generic/platform=iOS' \
    -configuration Debug \
    CODE_SIGNING_ALLOWED=NO \
    CODE_SIGNING_REQUIRED=NO \
    build
else
  echo "xcodebuild is not available on this machine; Xcode scheme build remains pending"
fi
