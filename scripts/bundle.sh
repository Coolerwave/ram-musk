#!/bin/bash
# Build a release binary and wrap it in ram-musk.app.
# LSUIElement keeps the app out of the Dock; the binary also sets
# NSApplication.ActivationPolicy.accessory for `swift run`.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"

swift build -c release --product ram-musk

bin="$root/.build/release/ram-musk"
app="$root/ram-musk.app"

rm -rf "$app"
mkdir -p "$app/Contents/MacOS"
cp "$bin" "$app/Contents/MacOS/ram-musk"
chmod +x "$app/Contents/MacOS/ram-musk"

cat > "$app/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleDevelopmentRegion</key>
	<string>en</string>
	<key>CFBundleDisplayName</key>
	<string>ram-musk</string>
	<key>CFBundleExecutable</key>
	<string>ram-musk</string>
	<key>CFBundleIdentifier</key>
	<string>com.arthurmorozik.ram-musk</string>
	<key>CFBundleInfoDictionaryVersion</key>
	<string>6.0</string>
	<key>CFBundleName</key>
	<string>ram-musk</string>
	<key>CFBundlePackageType</key>
	<string>APPL</string>
	<key>CFBundleShortVersionString</key>
	<string>1.0</string>
	<key>CFBundleVersion</key>
	<string>1</string>
	<key>LSMinimumSystemVersion</key>
	<string>14.0</string>
	<key>LSUIElement</key>
	<true/>
	<key>NSHighResolutionCapable</key>
	<true/>
	<key>NSPrincipalClass</key>
	<string>NSApplication</string>
</dict>
</plist>
EOF

if command -v codesign >/dev/null 2>&1; then
  codesign --force --sign - "$app"
fi

printf 'Built %s\nOpen it with: open "%s"\n' "$app" "$app"
