#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="${1:-$ROOT/.build/PalmierPro-Intel.app}"
BIN="$APP/Contents/MacOS/PalmierPro"
PLIST="$APP/Contents/Info.plist"
RESOURCES="$APP/Contents/Resources"
SPARKLE="$APP/Contents/Frameworks/Sparkle.framework/Versions/Current/Sparkle"

fail() {
  echo "error: $*" >&2
  exit 1
}

[ -d "$APP" ] || fail "Intel app bundle not found at $APP"
[ -x "$BIN" ] || fail "missing executable at $BIN"
[ -f "$PLIST" ] || fail "missing Info.plist"
plutil -lint "$PLIST" >/dev/null || fail "invalid Info.plist"

ARCHS="$(xcrun lipo -archs "$BIN")"
[ "$ARCHS" = "x86_64" ] || fail "main executable architectures are '$ARCHS', expected x86_64"

MIN_OS="$(xcrun vtool -show-build "$BIN" | awk '/  minos / { print $2; exit }')"
[ "$MIN_OS" = "15.0" ] || fail "main executable minos is '$MIN_OS', expected 15.0"

PLIST_MIN_OS="$(/usr/libexec/PlistBuddy -c 'Print :LSMinimumSystemVersion' "$PLIST")"
[ "$PLIST_MIN_OS" = "15.0" ] || fail "Info.plist minimum system is '$PLIST_MIN_OS', expected 15.0"

if FEED_URL="$(/usr/libexec/PlistBuddy -c 'Print :SUFeedURL' "$PLIST" 2>/dev/null)"; then
  case "$FEED_URL" in
    *intel*) ;;
    *) fail "Intel app points at a non-Intel Sparkle feed" ;;
  esac
fi

[ ! -e "$RESOURCES/mlx-swift_Cmlx.bundle" ] || fail "Intel app contains forbidden bundled MLX resources"
[ -f "$RESOURCES/palmier-pro.mcpb" ] || fail "missing MCP bundle"
[ -d "$RESOURCES/Fonts" ] || fail "missing fonts"
[ -d "$RESOURCES/Models/BeatThis.mlmodelc" ] || fail "missing beat-detection model"
[ -x "$SPARKLE" ] || fail "missing Sparkle framework executable"
xcrun lipo "$SPARKLE" -verify_arch x86_64 || fail "Sparkle has no x86_64 slice"

SOURCE_METAL_COUNT="$(find "$ROOT/Metal" -type f -name '*.metal' | wc -l | tr -d ' ')"
BUNDLED_METAL_COUNT="$(find "$RESOURCES" -maxdepth 1 -type f -name '*.metallib' | wc -l | tr -d ' ')"
[ "$SOURCE_METAL_COUNT" = "$BUNDLED_METAL_COUNT" ] || fail "Metal resource count is $BUNDLED_METAL_COUNT, expected $SOURCE_METAL_COUNT"

while IFS= read -r source_file; do
  library_name="$(basename "$source_file" .metal).metallib"
  [ -f "$RESOURCES/$library_name" ] || fail "missing Metal library $library_name"
done < <(find "$ROOT/Metal" -type f -name '*.metal' | sort)

otool -l "$BIN" | grep -q '@executable_path/../Frameworks' || fail "missing application Frameworks rpath"
codesign --verify --deep --strict --verbose=2 "$APP" >/dev/null 2>&1 || fail "code signature verification failed"

echo "Intel app validation passed"
echo "  app: $APP"
echo "  executable: x86_64, minos 15.0"
echo "  Metal libraries: $BUNDLED_METAL_COUNT"
echo "  bundled speech: absent"
