#!/bin/bash
set -euo pipefail

# Usage:
#   scripts/bundle.sh [release|debug] [--intel] # ad-hoc signed dev build
#   scripts/bundle.sh debug --fast              # fastest: skip dSYM + deep sign, just env+build
#   scripts/bundle.sh release --intel --qa-dmg  # local ad-hoc DMG rehearsal
#   scripts/bundle.sh release --sign            # build + Developer ID codesign
#   scripts/bundle.sh release --dist            # build + sign + notarize + staple + DMG

CONFIG="release"
MODE="dev"
PLATFORM="apple-silicon"
CONFIG_WAS_SET=false
MODE_WAS_SET=false
for arg in "$@"; do
  case "$arg" in
    release|debug)
      [ "$CONFIG_WAS_SET" = false ] || { echo "only one build configuration may be specified" >&2; exit 1; }
      CONFIG="$arg"
      CONFIG_WAS_SET=true
      ;;
    --fast|--qa-dmg|--sign|--dist)
      [ "$MODE_WAS_SET" = false ] || { echo "only one bundle mode may be specified" >&2; exit 1; }
      case "$arg" in
        --fast) MODE="fast" ;;
        --qa-dmg) MODE="qa-dmg" ;;
        --sign) MODE="sign" ;;
        --dist) MODE="dist" ;;
      esac
      MODE_WAS_SET=true
      ;;
    --intel)       PLATFORM="intel" ;;
    *) echo "unknown arg: $arg" >&2; exit 1 ;;
  esac
done

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DMG_STAGING=""
DMG_OUTPUT_STAGING=""
MCPB_TEMP_DIR=""
TEMP_ENTITLEMENTS=""

cleanup() {
  if [ -n "$DMG_STAGING" ] && [ -d "$DMG_STAGING" ]; then
    rm -rf "$DMG_STAGING"
  fi
  if [ -n "$DMG_OUTPUT_STAGING" ] && [ -d "$DMG_OUTPUT_STAGING" ]; then
    rm -rf "$DMG_OUTPUT_STAGING"
  fi
  if [ -n "$MCPB_TEMP_DIR" ] && [ -d "$MCPB_TEMP_DIR" ]; then
    rm -rf "$MCPB_TEMP_DIR"
  fi
  if [ -n "$TEMP_ENTITLEMENTS" ]; then
    rm -f "$TEMP_ENTITLEMENTS"
  fi
}
trap cleanup EXIT INT TERM

if [ "$MODE" = "qa-dmg" ] && { [ "$PLATFORM" != "intel" ] || [ "$CONFIG" != "release" ]; }; then
  echo "--qa-dmg requires release --intel" >&2
  exit 1
fi
if { [ "$MODE" = "sign" ] || [ "$MODE" = "dist" ]; } && [ "$CONFIG" != "release" ]; then
  echo "--sign and --dist require a release build" >&2
  exit 1
fi

ENV_FILE=".env"
if [ "$CONFIG" = "release" ] && [ -f "$ROOT/.env.prod" ]; then
  ENV_FILE=".env.prod"
fi
if [ -f "$ROOT/$ENV_FILE" ]; then
  echo "==> Loading $ENV_FILE"
  set -a
  # shellcheck disable=SC1090,SC1091
  . "$ROOT/$ENV_FILE"
  set +a
fi

SIGNING_IDENTITY="${SIGNING_IDENTITY:-Developer ID Application: Palmier, Inc. (MMFLRC7562)}"
NOTARY_PROFILE="${NOTARY_PROFILE:-palmier-notary}"
SENTRY_DSN="${SENTRY_DSN:-}"
POSTHOG_PROJECT_TOKEN="${POSTHOG_PROJECT_TOKEN:-}"
POSTHOG_HOST="${POSTHOG_HOST:-https://us.i.posthog.com}"
PROVISION_PROFILE="${PROVISION_PROFILE:-$ROOT/scripts/Palmier_Pro_Developer_ID.provisionprofile}"
ENTITLEMENTS="$ROOT/scripts/PalmierPro.entitlements"
KEYCHAIN_ACCESS_GROUP="${KEYCHAIN_ACCESS_GROUP:-MMFLRC7562.io.palmier.pro}"
DEVELOPMENT_TEAM="${DEVELOPMENT_TEAM:-MMFLRC7562}"
SPARKLE_KEY_ACCOUNT="${INTEL_SPARKLE_KEY_ACCOUNT:-ed25519}"
RESOURCES="$ROOT/Sources/PalmierPro/Resources"
if [ "$PLATFORM" = "intel" ]; then
  APP="$ROOT/.build/PalmierPro-Intel.app"
  ZIP="$ROOT/.build/PalmierPro-Intel.zip"
  DMG="$ROOT/.build/PalmierPro-Intel.dmg"
