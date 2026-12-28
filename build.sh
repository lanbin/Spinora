#!/bin/bash
set -eu
cd "$(dirname "$0")"
dest="${1:-风轮.app}"
mkdir -p "$dest/Contents/MacOS" "$dest/Contents/Resources"
swiftc -O -swift-version 6 -target arm64-apple-macos14.0 ${SWIFT_FLAGS:-} *.swift -o "$dest/Contents/MacOS/FanLog"
cp Info.plist "$dest/Contents/"
cp Bay.png Rotor.png Wake.png "$dest/Contents/Resources/"
codesign --force --sign - "$dest"
