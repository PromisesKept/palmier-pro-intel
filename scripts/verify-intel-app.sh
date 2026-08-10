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

EXPECTED_BUNDLE_IDENTIFIER="${INTEL_BUNDLE_IDENTIFIER:-}"
BUNDLE_IDENTIFIER="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$PLIST")"
if [ -n "$EXPECTED_BUNDLE_IDENTIFIER" ] && [ "$BUNDLE_IDENTIFIER" != "$EXPECTED_BUNDLE_IDENTIFIER" ]; then
  fail "bundle identifier is '$BUNDLE_IDENTIFIER', expected '$EXPECTED_BUNDLE_IDENTIFIER'"
fi

FEED_URL="$(/usr/libexec/PlistBuddy -c 'Print :SUFeedURL' "$PLIST" 2>/dev/null || true)"
PUBLIC_KEY="$(/usr/libexec/PlistBuddy -c 'Print :SUPublicEDKey' "$PLIST" 2>/dev/null || true)"
if [ -n "$FEED_URL" ] || [ -n "$PUBLIC_KEY" ]; then
  [ -n "$FEED_URL" ] || fail "Intel app has a Sparkle public key without a feed URL"
  [ -n "$PUBLIC_KEY" ] || fail "Intel app has a Sparkle feed URL without a public key"
  case "$FEED_URL" in
    https://*intel*) ;;
    https://*Intel*) ;;
    *) fail "Intel app points at a non-Intel Sparkle feed" ;;
  esac
  if ! python3 - "$PUBLIC_KEY" <<'PY'
import base64
import binascii
import sys

try:
    key = base64.b64decode(sys.argv[1], validate=True)
except (binascii.Error, ValueError):
    raise SystemExit(1)
raise SystemExit(0 if len(key) == 32 else 1)
PY
  then
    fail "Intel app has an invalid Sparkle Ed25519 public key"
  fi
fi
if [ -n "${INTEL_SPARKLE_FEED_URL:-}" ] && [ "$FEED_URL" != "$INTEL_SPARKLE_FEED_URL" ]; then
  fail "Sparkle feed URL does not match INTEL_SPARKLE_FEED_URL"
fi
if [ -n "${INTEL_SPARKLE_PUBLIC_ED_KEY:-}" ] && [ "$PUBLIC_KEY" != "$INTEL_SPARKLE_PUBLIC_ED_KEY" ]; then
  fail "Sparkle public key does not match INTEL_SPARKLE_PUBLIC_ED_KEY"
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
echo "  bundle identifier: $BUNDLE_IDENTIFIER"
echo "  Metal libraries: $BUNDLED_METAL_COUNT"
echo "  bundled speech: absent"
