#!/bin/bash
# Build a release binary and wrap it in RamMusk.app.
# LSUIElement keeps the app out of the Dock; the binary also sets
# NSApplication.ActivationPolicy.accessory for `swift run`.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"

# Universal (arm64 + x86_64) when the toolchain can cross-compile.
# Otherwise ship the host architecture. `--show-bin-path` only prints
# the products directory for those same flags.
bin=""
if swift build -c release --product ram-musk --arch arm64 --arch x86_64; then
  show="$(swift build -c release --product ram-musk --arch arm64 --arch x86_64 --show-bin-path 2>/dev/null | tail -n 1 || true)"
  if [[ -n "$show" && -f "$show/ram-musk" ]]; then
    bin="$show/ram-musk"
  elif [[ -f "$root/.build/apple/Products/Release/ram-musk" ]]; then
    bin="$root/.build/apple/Products/Release/ram-musk"
  fi
fi

if [[ -z "$bin" ]]; then
  echo "Universal build unavailable; building for the host architecture." >&2
  swift build -c release --product ram-musk
  if [[ -f "$root/.build/release/ram-musk" ]]; then
    bin="$root/.build/release/ram-musk"
  else
    show="$(swift build -c release --product ram-musk --show-bin-path 2>/dev/null | tail -n 1 || true)"
    bin="${show}/ram-musk"
  fi
fi

if [[ ! -f "$bin" ]]; then
  echo "Release binary not found." >&2
  exit 1
fi

app="$root/RamMusk.app"

rm -rf "$app" "$root/ram-musk.app"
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
	<string>RamMusk</string>
	<key>CFBundleExecutable</key>
	<string>ram-musk</string>
	<key>CFBundleIdentifier</key>
	<string>com.arthurmorozik.ram-musk</string>
	<key>CFBundleInfoDictionaryVersion</key>
	<string>6.0</string>
	<key>CFBundleName</key>
	<string>RamMusk</string>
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

# Ad-hoc signature (`codesign -s -`). `--force` replaces an older signature.
if command -v codesign >/dev/null 2>&1; then
  codesign --force --sign - "$app"
fi

if command -v lipo >/dev/null 2>&1; then
  lipo -info "$app/Contents/MacOS/ram-musk" || true
fi

printf 'Built %s\nOpen it with: open "%s"\n' "$app" "$app"
