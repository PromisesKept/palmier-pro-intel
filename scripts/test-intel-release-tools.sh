#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TEMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/palmier-intel-release-tests.XXXXXX")"
trap 'rm -rf "$TEMP_DIR"' EXIT INT TERM

for script in \
  "$ROOT/scripts/bundle.sh" \
  "$ROOT/scripts/check-intel-release.sh" \
  "$ROOT/scripts/release-intel.sh" \
  "$ROOT/scripts/smoke-intel-dmg.sh" \
  "$ROOT/scripts/test-intel-release-tools.sh" \
  "$ROOT/scripts/verify-intel-app.sh" \
  "$ROOT/scripts/verify-intel-distribution.sh"; do
  bash -n "$script"
done

PYTHONPYCACHEPREFIX="$TEMP_DIR/pycache" python3 -m py_compile "$ROOT/scripts/intel-appcast.py"
python3 "$ROOT/scripts/intel-appcast.py" verify "$ROOT/appcast-intel.xml" --allow-empty

APPCAST="$TEMP_DIR/appcast-intel.xml"
DMG="$TEMP_DIR/PalmierPro-Intel.dmg"
REPOSITORY="PromisesKept/palmier-pro-intel"
cp "$ROOT/appcast-intel.xml" "$APPCAST"
printf 'intel-dmg-fixture' >"$DMG"
SIGNATURE="$(python3 - <<'PY'
import base64
print(base64.b64encode(bytes(64)).decode())
PY
)"
LENGTH="$(stat -f%z "$DMG")"
URL="https://github.com/$REPOSITORY/releases/download/intel-v1.2.3/PalmierPro-Intel.dmg"

python3 "$ROOT/scripts/intel-appcast.py" add "$APPCAST" \
  --version 1.2.3 \
  --build 77 \
  --pub-date "Mon, 10 Aug 2026 10:00:00 +0300" \
  --url "$URL" \
  --length "$LENGTH" \
  --signature "$SIGNATURE" \
  --expected-repository "$REPOSITORY"
python3 "$ROOT/scripts/intel-appcast.py" verify "$APPCAST" \
  --dmg "$DMG" \
  --expected-url "$URL" \
  --expected-repository "$REPOSITORY"
python3 "$ROOT/scripts/intel-appcast.py" show "$APPCAST" \
  --version 1.2.3 \
  --expected-repository "$REPOSITORY" | grep -q '"build": 77'

if python3 "$ROOT/scripts/intel-appcast.py" add "$APPCAST" \
  --version 1.2.4 \
  --build 77 \
  --pub-date "Mon, 10 Aug 2026 10:01:00 +0300" \
  --url "$URL" \
  --length "$LENGTH" \
  --signature "$SIGNATURE" >/dev/null 2>&1; then
  echo "error: duplicate Sparkle build was accepted" >&2
  exit 1
fi

INVALID_APPCAST="$TEMP_DIR/invalid-appcast-intel.xml"
cp "$ROOT/appcast-intel.xml" "$INVALID_APPCAST"
if python3 "$ROOT/scripts/intel-appcast.py" add "$INVALID_APPCAST" \
  --version 1.2.3 \
  --build 77 \
  --pub-date "Mon, 10 Aug 2026 10:00:00 +0300" \
  --url "https://github.com/example/releases/download/v1.2.3/PalmierPro.dmg" \
  --length "$LENGTH" \
  --signature "$SIGNATURE" >/dev/null 2>&1; then
  echo "error: Apple-silicon DMG URL was accepted by the Intel feed" >&2
  exit 1
fi

if python3 "$ROOT/scripts/intel-appcast.py" verify "$APPCAST" \
  --expected-repository "example/wrong-repository" >/dev/null 2>&1; then
  echo "error: appcast accepted a mismatched release repository" >&2
  exit 1
fi

cp "$ROOT/appcast-intel.xml" "$TEMP_DIR/no-timezone-appcast.xml"
if python3 "$ROOT/scripts/intel-appcast.py" add "$TEMP_DIR/no-timezone-appcast.xml" \
  --version 1.2.3 \
  --build 77 \
  --pub-date "Mon, 10 Aug 2026 10:00:00" \
  --url "$URL" \
  --length "$LENGTH" \
  --signature "$SIGNATURE" >/dev/null 2>&1; then
  echo "error: appcast accepted a pubDate without a timezone" >&2
  exit 1
fi

SIGN_PREFLIGHT_LOG="$TEMP_DIR/sign-preflight.log"
if env \
  INTEL_RELEASE_SKIP_ENV=1 \
  SIGNING_IDENTITY="Developer ID Application: Intel Review (ABCDEFGHIJ)" \
  DEVELOPMENT_TEAM="ABCDEFGHIJ" \
  INTEL_BUNDLE_IDENTIFIER="com.example.palmier-pro-intel" \
  "$ROOT/scripts/check-intel-release.sh" --profile sign >"$SIGN_PREFLIGHT_LOG" 2>&1; then
  echo "error: sign preflight unexpectedly found the dummy identity" >&2
  exit 1
