#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
MODE=""

case "${1:-}" in
  --qa|--production) MODE="${1#--}"; shift ;;
  *) echo "usage: $0 [--qa|--production] [path/to/PalmierPro-Intel.dmg]" >&2; exit 1 ;;
esac

DMG="${1:-$ROOT/.build/PalmierPro-Intel.dmg}"
if [ $# -gt 1 ]; then
  echo "usage: $0 [--qa|--production] [path/to/PalmierPro-Intel.dmg]" >&2
  exit 1
fi

fail() {
  echo "error: $*" >&2
  exit 1
}

[ -f "$DMG" ] || fail "Intel DMG not found at $DMG"
[ "$(basename "$DMG")" = "PalmierPro-Intel.dmg" ] || fail "Intel artifact must be named PalmierPro-Intel.dmg"
hdiutil verify "$DMG" >/dev/null || fail "DMG verification failed"
codesign --verify --verbose=2 "$DMG" >/dev/null 2>&1 || fail "DMG code signature verification failed"

MOUNT_POINT="$(mktemp -d "${TMPDIR:-/tmp}/palmier-intel-mount.XXXXXX")"
MOUNTED=false
cleanup() {
  if [ "$MOUNTED" = true ]; then
    if ! hdiutil detach "$MOUNT_POINT" -quiet >/dev/null 2>&1; then
      hdiutil detach "$MOUNT_POINT" -force -quiet >/dev/null 2>&1 \
        || echo "warning: could not detach $MOUNT_POINT" >&2
    fi
  fi
  rmdir "$MOUNT_POINT" >/dev/null 2>&1 || true
}
trap cleanup EXIT INT TERM

hdiutil attach "$DMG" -readonly -nobrowse -mountpoint "$MOUNT_POINT" -quiet
MOUNTED=true
APP="$MOUNT_POINT/PalmierPro.app"
[ -d "$APP" ] || fail "DMG does not contain PalmierPro.app"
[ -L "$MOUNT_POINT/Applications" ] || fail "DMG does not contain the Applications link"
[ "$(readlink "$MOUNT_POINT/Applications")" = "/Applications" ] || fail "Applications link has an unexpected target"
"$ROOT/scripts/verify-intel-app.sh" "$APP"

if [ "$MODE" = "production" ]; then
  for name in DEVELOPMENT_TEAM INTEL_BUNDLE_IDENTIFIER INTEL_SPARKLE_FEED_URL INTEL_SPARKLE_PUBLIC_ED_KEY; do
    [ -n "${!name:-}" ] || fail "$name is required for production verification"
  done

  SIGNATURE_INFO="$(codesign -dvvv "$APP" 2>&1)"
  echo "$SIGNATURE_INFO" | grep -q '^Authority=Developer ID Application:' || fail "app is not Developer ID signed"
  echo "$SIGNATURE_INFO" | grep -q "^TeamIdentifier=$DEVELOPMENT_TEAM$" || fail "app Team ID does not match DEVELOPMENT_TEAM"
  echo "$SIGNATURE_INFO" | grep -q 'flags=.*runtime' || fail "app is not signed with hardened runtime"
  [ -f "$APP/Contents/embedded.provisionprofile" ] || [ -z "${INTEL_KEYCHAIN_ACCESS_GROUP:-}" ] \
    || fail "custom keychain access group has no embedded provisioning profile"

  xcrun stapler validate "$APP" >/dev/null 2>&1 || fail "app has no valid stapled notarization ticket"
  xcrun stapler validate "$DMG" >/dev/null 2>&1 || fail "DMG has no valid stapled notarization ticket"
  spctl --assess --type execute --verbose=2 "$APP" >/dev/null 2>&1 || fail "Gatekeeper rejected the app"
  spctl --assess --type open --context context:primary-signature --verbose=2 "$DMG" >/dev/null 2>&1 \
    || fail "Gatekeeper rejected the DMG"
fi

echo "Intel distribution validation passed"
echo "  artifact: $DMG"
echo "  mode: $MODE"
echo "  app architecture: x86_64"
echo "  deployment target: macOS 15.0"
