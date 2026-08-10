#!/bin/bash
set -euo pipefail

if [ $# -ne 1 ]; then
  echo "usage: $0 <version>  (e.g. 0.7.0)" >&2
  exit 1
fi

VERSION="$1"
if [[ ! "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "error: version must be X.Y.Z (got: $VERSION)" >&2
  exit 1
fi

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
if [ -f "$ROOT/.env.prod" ]; then
  set -a
  # shellcheck disable=SC1091
  . "$ROOT/.env.prod"
  set +a
fi

if [ "${INTEL_RELEASE_ACCEPTANCE_CONFIRMED:-}" != "1" ]; then
  echo "error: complete the manual Intel editor UI checklist, then set INTEL_RELEASE_ACCEPTANCE_CONFIRMED=1" >&2
  exit 1
fi

BACKEND_VALUE_COUNT=0
for backend_name in CLERK_PUBLISHABLE_KEY CONVEX_DEPLOYMENT_URL CONVEX_HTTP_URL; do
  [ -z "${!backend_name:-}" ] || BACKEND_VALUE_COUNT=$((BACKEND_VALUE_COUNT + 1))
done
if [ "$BACKEND_VALUE_COUNT" -eq 3 ] && [ "${INTEL_CLOUD_ACCEPTANCE_CONFIRMED:-}" != "1" ]; then
  echo "error: Palmier Cloud is configured; complete its authenticated checklist and set INTEL_CLOUD_ACCEPTANCE_CONFIRMED=1" >&2
  exit 1
fi

PLIST="$ROOT/Sources/PalmierPro/Resources/Info.plist"
APPCAST="$ROOT/appcast-intel.xml"
PLIST_REL="${PLIST#"$ROOT"/}"
APPCAST_REL="${APPCAST#"$ROOT"/}"
DMG="$ROOT/.build/PalmierPro-Intel.dmg"
TAG="intel-v$VERSION"
REMOTE="${INTEL_RELEASE_REMOTE:-origin}"
BRANCH="${INTEL_RELEASE_BRANCH:-main}"
REPOSITORY="${INTEL_RELEASE_REPOSITORY:-}"
SPARKLE_KEY_ACCOUNT="${INTEL_SPARKLE_KEY_ACCOUNT:-palmier-pro-intel}"
SIGN_UPDATE="$ROOT/.build/artifacts/sparkle/Sparkle/bin/sign_update"
RELEASE_URL="https://github.com/$REPOSITORY/releases/download/$TAG/PalmierPro-Intel.dmg"
cd "$ROOT"

echo "==> Intel release preflight"
CURRENT_BRANCH="$(git branch --show-current)"
if [ "$CURRENT_BRANCH" != "$BRANCH" ]; then
  echo "error: Intel releases must run on $BRANCH (got: $CURRENT_BRANCH)" >&2
  exit 1
fi
if [ -n "$(git status --porcelain)" ]; then
  echo "error: working tree has uncommitted changes" >&2
  git status --short >&2
  exit 1
fi

git fetch "$REMOTE" "$BRANCH" --tags --quiet
"$ROOT/scripts/check-intel-release.sh" --profile publish --online
python3 "$ROOT/scripts/intel-appcast.py" verify "$APPCAST" \
  --allow-empty \
  --expected-repository "$REPOSITORY"

REMOTE_HEAD="$(git rev-parse "$REMOTE/$BRANCH")"
HEAD_COMMIT="$(git rev-parse HEAD)"
TAG_COMMIT="$(git rev-list -n 1 "$TAG" 2>/dev/null || true)"
PREPARED=false

appcast_record() {
  python3 "$ROOT/scripts/intel-appcast.py" show "$APPCAST" \
    --version "$VERSION" \
    --expected-repository "$REPOSITORY"
}

is_prepared_head() {
  [ "$(git log -1 --pretty=%s)" = "[build] Prepare Intel $TAG" ] \
    && [ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$PLIST")" = "$VERSION" ] \
    && appcast_record >/dev/null 2>&1
}

if [ -n "$TAG_COMMIT" ]; then
  if [ "$TAG_COMMIT" != "$HEAD_COMMIT" ]; then
    echo "error: $TAG points to $TAG_COMMIT, but HEAD is $HEAD_COMMIT; check out the tagged release commit to resume" >&2
    exit 1
  fi
  if ! is_prepared_head; then
    echo "error: $TAG does not point to a valid prepared Intel $VERSION release commit" >&2
    exit 1
  fi
  PREPARED=true
elif is_prepared_head; then
  AHEAD_COUNT="$(git rev-list --count "$REMOTE_HEAD..HEAD")"
  if [ "$AHEAD_COUNT" -gt 1 ] || ! git merge-base --is-ancestor "$REMOTE_HEAD" HEAD; then
    echo "error: prepared release commit is not a single resumable commit above $REMOTE/$BRANCH" >&2
    exit 1
  fi
  git tag -a "$TAG" -m "Palmier Pro Intel $VERSION"
  TAG_COMMIT="$HEAD_COMMIT"
  PREPARED=true
elif [ "$HEAD_COMMIT" != "$REMOTE_HEAD" ]; then
  echo "error: local $BRANCH differs from $REMOTE/$BRANCH" >&2
  exit 1
fi

TEMP_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/palmier-intel-release.XXXXXX")"
NOTES="$TEMP_ROOT/notes.md"
BUILD_LOG="$TEMP_ROOT/build.log"
PLIST_BACKUP="$TEMP_ROOT/Info.plist"
APPCAST_BACKUP="$TEMP_ROOT/appcast-intel.xml"
METADATA_COMMITTED="$PREPARED"
cleanup() {
  if [ "$METADATA_COMMITTED" = false ]; then
    git reset -q HEAD -- "$PLIST_REL" "$APPCAST_REL" >/dev/null 2>&1 || true
    cp "$PLIST_BACKUP" "$PLIST"
    cp "$APPCAST_BACKUP" "$APPCAST"
  fi
  rm -rf "$TEMP_ROOT"
}
trap cleanup EXIT INT TERM
cp "$PLIST" "$PLIST_BACKUP"
cp "$APPCAST" "$APPCAST_BACKUP"

PREVIOUS_TAG="$(git tag --merged HEAD --list 'intel-v*' --sort=-version:refname \
  | grep -Fxv "$TAG" | head -1 || true)"
NOTES_HEAD="HEAD"
if [ "$PREPARED" = true ]; then
  NOTES_HEAD="HEAD^"
fi
{
  echo "## What's new on Intel"
  echo
  if [ -n "$PREVIOUS_TAG" ]; then
    git log --pretty=format:'- %s' "$PREVIOUS_TAG..$NOTES_HEAD"
    echo
  else
    echo "First Intel release."
  fi
} >"$NOTES"

if [ "$PREPARED" = false ]; then
  CURRENT_BUILD="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$PLIST")"
  NEW_BUILD=$((CURRENT_BUILD + 1))
  MAX_PUBLISHED="$(grep -oE '<sparkle:version>[0-9]+</sparkle:version>' "$APPCAST" \
    | grep -oE '[0-9]+' | sort -n | tail -1 || true)"
  if [ -n "$MAX_PUBLISHED" ] && [ "$NEW_BUILD" -le "$MAX_PUBLISHED" ]; then
    echo "error: build $NEW_BUILD is not newer than Intel feed build $MAX_PUBLISHED" >&2
    exit 1
  fi

  echo "==> Setting version $VERSION (build $NEW_BUILD)"
  /usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $VERSION" "$PLIST"
  /usr/libexec/PlistBuddy -c "Set :CFBundleVersion $NEW_BUILD" "$PLIST"

  echo "==> Building, signing, notarizing, and validating Intel DMG"
  "$ROOT/scripts/bundle.sh" release --intel --dist 2>&1 | tee "$BUILD_LOG"

  SIG_LINE="$(grep -E 'edSignature="[^\"]+".*length="[0-9]+"' "$BUILD_LOG" | tail -1)"
  SIGNATURE="$(echo "$SIG_LINE" | sed -E 's/.*edSignature="([^\"]+)".*/\1/')"
  LENGTH="$(echo "$SIG_LINE" | sed -E 's/.*length="([0-9]+)".*/\1/')"
  ACTUAL_LENGTH="$(stat -f%z "$DMG")"
  if [ -z "$SIGNATURE" ] || ! [[ "$LENGTH" =~ ^[0-9]+$ ]] || [ "$LENGTH" != "$ACTUAL_LENGTH" ]; then
    echo "error: invalid Sparkle signature metadata from distribution build" >&2
    exit 1
  fi

  python3 "$ROOT/scripts/intel-appcast.py" add "$APPCAST" \
    --version "$VERSION" \
    --build "$NEW_BUILD" \
    --pub-date "$(date -R)" \
    --url "$RELEASE_URL" \
    --length "$LENGTH" \
    --signature "$SIGNATURE" \
    --expected-repository "$REPOSITORY"
  python3 "$ROOT/scripts/intel-appcast.py" verify "$APPCAST" \
    --dmg "$DMG" \
    --expected-url "$RELEASE_URL" \
    --expected-repository "$REPOSITORY"
  "$SIGN_UPDATE" --account "$SPARKLE_KEY_ACCOUNT" --verify "$DMG" "$SIGNATURE"

  BUILT_VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$ROOT/.build/PalmierPro-Intel.app/Contents/Info.plist")"
  BUILT_BUILD="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$ROOT/.build/PalmierPro-Intel.app/Contents/Info.plist")"
  if [ "$BUILT_VERSION" != "$VERSION" ] || [ "$BUILT_BUILD" != "$NEW_BUILD" ]; then
    echo "error: built app version $BUILT_VERSION ($BUILT_BUILD) does not match $VERSION ($NEW_BUILD)" >&2
    exit 1
  fi

  while IFS= read -r status_line; do
    changed_path="${status_line:3}"
    case "$changed_path" in
      "$PLIST_REL"|"$APPCAST_REL") ;;
      *) echo "error: release build changed unexpected path: $changed_path" >&2; exit 1 ;;
    esac
  done < <(git status --porcelain)

  echo "==> Committing release metadata"
  git add "$PLIST" "$APPCAST"
  git commit -m "[build] Prepare Intel $TAG"
  METADATA_COMMITTED=true
  git tag -a "$TAG" -m "Palmier Pro Intel $VERSION"
  HEAD_COMMIT="$(git rev-parse HEAD)"
fi

RECORD_JSON="$(appcast_record)"
RECORD_BUILD="$(python3 -c 'import json,sys; print(json.load(sys.stdin)["build"])' <<<"$RECORD_JSON")"
RECORD_URL="$(python3 -c 'import json,sys; print(json.load(sys.stdin)["url"])' <<<"$RECORD_JSON")"
RECORD_LENGTH="$(python3 -c 'import json,sys; print(json.load(sys.stdin)["length"])' <<<"$RECORD_JSON")"
RECORD_SIGNATURE="$(python3 -c 'import json,sys; print(json.load(sys.stdin)["signature"])' <<<"$RECORD_JSON")"
if [ "$RECORD_URL" != "$RELEASE_URL" ]; then
  echo "error: prepared appcast URL does not match $RELEASE_URL" >&2
  exit 1
fi

echo "==> Publishing or resuming immutable Intel artifact"
REMOTE_TAG_COMMIT="$(git ls-remote "$REMOTE" "refs/tags/$TAG^{}" | awk '{print $1}')"
if [ -n "$REMOTE_TAG_COMMIT" ] && [ "$REMOTE_TAG_COMMIT" != "$(git rev-parse HEAD)" ]; then
  echo "error: remote tag $TAG points to a different commit" >&2
  exit 1
fi
if [ -z "$REMOTE_TAG_COMMIT" ]; then
  git push "$REMOTE" "$TAG"
fi

if gh release view "$TAG" --repo "$REPOSITORY" >/dev/null 2>&1; then
  if [ "$(gh release view "$TAG" --repo "$REPOSITORY" --json isDraft --jq .isDraft)" = "true" ]; then
    echo "error: existing GitHub release $TAG is still a draft" >&2
    exit 1
  fi
  if ! gh release view "$TAG" --repo "$REPOSITORY" --json assets \
    --jq '.assets[].name' | grep -qx 'PalmierPro-Intel.dmg'; then
    [ -f "$DMG" ] || { echo "error: release exists without its DMG and the prepared local DMG is unavailable" >&2; exit 1; }
    gh release upload "$TAG" "$DMG" --repo "$REPOSITORY"
  fi
else
  [ -f "$DMG" ] || { echo "error: resuming $TAG requires the prepared DMG at $DMG" >&2; exit 1; }
  gh release create "$TAG" "$DMG" \
    --repo "$REPOSITORY" \
    --title "Palmier Pro Intel $VERSION" \
    --notes-file "$NOTES"
fi

PUBLIC_DMG="$TEMP_ROOT/PalmierPro-Intel.dmg"
gh release download "$TAG" \
  --repo "$REPOSITORY" \
  --pattern 'PalmierPro-Intel.dmg' \
  --dir "$TEMP_ROOT" \
  --clobber
if [ "$(stat -f%z "$PUBLIC_DMG")" != "$RECORD_LENGTH" ]; then
  echo "error: published DMG length does not match the appcast" >&2
  exit 1
fi
"$SIGN_UPDATE" --account "$SPARKLE_KEY_ACCOUNT" --verify "$PUBLIC_DMG" "$RECORD_SIGNATURE"
if [ -f "$DMG" ] && [ "$(shasum -a 256 "$DMG" | awk '{print $1}')" != "$(shasum -a 256 "$PUBLIC_DMG" | awk '{print $1}')" ]; then
  echo "error: published DMG differs from the prepared local artifact" >&2
  exit 1
fi

echo "==> Publishing Intel appcast"
if [ "$(git rev-parse "$REMOTE/$BRANCH")" != "$(git rev-parse HEAD)" ]; then
  git push "$REMOTE" "HEAD:$BRANCH"
fi

LIVE_APPCAST="$TEMP_ROOT/live-appcast-intel.xml"
LIVE_FEED_READY=false
for _ in $(seq 1 10); do
  if curl --silent --show-error --fail --location \
    --output "$LIVE_APPCAST" "$INTEL_SPARKLE_FEED_URL?build=$RECORD_BUILD" \
    && cmp -s "$APPCAST" "$LIVE_APPCAST"; then
    LIVE_FEED_READY=true
    break
  fi
  sleep 2
done
if [ "$LIVE_FEED_READY" != true ]; then
  echo "error: published Sparkle feed does not match the release appcast" >&2
  exit 1
fi

echo "==> Released Palmier Pro Intel $VERSION (build $RECORD_BUILD)"
echo "    https://github.com/$REPOSITORY/releases/tag/$TAG"
echo "    $INTEL_SPARKLE_FEED_URL"