fi
grep -q 'code-signing identity is unavailable' "$SIGN_PREFLIGHT_LOG"
for forbidden_requirement in NOTARY_PROFILE INTEL_SPARKLE_FEED_URL CLERK_PUBLISHABLE_KEY CONVEX_DEPLOYMENT_URL CONVEX_HTTP_URL; do
  if grep -q "$forbidden_requirement is required" "$SIGN_PREFLIGHT_LOG"; then
    echo "error: sign-only preflight required $forbidden_requirement" >&2
    exit 1
  fi
done

PARTIAL_BACKEND_LOG="$TEMP_DIR/partial-backend.log"
if env \
  INTEL_RELEASE_SKIP_ENV=1 \
  SIGNING_IDENTITY="Developer ID Application: Intel Review (ABCDEFGHIJ)" \
  DEVELOPMENT_TEAM="ABCDEFGHIJ" \
  INTEL_BUNDLE_IDENTIFIER="com.example.palmier-pro-intel" \
  CLERK_PUBLISHABLE_KEY="configured-alone" \
  "$ROOT/scripts/check-intel-release.sh" --profile sign >"$PARTIAL_BACKEND_LOG" 2>&1; then
  echo "error: partial Palmier Cloud configuration was accepted" >&2
  exit 1
fi
grep -q 'leave all of them empty for an editor-only release' "$PARTIAL_BACKEND_LOG"

WRONG_FEED_LOG="$TEMP_DIR/wrong-feed.log"
if env \
  INTEL_RELEASE_SKIP_ENV=1 \
  SIGNING_IDENTITY="Developer ID Application: Intel Review (ABCDEFGHIJ)" \
  DEVELOPMENT_TEAM="ABCDEFGHIJ" \
  INTEL_BUNDLE_IDENTIFIER="com.example.palmier-pro-intel" \
  NOTARY_PROFILE="dummy-notary-profile" \
  INTEL_RELEASE_REPOSITORY="$REPOSITORY" \
  INTEL_RELEASE_BRANCH="main" \
  INTEL_SPARKLE_FEED_URL="https://example.com/appcast-intel.xml" \
  INTEL_SPARKLE_PUBLIC_ED_KEY="AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=" \
  "$ROOT/scripts/check-intel-release.sh" --profile distribution >"$WRONG_FEED_LOG" 2>&1; then
  echo "error: distribution preflight accepted a non-canonical Intel feed URL" >&2
  exit 1
fi
grep -q "INTEL_SPARKLE_FEED_URL must equal https://raw.githubusercontent.com/$REPOSITORY/main/appcast-intel.xml" "$WRONG_FEED_LOG"

if "$ROOT/scripts/bundle.sh" debug --intel --dist >"$TEMP_DIR/debug-dist.log" 2>&1; then
  echo "error: debug Intel distribution mode was accepted" >&2
  exit 1
fi
grep -q -- '--sign and --dist require a release build' "$TEMP_DIR/debug-dist.log"

if "$ROOT/scripts/bundle.sh" release --intel --sign --dist >"$TEMP_DIR/conflicting-mode.log" 2>&1; then
  echo "error: conflicting bundle modes were accepted" >&2
  exit 1
fi
grep -q 'only one bundle mode may be specified' "$TEMP_DIR/conflicting-mode.log"

RESUME_REPO="$TEMP_DIR/resume-repo"
RESUME_REMOTE="$TEMP_DIR/resume-remote.git"
RESUME_BIN="$TEMP_DIR/resume-bin"
RESUME_STATE="$TEMP_DIR/resume-state"
mkdir -p \
  "$RESUME_REPO/Sources/PalmierPro/Resources" \
  "$RESUME_REPO/scripts" \
  "$RESUME_REPO/.build/artifacts/sparkle/Sparkle/bin" \
  "$RESUME_BIN" \
  "$RESUME_STATE"
cp "$ROOT/Sources/PalmierPro/Resources/Info.plist" "$RESUME_REPO/Sources/PalmierPro/Resources/Info.plist"
cp "$ROOT/appcast-intel.xml" "$RESUME_REPO/appcast-intel.xml"
cp "$ROOT/scripts/intel-appcast.py" "$RESUME_REPO/scripts/intel-appcast.py"
cp "$ROOT/scripts/release-intel.sh" "$RESUME_REPO/scripts/release-intel.sh"
printf '.build/\n' >"$RESUME_REPO/.gitignore"
printf '#!/bin/bash\nexit 0\n' >"$RESUME_REPO/scripts/check-intel-release.sh"
printf '#!/bin/bash\nexit 0\n' >"$RESUME_REPO/.build/artifacts/sparkle/Sparkle/bin/sign_update"
chmod +x \
  "$RESUME_REPO/scripts/check-intel-release.sh" \
  "$RESUME_REPO/scripts/intel-appcast.py" \
  "$RESUME_REPO/scripts/release-intel.sh" \
  "$RESUME_REPO/.build/artifacts/sparkle/Sparkle/bin/sign_update"