else
  APP="$ROOT/.build/PalmierPro.app"
  ZIP="$ROOT/.build/PalmierPro.zip"
  DMG="$ROOT/.build/PalmierPro.dmg"
fi

if [ "$PLATFORM" = "intel" ]; then
  SPARKLE_KEY_ACCOUNT="${INTEL_SPARKLE_KEY_ACCOUNT:-palmier-pro-intel}"
  if { [ -n "${INTEL_SPARKLE_FEED_URL:-}" ] && [ -z "${INTEL_SPARKLE_PUBLIC_ED_KEY:-}" ]; } \
    || { [ -z "${INTEL_SPARKLE_FEED_URL:-}" ] && [ -n "${INTEL_SPARKLE_PUBLIC_ED_KEY:-}" ]; }; then
    echo "!! Intel Sparkle feed URL and public key must be configured together" >&2
    exit 1
  fi
  if [ "$MODE" = "sign" ]; then
    "$ROOT/scripts/check-intel-release.sh" --profile sign
  elif [ "$MODE" = "dist" ]; then
    "$ROOT/scripts/check-intel-release.sh" --profile distribution
  fi
fi

BACKEND_VALUE_COUNT=0
for backend_name in CLERK_PUBLISHABLE_KEY CONVEX_DEPLOYMENT_URL CONVEX_HTTP_URL; do
  [ -z "${!backend_name:-}" ] || BACKEND_VALUE_COUNT=$((BACKEND_VALUE_COUNT + 1))
done
if [ "$BACKEND_VALUE_COUNT" -ne 0 ] && [ "$BACKEND_VALUE_COUNT" -ne 3 ]; then
  echo "!! configure all of CLERK_PUBLISHABLE_KEY, CONVEX_DEPLOYMENT_URL, and CONVEX_HTTP_URL, or leave all three empty" >&2
  exit 1
fi

echo "==> Building ($CONFIG, $PLATFORM)"
if [ "$PLATFORM" = "intel" ]; then
  BUILD_ARGS=(--configuration "$CONFIG" --triple x86_64-apple-macosx15.0)
  if [ "$CONFIG" = "release" ]; then
    BUILD_ARGS+=(--traits ProductionTelemetry)
  fi
  "$ROOT/scripts/build-intel.sh" "$CONFIG"
else
  TRAITS="BundledSpeech"
  if [ "$CONFIG" = "release" ]; then
    TRAITS="$TRAITS,ProductionTelemetry"
  fi
  BUILD_ARGS=(-c "$CONFIG" --traits "$TRAITS")
  swift build "${BUILD_ARGS[@]}"
fi
BIN="$(swift build "${BUILD_ARGS[@]}" --show-bin-path)/PalmierPro"
SPARKLE_FW="$ROOT/.build/artifacts/sparkle/Sparkle/Sparkle.xcframework/macos-arm64_x86_64/Sparkle.framework"

echo "==> Assembling $APP"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" "$APP/Contents/Frameworks"
cp "$BIN" "$APP/Contents/MacOS/PalmierPro"
cp "$RESOURCES/Info.plist" "$APP/Contents/Info.plist"

