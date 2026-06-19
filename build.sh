#!/bin/bash
set -e

APP=MarkVault.app
BUNDLE=dist/$APP
CONTENTS=$BUNDLE/Contents

echo "==> Compiling (release)..."
swift build -c release

echo "==> Assembling .app bundle..."
rm -rf dist
mkdir -p "$CONTENTS/MacOS" "$CONTENTS/Resources"

# Binary
cp .build/release/MarkVault "$CONTENTS/MacOS/MarkVault"

# Plist + PkgInfo — substitute Xcode build variables
cp MarkVault/App/Info.plist "$CONTENTS/Info.plist"
plutil -replace CFBundleExecutable      -string "MarkVault"                  "$CONTENTS/Info.plist"
plutil -replace CFBundleIdentifier      -string "com.aarongoshine.MarkVault" "$CONTENTS/Info.plist"
plutil -replace CFBundleName            -string "MarkVault"                  "$CONTENTS/Info.plist"
plutil -replace CFBundleDevelopmentRegion -string "en"                       "$CONTENTS/Info.plist"
printf 'APPL????' > "$CONTENTS/PkgInfo"

# Compile asset catalog (icon) if images are present
echo "==> Compiling asset catalog..."
actool \
  --output-format human-readable-text \
  --notices --warnings \
  --app-icon AppIcon \
  --enable-on-demand-resources NO \
  --target-device mac \
  --minimum-deployment-target 13.0 \
  --platform macosx \
  --compile "$CONTENTS/Resources" \
  MarkVault/Resources/Assets.xcassets 2>/dev/null || true

echo "==> Code signing (ad-hoc)..."
codesign --force --deep --sign - "$BUNDLE"

echo ""
echo "Built: dist/MarkVault.app"
echo "Run:   open dist/MarkVault.app"
echo "Or:    dist/MarkVault.app/Contents/MacOS/MarkVault path/to/file.md"