git init --bare -q "$RESUME_REMOTE"
git -C "$RESUME_REPO" init -q -b main
git -C "$RESUME_REPO" config user.name 'Intel Release Test'
git -C "$RESUME_REPO" config user.email 'intel-release-test@example.com'
git -C "$RESUME_REPO" remote add origin "$RESUME_REMOTE"
git -C "$RESUME_REPO" add .
git -C "$RESUME_REPO" commit -q -m 'base'
git -C "$RESUME_REPO" push -q -u origin main

/usr/libexec/PlistBuddy -c 'Set :CFBundleShortVersionString 1.2.3' \
  "$RESUME_REPO/Sources/PalmierPro/Resources/Info.plist"
/usr/libexec/PlistBuddy -c 'Set :CFBundleVersion 77' \
  "$RESUME_REPO/Sources/PalmierPro/Resources/Info.plist"
cp "$APPCAST" "$RESUME_REPO/appcast-intel.xml"
git -C "$RESUME_REPO" add Sources/PalmierPro/Resources/Info.plist appcast-intel.xml
git -C "$RESUME_REPO" commit -q -m '[build] Prepare Intel intel-v1.2.3'
git -C "$RESUME_REPO" tag -a intel-v1.2.3 -m 'Palmier Pro Intel 1.2.3'
git -C "$RESUME_REPO" push -q origin intel-v1.2.3

cp "$DMG" "$RESUME_REPO/.build/PalmierPro-Intel.dmg"
cp "$DMG" "$RESUME_STATE/PalmierPro-Intel.dmg"
touch "$RESUME_STATE/release-exists"

cat >"$RESUME_BIN/gh" <<'SH'
#!/bin/bash
set -euo pipefail
if [ "${1:-} ${2:-}" = 'release view' ]; then
  [ -f "$FAKE_RELEASE_STATE/release-exists" ] || exit 1
  case " $* " in
    *' --json isDraft '*) echo false ;;
    *' --json assets '*) echo PalmierPro-Intel.dmg ;;
  esac
  exit 0
fi
if [ "${1:-} ${2:-}" = 'release download' ]; then
  shift 2
  destination=''
  while [ $# -gt 0 ]; do
    case "$1" in
      --dir) destination="$2"; shift 2 ;;
      *) shift ;;
    esac
  done
  cp "$FAKE_RELEASE_STATE/PalmierPro-Intel.dmg" "$destination/PalmierPro-Intel.dmg"
  exit 0
fi
echo "unexpected gh invocation: $*" >&2
exit 1
SH
cat >"$RESUME_BIN/curl" <<'SH'
#!/bin/bash
set -euo pipefail
destination=''
while [ $# -gt 0 ]; do
  case "$1" in
    --output) destination="$2"; shift 2 ;;
    *) shift ;;
  esac
done
cp "$FAKE_APPCAST" "$destination"
SH
chmod +x "$RESUME_BIN/gh" "$RESUME_BIN/curl"

RESUME_HEAD="$(git -C "$RESUME_REPO" rev-parse HEAD)"
env \
  PATH="$RESUME_BIN:$PATH" \
  FAKE_RELEASE_STATE="$RESUME_STATE" \
  FAKE_APPCAST="$RESUME_REPO/appcast-intel.xml" \
  INTEL_RELEASE_ACCEPTANCE_CONFIRMED=1 \
  INTEL_RELEASE_REPOSITORY="$REPOSITORY" \
  INTEL_RELEASE_BRANCH=main \
  INTEL_RELEASE_REMOTE=origin \
  INTEL_SPARKLE_FEED_URL="https://raw.githubusercontent.com/$REPOSITORY/main/appcast-intel.xml" \
  "$RESUME_REPO/scripts/release-intel.sh" 1.2.3 >"$TEMP_DIR/resume-release.log" 2>&1
grep -q 'Released Palmier Pro Intel 1.2.3 (build 77)' "$TEMP_DIR/resume-release.log"
[ "$(git -C "$RESUME_REPO" rev-parse HEAD)" = "$RESUME_HEAD" ]
[ "$(git --git-dir="$RESUME_REMOTE" rev-parse refs/heads/main)" = "$RESUME_HEAD" ]
git -C "$RESUME_REPO" diff --exit-code --quiet

echo "Intel release tool tests passed"
