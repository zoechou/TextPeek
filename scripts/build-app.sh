#!/usr/bin/env bash
# Builds TextPeek.app (host app + Quick Look extension) without Xcode — only Command Line Tools needed.
#
#   scripts/build-app.sh            # arm64
#   ARCHS="arm64 x86_64" scripts/build-app.sh   # universal (needs Xcode)
#   SIGN_IDENTITY="Developer ID Application: ..." scripts/build-app.sh   # real signing (default: ad-hoc)
set -euo pipefail

cd "$(dirname "$0")/.."
ROOT=$(pwd)

APP_NAME="TextPeek"
BUNDLE_ID="${BUNDLE_ID:-com.zoechou.TextPeek}"
EXT_ID="$BUNDLE_ID.Preview"
VERSION="${VERSION:-$(cat VERSION)}"
BUILD_NUMBER="${BUILD_NUMBER:-1}"
ARCHS="${ARCHS:-arm64}"   # set ARCHS="arm64 x86_64" on a machine with full Xcode for a universal build
SIGN_IDENTITY="${SIGN_IDENTITY:--}"
MIN_MACOS="12.0"

OUT="$ROOT/dist"
APP="$OUT/$APP_NAME.app"
APPEX="$APP/Contents/PlugIns/${APP_NAME}Preview.appex"

echo "==> Building $APP_NAME $VERSION for: $ARCHS"
built=()
for arch in $ARCHS; do
  swift build -c release --triple "$arch-apple-macosx$MIN_MACOS" --product TextPeekApp
  swift build -c release --triple "$arch-apple-macosx$MIN_MACOS" --product TextPeekPreview
  built+=("$(swift build -c release --triple "$arch-apple-macosx$MIN_MACOS" --show-bin-path)")
done

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" "$APPEX/Contents/MacOS"

lipo_or_copy() {  # <product> <dest>
  local inputs=()
  for dir in "${built[@]}"; do inputs+=("$dir/$1"); done
  if [ "${#inputs[@]}" -gt 1 ]; then lipo -create "${inputs[@]}" -output "$2"; else cp "${inputs[0]}" "$2"; fi
}
lipo_or_copy TextPeekApp "$APP/Contents/MacOS/$APP_NAME"
lipo_or_copy TextPeekPreview "$APPEX/Contents/MacOS/${APP_NAME}Preview"

# ---------- Plists ----------
sed -e "s/__BUNDLE_ID__/$BUNDLE_ID/g" -e "s/__VERSION__/$VERSION/g" \
    -e "s/__BUILD__/$BUILD_NUMBER/g" -e "s/__MIN_MACOS__/$MIN_MACOS/g" \
    Resources/App-Info.plist > "$APP/Contents/Info.plist"
sed -e "s/__BUNDLE_ID__/$EXT_ID/g" -e "s/__VERSION__/$VERSION/g" \
    -e "s/__BUILD__/$BUILD_NUMBER/g" -e "s/__MIN_MACOS__/$MIN_MACOS/g" \
    Resources/Preview-Info.plist > "$APPEX/Contents/Info.plist"
plutil -lint "$APP/Contents/Info.plist" "$APPEX/Contents/Info.plist" >/dev/null
if [ -f Resources/AppIcon.icns ]; then cp Resources/AppIcon.icns "$APP/Contents/Resources/"; fi
mkdir -p "$APPEX/Contents/Resources"
cp Resources/vendor/mermaid.min.js Resources/vendor/mermaid.LICENSE "$APPEX/Contents/Resources/"

# ---------- Sign (extension first, then the app) ----------
echo "==> Signing with identity: $SIGN_IDENTITY"
SIGN_FLAGS=(--force --sign "$SIGN_IDENTITY")
[ "$SIGN_IDENTITY" != "-" ] && SIGN_FLAGS+=(--options runtime --timestamp)
codesign "${SIGN_FLAGS[@]}" --entitlements Resources/Preview.entitlements "$APPEX"
codesign "${SIGN_FLAGS[@]}" --entitlements Resources/App.entitlements "$APP"
codesign --verify --deep --strict "$APP"

# ---------- Zip for release ----------
ZIP="$OUT/$APP_NAME-$VERSION.zip"
rm -f "$ZIP"
ditto -c -k --keepParent "$APP" "$ZIP"
echo "==> $APP"
echo "==> $ZIP"
echo "    sha256: $(shasum -a 256 "$ZIP" | cut -d' ' -f1)"