if [ "$PLATFORM" = "intel" ]; then
  /usr/libexec/PlistBuddy -c "Set :LSMinimumSystemVersion 15.0" "$APP/Contents/Info.plist"
  /usr/libexec/PlistBuddy -c "Delete :SUFeedURL" "$APP/Contents/Info.plist" 2>/dev/null || true
  /usr/libexec/PlistBuddy -c "Delete :SUPublicEDKey" "$APP/Contents/Info.plist" 2>/dev/null || true
  if [ -n "${INTEL_BUNDLE_IDENTIFIER:-}" ]; then
    /usr/libexec/PlistBuddy -c "Set :CFBundleIdentifier $INTEL_BUNDLE_IDENTIFIER" "$APP/Contents/Info.plist"
  fi
  if [ -n "${INTEL_SPARKLE_FEED_URL:-}" ] && [ -n "${INTEL_SPARKLE_PUBLIC_ED_KEY:-}" ]; then
    /usr/libexec/PlistBuddy -c "Add :SUFeedURL string $INTEL_SPARKLE_FEED_URL" "$APP/Contents/Info.plist"
    /usr/libexec/PlistBuddy -c "Add :SUPublicEDKey string $INTEL_SPARKLE_PUBLIC_ED_KEY" "$APP/Contents/Info.plist"
  fi
fi

if [ -n "$SENTRY_DSN" ]; then
  echo "==> Injecting SentryDSN into Info.plist"
  /usr/libexec/PlistBuddy -c "Delete :SentryDSN" "$APP/Contents/Info.plist" 2>/dev/null || true
  /usr/libexec/PlistBuddy -c "Add :SentryDSN string $SENTRY_DSN" "$APP/Contents/Info.plist"
else
  echo "==> SENTRY_DSN not set — telemetry will be a no-op in this build"
fi

if [ -n "$POSTHOG_PROJECT_TOKEN" ]; then
  echo "==> Injecting PostHog analytics config into Info.plist"
  /usr/libexec/PlistBuddy -c "Delete :PostHogProjectToken" "$APP/Contents/Info.plist" 2>/dev/null || true
  /usr/libexec/PlistBuddy -c "Add :PostHogProjectToken string $POSTHOG_PROJECT_TOKEN" "$APP/Contents/Info.plist"
  /usr/libexec/PlistBuddy -c "Delete :PostHogHost" "$APP/Contents/Info.plist" 2>/dev/null || true
  /usr/libexec/PlistBuddy -c "Add :PostHogHost string $POSTHOG_HOST" "$APP/Contents/Info.plist"
else
  echo "==> POSTHOG_PROJECT_TOKEN not set — product analytics will be a no-op in this build"
fi

inject_plist() {
  local key="$1" value="$2"
  if [ -z "$value" ]; then
    echo "!! $key not set in $ENV_FILE — related account features will be unavailable" >&2
    return
  fi
  /usr/libexec/PlistBuddy -c "Delete :$key" "$APP/Contents/Info.plist" 2>/dev/null || true
  /usr/libexec/PlistBuddy -c "Add :$key string $value" "$APP/Contents/Info.plist"
}

echo "==> Injecting backend config into Info.plist"
inject_plist PalmierClerkPublishableKey "${CLERK_PUBLISHABLE_KEY:-}"
inject_plist PalmierConvexDeploymentURL "${CONVEX_DEPLOYMENT_URL:-}"
inject_plist PalmierConvexHttpURL "${CONVEX_HTTP_URL:-}"
cp "$RESOURCES/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"
cp -R "$SPARKLE_FW" "$APP/Contents/Frameworks/Sparkle.framework"

# Flatten SwiftPM's resource bundle into the app's Resources tree.
RES_BUNDLE="$(dirname "$BIN")/PalmierPro_PalmierPro.bundle"
if [ -d "$RES_BUNDLE/Fonts" ]; then
  cp -R "$RES_BUNDLE/Fonts" "$APP/Contents/Resources/"
else
  echo "!! missing Fonts/ in SwiftPM resource bundle at $RES_BUNDLE" >&2
  exit 1
fi

# Ensure the shipped Claude Desktop connector is always up to date with mcpb/ sources.
MCPB_SRC="$ROOT/mcpb"
MCPB_CHECKED_IN="$ROOT/Sources/PalmierPro/Resources/MCPB/palmier-pro.mcpb"
MCPB_TEMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/palmier-mcpb.XXXXXX")"
MCPB_FRESH="$MCPB_TEMP_DIR/palmier-pro.mcpb"
(cd "$MCPB_SRC" && zip -q -X -r "$MCPB_FRESH" manifest.json icon.png server/index.js server/package.json)
MCPB_IS_CURRENT=true
for mcpb_entry in manifest.json icon.png server/index.js server/package.json; do
  if ! unzip -p "$MCPB_CHECKED_IN" "$mcpb_entry" 2>/dev/null \
    | diff -q - <(unzip -p "$MCPB_FRESH" "$mcpb_entry") >/dev/null 2>&1; then
    MCPB_IS_CURRENT=false
  fi
