#!/bin/zsh
# Builds ScrollFix.app next to this script.
set -e
cd "${0:A:h}"
rm -rf ScrollFix.app
mkdir -p ScrollFix.app/Contents/MacOS
cp Info.plist ScrollFix.app/Contents/
cp -R Resources ScrollFix.app/Contents/
swiftc -Osize -wmo -swift-version 5 -target "$(uname -m)-apple-macosx13.0" *.swift \
    -Xlinker -dead_strip -o ScrollFix.app/Contents/MacOS/ScrollFix
strip -rSTx ScrollFix.app/Contents/MacOS/ScrollFix
# A real identity keeps the Accessibility permission across rebuilds; "-" is ad-hoc.
identity=$(security find-identity -v -p codesigning | awk '/Developer ID Application|Apple Development/ {print $2; exit}')
codesign --force --options runtime --timestamp=none --sign "${identity:--}" ScrollFix.app
