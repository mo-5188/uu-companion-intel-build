#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
bundle="build/ventura/uu伴侣.app"
mkdir -p "$bundle/Contents/MacOS" "$bundle/Contents/Resources" build/ventura/objects
cat > "$bundle/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>com.uu.companion</string>
<key>CFBundleName</key><string>uu伴侣</string>
<key>CFBundleDisplayName</key><string>uu伴侣</string>
<key>CFBundleIconFile</key><string>uucompanion.icns</string>
<key>CFBundleExecutable</key><string>uu-companion</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.2.0</string>
<key>CFBundleVersion</key><string>8</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
<key>LSUIElement</key><true/>
<key>NSMicrophoneUsageDescription</key><string>uu伴侣在远程 Mac 开始录音时使用本机麦克风，并将声音传送到配对的 Mac。</string>
<key>NSLocalNetworkUsageDescription</key><string>uu伴侣通过局域网连接配对的 Mac 并传输麦克风声音。</string>
<key>NSBonjourServices</key><array><string>_uucompanion._tcp</string></array>
</dict></plist>
PLIST
for arch in x86_64 arm64; do
    swiftc -O -swift-version 5 -target "$arch-apple-macos13.0" Sources/Sender.swift -o "build/ventura/objects/uu-sender-$arch"
    swiftc -O -swift-version 5 -target "$arch-apple-macos13.0" Sources/CloudBridge.swift -o "build/ventura/objects/uu-cloud-bridge-$arch"
    swiftc -O -swift-version 5 -D SENDER_ONLY -target "$arch-apple-macos13.0" Sources/CompanionApp.swift Sources/MicrophoneTest.swift Sources/main.swift -o "build/ventura/objects/uu-companion-$arch"
done
for name in uu-sender uu-cloud-bridge uu-companion; do
    lipo -create "build/ventura/objects/$name-x86_64" "build/ventura/objects/$name-arm64" -output "$bundle/Contents/MacOS/$name"
done
cp Assets/uucompanion.icns "$bundle/Contents/Resources/uucompanion.icns"
cp LICENSE LICENSE-MicBridge-MIT.txt THIRD_PARTY_NOTICES.md "$bundle/Contents/Resources/"
codesign --force --deep --sign - "$bundle"
codesign --verify --deep --strict "$bundle"
