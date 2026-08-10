#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ONLINE=false
PROFILE="distribution"

while [ $# -gt 0 ]; do
  case "$1" in
    --online)
      ONLINE=true
      shift
      ;;
    --profile)
      [ $# -ge 2 ] || { echo "usage: $0 [--profile sign|distribution|publish] [--online]" >&2; exit 1; }
      PROFILE="$2"
      shift 2
      ;;
    *)
      echo "usage: $0 [--profile sign|distribution|publish] [--online]" >&2
      exit 1
      ;;
  esac
done

case "$PROFILE" in
  sign)
    NEED_DISTRIBUTION=false
    NEED_PUBLISH=false
    ;;
  distribution)
    NEED_DISTRIBUTION=true
    NEED_PUBLISH=false
    ;;
  publish)
    NEED_DISTRIBUTION=true
    NEED_PUBLISH=true
    ;;
  *)
    echo "usage: $0 [--profile sign|distribution|publish] [--online]" >&2
    exit 1
    ;;
esac

if [ "${INTEL_RELEASE_SKIP_ENV:-}" != "1" ] && [ -f "$ROOT/.env.prod" ]; then
  set -a
  # shellcheck disable=SC1091
  . "$ROOT/.env.prod"
  set +a
fi

SIGN_UPDATE="$ROOT/.build/artifacts/sparkle/Sparkle/bin/sign_update"
GENERATE_KEYS="$ROOT/.build/artifacts/sparkle/Sparkle/bin/generate_keys"
SPARKLE_KEY_ACCOUNT="${INTEL_SPARKLE_KEY_ACCOUNT:-palmier-pro-intel}"
RELEASE_BRANCH="${INTEL_RELEASE_BRANCH:-main}"
RELEASE_REMOTE="${INTEL_RELEASE_REMOTE:-origin}"
ERRORS=0

fail() {
  echo "error: $*" >&2
  ERRORS=$((ERRORS + 1))
}

require_value() {
  local name="$1"
  if [ -z "${!name:-}" ]; then
    fail "$name is required for Intel $PROFILE"
  fi
}

for command_name in swift xcrun codesign security python3 openssl; do
  command -v "$command_name" >/dev/null 2>&1 || fail "missing required tool: $command_name"
done
if [ "$NEED_DISTRIBUTION" = true ]; then
  command -v hdiutil >/dev/null 2>&1 || fail "missing required tool: hdiutil"
fi

if command -v python3 >/dev/null 2>&1 && ! python3 -c 'import sys; raise SystemExit(0 if sys.version_info >= (3, 10) else 1)'; then
  fail "Python 3.10 or newer is required for Intel release metadata"
fi

if [ "$(uname -m)" != "x86_64" ]; then
  fail "final Intel distribution must be produced on an x86_64 Mac"
fi

require_value SIGNING_IDENTITY
require_value DEVELOPMENT_TEAM
require_value INTEL_BUNDLE_IDENTIFIER
if [ "$NEED_DISTRIBUTION" = true ]; then
  require_value NOTARY_PROFILE
  require_value INTEL_RELEASE_REPOSITORY
  require_value INTEL_SPARKLE_FEED_URL
  require_value INTEL_SPARKLE_PUBLIC_ED_KEY
fi

BACKEND_VALUE_COUNT=0
for backend_name in CLERK_PUBLISHABLE_KEY CONVEX_DEPLOYMENT_URL CONVEX_HTTP_URL; do
  [ -z "${!backend_name:-}" ] || BACKEND_VALUE_COUNT=$((BACKEND_VALUE_COUNT + 1))
done
if [ "$BACKEND_VALUE_COUNT" -ne 0 ] && [ "$BACKEND_VALUE_COUNT" -ne 3 ]; then
  fail "configure all Palmier Cloud values or leave all of them empty for an editor-only release"
fi

if [ -n "${DEVELOPMENT_TEAM:-}" ] && ! [[ "$DEVELOPMENT_TEAM" =~ ^[A-Z0-9]{10}$ ]]; then
  fail "DEVELOPMENT_TEAM must be a 10-character Apple Team ID"
