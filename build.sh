#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

dest="${1:-Spinora.app}"
entry=Sources/main.swift
if [[ "$dest" == "--test" ]]; then
  dest=.build/SpinoraTests.app
  entry=Tests/main.swift
fi

contents="$dest/Contents"
mkdir -p "$contents/MacOS" "$contents/Resources"
swiftc -O -swift-version 6 -target arm64-apple-macos14.0 \
  Sources/{AppDelegate,Counter,Language,Monitor,Panel,RollingTotal,Rotor,SMC,Theme}.swift "$entry" \
  -o "$contents/MacOS/Spinora"
cp Info.plist "$contents/"
cp -R Resources/* "$contents/Resources/"
codesign --force --sign - "$dest"
codesign --verify --strict "$dest"

if [[ "$entry" == Tests/main.swift ]]; then
  cd .build
  ./SpinoraTests.app/Contents/MacOS/Spinora
fi