done
if [ "$MCPB_IS_CURRENT" != true ]; then
  echo "!! checked-in palmier-pro.mcpb is stale; rebuild and commit it before bundling" >&2
  exit 1
fi
cp "$MCPB_FRESH" "$APP/Contents/Resources/palmier-pro.mcpb"
rm -rf "$MCPB_TEMP_DIR"
MCPB_TEMP_DIR=""
if [ -d "$RES_BUNDLE/Images" ]; then
  cp -R "$RES_BUNDLE/Images" "$APP/Contents/Resources/"
fi
# .lproj folders must live at the bundle root for macOS to resolve them —
# flatten out of Resources/Localization/ even though that's just an org folder.
if [ -d "$RES_BUNDLE/Localization" ]; then
  for locale_dir in "$RES_BUNDLE/Localization"/*.lproj; do
    [ -d "$locale_dir" ] && cp -R "$locale_dir" "$APP/Contents/Resources/"
  done
else
  echo "!! missing Localization/ in SwiftPM resource bundle at $RES_BUNDLE" >&2
  exit 1
fi
if [ -d "$RES_BUNDLE/Changelog" ]; then
  cp -R "$RES_BUNDLE/Changelog" "$APP/Contents/Resources/"
else
  echo "!! missing Changelog/ in SwiftPM resource bundle at $RES_BUNDLE" >&2
  exit 1
fi
if [ -d "$RES_BUNDLE/Models" ]; then
  cp -R "$RES_BUNDLE/Models" "$APP/Contents/Resources/"
else
  echo "!! missing Models/ in SwiftPM resource bundle at $RES_BUNDLE" >&2
  exit 1
fi

if ! ls "$RES_BUNDLE"/*.metallib >/dev/null 2>&1; then
  echo "!! no .metallib in SwiftPM resource bundle at $RES_BUNDLE — Metal effects would be missing" >&2
  exit 1
fi
cp "$RES_BUNDLE"/*.metallib "$APP/Contents/Resources/"

if [ "$PLATFORM" != "intel" ]; then
  MLX_METALLIB="$ROOT/.build/$CONFIG/mlx.metallib"
  if [ ! -f "$MLX_METALLIB" ]; then
    echo "==> Building MLX metallib ($CONFIG)"
    BUILD_DIR="$ROOT/.build" "$ROOT/.build/checkouts/speech-swift/scripts/build_mlx_metallib.sh" "$CONFIG"
  fi
  if [ ! -f "$MLX_METALLIB" ]; then
    echo "!! missing $MLX_METALLIB — on-device speech features (VAD, speaker ID) would die silently" >&2
    exit 1
  fi
  mkdir -p "$APP/Contents/Resources/mlx-swift_Cmlx.bundle"
  cp "$MLX_METALLIB" "$APP/Contents/Resources/mlx-swift_Cmlx.bundle/default.metallib"
fi

install_name_tool -add_rpath "@executable_path/../Frameworks" "$APP/Contents/MacOS/PalmierPro"
touch "$APP"

if [ "$MODE" = "fast" ]; then
  echo "==> Codesigning main app with $SIGNING_IDENTITY (no timestamp, no helpers)"
  codesign --force --sign "$SIGNING_IDENTITY" "$APP"
  codesign --verify --deep --strict --verbose=2 "$APP"
  echo "==> Done: $APP (fast mode — stable identity, no dSYM)"
  exit 0
fi

if [ "$PLATFORM" = "intel" ]; then
  DSYM="$ROOT/.build/PalmierPro-Intel.dSYM"
else
  DSYM="$ROOT/.build/PalmierPro.dSYM"
fi
echo "==> Generating dSYM"
rm -rf "$DSYM"
dsymutil "$APP/Contents/MacOS/PalmierPro" -o "$DSYM"

upload_dsyms() {
  if [ -z "${SENTRY_AUTH_TOKEN:-}" ] || [ -z "${SENTRY_ORG:-}" ] || [ -z "${SENTRY_PROJECT:-}" ]; then
    echo "==> Sentry creds not set — skipping dSYM upload"
    return
  fi
  if ! command -v sentry-cli >/dev/null 2>&1; then
    echo "!! sentry-cli not found in PATH — skipping dSYM upload"
    return
  fi
  echo "==> Uploading dSYM to Sentry"
  sentry-cli debug-files upload --include-sources "$DSYM" || echo "!! sentry-cli upload failed (continuing)"
}

build_dmg() {
  local volume_name temporary_dmg
  DMG_STAGING="$(mktemp -d "${TMPDIR:-/tmp}/palmier-intel-dmg.XXXXXX")"
  DMG_OUTPUT_STAGING="$(mktemp -d "$ROOT/.build/.palmier-dmg.XXXXXX")"
  temporary_dmg="$DMG_OUTPUT_STAGING/$(basename "$DMG")"
  volume_name="PalmierPro"
  if [ "$PLATFORM" = "intel" ]; then
    volume_name="PalmierPro Intel"
  fi
  cp -R "$APP" "$DMG_STAGING/PalmierPro.app"
  ln -s /Applications "$DMG_STAGING/Applications"
  cp "$RESOURCES/AppIcon.icns" "$DMG_STAGING/.VolumeIcon.icns"
  hdiutil create \
    -volname "$volume_name" \
    -srcfolder "$DMG_STAGING" \
    -ov -format UDZO \
    "$temporary_dmg"
  mv -f "$temporary_dmg" "$DMG"
  rm -rf "$DMG_STAGING"
  DMG_STAGING=""
  rm -rf "$DMG_OUTPUT_STAGING"
  DMG_OUTPUT_STAGING=""
}

if [ "$MODE" = "dev" ] || [ "$MODE" = "qa-dmg" ]; then
  echo "==> Ad-hoc signing dev app"
  codesign --force --deep --sign - "$APP"
  codesign --verify --strict --verbose=2 "$APP"
  upload_dsyms
  if [ "$MODE" = "qa-dmg" ]; then
    echo "==> Building local QA DMG"
    build_dmg
    codesign --force --sign - "$DMG"
    hdiutil verify "$DMG"
    "$ROOT/scripts/verify-intel-distribution.sh" --qa "$DMG"
    echo "==> Done: $DMG (ad-hoc QA artifact; do not distribute)"
  else
    echo "==> Done: $APP (ad-hoc signed)"
  fi
  exit 0
fi

echo "==> Codesigning nested Sparkle helpers"
SPARKLE_CURRENT="$APP/Contents/Frameworks/Sparkle.framework/Versions/Current"
for helper in \
    "$SPARKLE_CURRENT/Autoupdate" \
    "$SPARKLE_CURRENT/Updater.app/Contents/MacOS/Updater" \
    "$SPARKLE_CURRENT/Updater.app" \
    "$SPARKLE_CURRENT/XPCServices/Downloader.xpc/Contents/MacOS/Downloader" \
    "$SPARKLE_CURRENT/XPCServices/Downloader.xpc" \
    "$SPARKLE_CURRENT/XPCServices/Installer.xpc/Contents/MacOS/Installer" \
    "$SPARKLE_CURRENT/XPCServices/Installer.xpc"; do
  [ -e "$helper" ] && codesign --force --options runtime --timestamp --sign "$SIGNING_IDENTITY" "$helper"
done

echo "==> Codesigning Sparkle framework"
codesign --force --options runtime --timestamp \
  --sign "$SIGNING_IDENTITY" \
  "$APP/Contents/Frameworks/Sparkle.framework"

SIGNING_ENTITLEMENTS="$ENTITLEMENTS"
if [ "$PLATFORM" = "intel" ]; then
  if [ -n "${INTEL_KEYCHAIN_ACCESS_GROUP:-}" ]; then
    TEMP_ENTITLEMENTS="$(mktemp "${TMPDIR:-/tmp}/palmier-intel-entitlements.XXXXXX")"
    cp "$ENTITLEMENTS" "$TEMP_ENTITLEMENTS"
    /usr/libexec/PlistBuddy -c "Set :keychain-access-groups:0 $INTEL_KEYCHAIN_ACCESS_GROUP" "$TEMP_ENTITLEMENTS"
    /usr/libexec/PlistBuddy -c "Set :com.apple.application-identifier $DEVELOPMENT_TEAM.$INTEL_BUNDLE_IDENTIFIER" "$TEMP_ENTITLEMENTS"
    /usr/libexec/PlistBuddy -c "Set :com.apple.developer.team-identifier $DEVELOPMENT_TEAM" "$TEMP_ENTITLEMENTS"
    SIGNING_ENTITLEMENTS="$TEMP_ENTITLEMENTS"
    cp "$INTEL_PROVISION_PROFILE" "$APP/Contents/embedded.provisionprofile"
    inject_plist PalmierClerkKeychainAccessGroup "$INTEL_KEYCHAIN_ACCESS_GROUP"
  else
    SIGNING_ENTITLEMENTS=""
    /usr/libexec/PlistBuddy -c "Delete :PalmierClerkKeychainAccessGroup" "$APP/Contents/Info.plist" 2>/dev/null || true
  fi
else
  echo "==> Embedding provisioning profile + keychain access group"
  if [ ! -f "$PROVISION_PROFILE" ]; then
    echo "!! provisioning profile not found at $PROVISION_PROFILE" >&2
    exit 1
  fi
  cp "$PROVISION_PROFILE" "$APP/Contents/embedded.provisionprofile"
  inject_plist PalmierClerkKeychainAccessGroup "$KEYCHAIN_ACCESS_GROUP"
fi

echo "==> Codesigning main app"
if [ -n "$SIGNING_ENTITLEMENTS" ]; then
  codesign --force --options runtime --timestamp \
    --entitlements "$SIGNING_ENTITLEMENTS" \
    --sign "$SIGNING_IDENTITY" \
    "$APP"
else
  codesign --force --options runtime --timestamp \
    --sign "$SIGNING_IDENTITY" \
    "$APP"
fi
if [ -n "$TEMP_ENTITLEMENTS" ]; then
  rm -f "$TEMP_ENTITLEMENTS"
  TEMP_ENTITLEMENTS=""
fi
codesign --verify --strict --verbose=2 "$APP"

if [ "$MODE" = "sign" ]; then
  echo "==> Done: $APP (signed, not notarized)"
  exit 0
fi

echo "==> Zipping .app for notarization"
rm -f "$ZIP"
/usr/bin/ditto -c -k --keepParent "$APP" "$ZIP"

echo "==> Submitting to Apple notary (this can take several minutes)"
xcrun notarytool submit "$ZIP" \
  --keychain-profile "$NOTARY_PROFILE" \
  --wait

echo "==> Stapling ticket to .app"
xcrun stapler staple "$APP"
rm -f "$ZIP"

echo "==> Building DMG"
build_dmg

echo "==> Codesigning DMG"
codesign --force --timestamp --sign "$SIGNING_IDENTITY" "$DMG"

echo "==> Submitting DMG to notary"
xcrun notarytool submit "$DMG" \
  --keychain-profile "$NOTARY_PROFILE" \
  --wait

echo "==> Stapling DMG"
xcrun stapler staple "$DMG"

if [ "$PLATFORM" = "intel" ]; then
  "$ROOT/scripts/verify-intel-distribution.sh" --production "$DMG"
fi

upload_dsyms

echo "==> Signing DMG with Sparkle EdDSA key"
if [ "$PLATFORM" = "intel" ]; then
  SPARKLE_SIG="$("$ROOT/.build/artifacts/sparkle/Sparkle/bin/sign_update" --account "$SPARKLE_KEY_ACCOUNT" "$DMG")"
else
  SPARKLE_SIG="$("$ROOT/.build/artifacts/sparkle/Sparkle/bin/sign_update" "$DMG")"
fi

echo ""
echo "==> Done"
echo "   App: $APP"
echo "   DMG: $DMG"
echo ""
echo "Sparkle signature for appcast entry:"
echo "  $SPARKLE_SIG"
echo ""
echo "Add an <item> to appcast.xml with:"
echo "  - version, shortVersionString from Info.plist"
echo "  - url pointing at the GitHub Release download"
echo "  - length=$(stat -f%z "$DMG")"
echo "  - the sparkle:edSignature from above"