fi
if [ -n "${INTEL_BUNDLE_IDENTIFIER:-}" ]; then
  if [ "$INTEL_BUNDLE_IDENTIFIER" = "io.palmier.pro" ]; then
    fail "the fork must use its own INTEL_BUNDLE_IDENTIFIER instead of io.palmier.pro"
  elif ! [[ "$INTEL_BUNDLE_IDENTIFIER" =~ ^[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$ ]] || [[ "$INTEL_BUNDLE_IDENTIFIER" == *..* ]]; then
    fail "INTEL_BUNDLE_IDENTIFIER is not a valid reverse-DNS identifier"
  fi
fi

if [ "$NEED_DISTRIBUTION" = true ] && [ -n "${INTEL_RELEASE_REPOSITORY:-}" ]; then
  if ! [[ "$INTEL_RELEASE_REPOSITORY" =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]]; then
    fail "INTEL_RELEASE_REPOSITORY must use OWNER/REPOSITORY format"
  elif ! [[ "$RELEASE_BRANCH" =~ ^[A-Za-z0-9._/-]+$ ]]; then
    fail "INTEL_RELEASE_BRANCH contains characters unsupported by the raw GitHub feed"
  else
    EXPECTED_FEED_URL="https://raw.githubusercontent.com/$INTEL_RELEASE_REPOSITORY/$RELEASE_BRANCH/appcast-intel.xml"
    if [ "${INTEL_SPARKLE_FEED_URL:-}" != "$EXPECTED_FEED_URL" ]; then
      fail "INTEL_SPARKLE_FEED_URL must equal $EXPECTED_FEED_URL"
    fi
  fi
fi

if [ "$NEED_DISTRIBUTION" = true ] && [ -n "${INTEL_SPARKLE_PUBLIC_ED_KEY:-}" ]; then
  if ! python3 - "$INTEL_SPARKLE_PUBLIC_ED_KEY" <<'PY'
import base64
import binascii
import sys

try:
    decoded = base64.b64decode(sys.argv[1], validate=True)
except (binascii.Error, ValueError):
    raise SystemExit(1)
raise SystemExit(0 if len(decoded) == 32 else 1)
PY
  then
    fail "INTEL_SPARKLE_PUBLIC_ED_KEY must be a base64-encoded 32-byte Ed25519 public key"
  fi
fi

for backend_url_name in CONVEX_DEPLOYMENT_URL CONVEX_HTTP_URL; do
  if [ -n "${!backend_url_name:-}" ] && [[ "${!backend_url_name}" != https://* ]]; then
    fail "$backend_url_name must use HTTPS"
  fi
done

if [ "$NEED_DISTRIBUTION" = true ] && { [ ! -x "$SIGN_UPDATE" ] || [ ! -x "$GENERATE_KEYS" ]; }; then
  fail "Sparkle release tools are missing; resolve SwiftPM dependencies first"
elif [ "$NEED_DISTRIBUTION" = true ] && [ -n "${INTEL_SPARKLE_PUBLIC_ED_KEY:-}" ]; then
  if STORED_PUBLIC_KEY="$($GENERATE_KEYS --account "$SPARKLE_KEY_ACCOUNT" -p 2>/dev/null)"; then
    if [ "$STORED_PUBLIC_KEY" != "$INTEL_SPARKLE_PUBLIC_ED_KEY" ]; then
      fail "Sparkle keychain account '$SPARKLE_KEY_ACCOUNT' does not match INTEL_SPARKLE_PUBLIC_ED_KEY"
    fi
  else
    fail "no Sparkle private key is available in keychain account '$SPARKLE_KEY_ACCOUNT'"
  fi
fi

IDENTITY_HASH=""
if [ -n "${SIGNING_IDENTITY:-}" ]; then
  IDENTITY_LINE="$(security find-identity -v -p codesigning 2>/dev/null | grep -F "\"$SIGNING_IDENTITY\"" | head -1 || true)"
  if [ -z "$IDENTITY_LINE" ]; then
    fail "code-signing identity is unavailable: $SIGNING_IDENTITY"
  else
    IDENTITY_HASH="$(echo "$IDENTITY_LINE" | awk '{print $2}')"
    CERTIFICATE_TEAM="$(security find-certificate -c "$SIGNING_IDENTITY" -p 2>/dev/null \
      | openssl x509 -noout -subject -nameopt RFC2253 2>/dev/null \
      | tr ',' '\n' | sed -n 's/^OU=//p' | head -1 || true)"
    if [ -n "${DEVELOPMENT_TEAM:-}" ] && [ "$CERTIFICATE_TEAM" != "$DEVELOPMENT_TEAM" ]; then
      fail "signing certificate Team ID does not match DEVELOPMENT_TEAM"
    fi
  fi
fi

if [ -n "${INTEL_KEYCHAIN_ACCESS_GROUP:-}" ]; then
  if [ -z "${INTEL_PROVISION_PROFILE:-}" ]; then
    fail "INTEL_PROVISION_PROFILE is required when INTEL_KEYCHAIN_ACCESS_GROUP is set"
  elif [ ! -f "$INTEL_PROVISION_PROFILE" ]; then
    fail "Intel provisioning profile not found at $INTEL_PROVISION_PROFILE"
  else
    PROFILE_PLIST="$(mktemp "${TMPDIR:-/tmp}/palmier-intel-profile.XXXXXX")"
    trap 'rm -f "${PROFILE_PLIST:-}"' EXIT
    if security cms -D -i "$INTEL_PROVISION_PROFILE" >"$PROFILE_PLIST" 2>/dev/null; then
      if ! python3 - "$PROFILE_PLIST" "$DEVELOPMENT_TEAM" "$INTEL_BUNDLE_IDENTIFIER" "$INTEL_KEYCHAIN_ACCESS_GROUP" "$IDENTITY_HASH" <<'PY'
import datetime
import fnmatch
import hashlib
import plistlib
import sys

profile_path, team, bundle_id, access_group, identity_hash = sys.argv[1:]
with open(profile_path, "rb") as stream:
    profile = plistlib.load(stream)

errors = []
expiration = profile.get("ExpirationDate")
if not isinstance(expiration, datetime.datetime) or expiration <= datetime.datetime.now(datetime.timezone.utc).replace(tzinfo=None):
    errors.append("provisioning profile is expired or has no valid expiration")

teams = profile.get("TeamIdentifier", [])
if team not in teams:
    errors.append(f"provisioning profile does not belong to team {team}")

entitlements = profile.get("Entitlements", {})
application_id = entitlements.get("application-identifier", "")
expected_application_id = f"{team}.{bundle_id}"
if not fnmatch.fnmatchcase(expected_application_id, application_id):
    errors.append(f"profile application-identifier {application_id!r} does not admit {expected_application_id!r}")

groups = entitlements.get("keychain-access-groups", [])
if not any(fnmatch.fnmatchcase(access_group, group) for group in groups):
    errors.append(f"profile keychain groups do not admit {access_group!r}")

if entitlements.get("get-task-allow") is True:
    errors.append("distribution profile has get-task-allow enabled")

certificate_hashes = {
    hashlib.sha1(certificate).hexdigest().upper()
    for certificate in profile.get("DeveloperCertificates", [])
}
if identity_hash and identity_hash.upper() not in certificate_hashes:
    errors.append("selected signing certificate is not included in the provisioning profile")

for error in errors:
    print(f"error: {error}", file=sys.stderr)
raise SystemExit(1 if errors else 0)
PY
      then
        ERRORS=$((ERRORS + 1))
      fi
    else
      fail "cannot decode Intel provisioning profile"
    fi
  fi
fi

if [ "$ONLINE" = true ] && [ "$NEED_DISTRIBUTION" = true ]; then
  if [ -n "${NOTARY_PROFILE:-}" ] && ! xcrun notarytool history --keychain-profile "$NOTARY_PROFILE" >/dev/null 2>&1; then
    fail "notary credentials profile '$NOTARY_PROFILE' is unavailable or invalid"
  fi
fi
if [ "$ONLINE" = true ] && [ "$NEED_PUBLISH" = true ]; then
  command -v gh >/dev/null 2>&1 || fail "missing required tool: gh"
  if ! gh auth status >/dev/null 2>&1; then
    fail "GitHub CLI is not authenticated"
  elif REMOTE_URL="$(git -C "$ROOT" remote get-url "$RELEASE_REMOTE" 2>/dev/null)" \
    && ACTUAL_REPOSITORY="$(gh repo view "$REMOTE_URL" --json nameWithOwner --jq .nameWithOwner 2>/dev/null)"; then
    if [ "$ACTUAL_REPOSITORY" != "${INTEL_RELEASE_REPOSITORY:-}" ]; then
      fail "INTEL_RELEASE_REPOSITORY does not match $RELEASE_REMOTE ($ACTUAL_REPOSITORY)"
    fi
    REPOSITORY_VISIBILITY="$(gh repo view "$REMOTE_URL" --json visibility --jq .visibility 2>/dev/null || true)"
    if [ "$REPOSITORY_VISIBILITY" != "PUBLIC" ]; then
      fail "the raw Sparkle feed and release assets require a public GitHub repository"
    fi
  else
    fail "cannot resolve the GitHub repository for remote $RELEASE_REMOTE"
  fi
fi

if [ "$ERRORS" -ne 0 ]; then
  echo "Intel release preflight failed with $ERRORS issue(s)" >&2
  exit 1
fi

echo "Intel release preflight passed"
echo "  profile: $PROFILE"
echo "  architecture: x86_64"
echo "  bundle identifier: $INTEL_BUNDLE_IDENTIFIER"
if [ "$NEED_DISTRIBUTION" = true ]; then
  echo "  Sparkle feed: $INTEL_SPARKLE_FEED_URL"
  echo "  Sparkle key account: $SPARKLE_KEY_ACCOUNT"
fi
if [ "$BACKEND_VALUE_COUNT" -eq 3 ]; then
  echo "  Palmier Cloud: configured"
else
  echo "  Palmier Cloud: disabled (editor-only release)"
fi
if [ -n "${INTEL_KEYCHAIN_ACCESS_GROUP:-}" ]; then
  echo "  keychain access group: $INTEL_KEYCHAIN_ACCESS_GROUP"
else
  echo "  keychain access group: app default"
fi
