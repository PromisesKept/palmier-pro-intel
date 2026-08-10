#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

CONFIG="${1:-debug}"
if [ "$CONFIG" != "debug" ] && [ "$CONFIG" != "release" ]; then
  echo "usage: $0 [debug|release] [swift-build-options...]" >&2
  exit 1
fi
shift || true

"$ROOT/scripts/check-intel-dependencies.sh"

BUILD_ARGS=(
  --configuration "$CONFIG"
  --triple x86_64-apple-macosx15.0
)
if [ "$CONFIG" = "release" ]; then
  BUILD_ARGS+=(--traits ProductionTelemetry)
fi

swift build "${BUILD_ARGS[@]}" "$@"

BIN_PATH="$(swift build "${BUILD_ARGS[@]}" "$@" --show-bin-path)/PalmierPro"
if ! xcrun lipo "$BIN_PATH" -verify_arch x86_64; then
  echo "error: Intel build did not produce an x86_64 PalmierPro executable" >&2
  exit 1
fi

if ! otool -l "$BIN_PATH" | awk '
  /cmd LC_BUILD_VERSION/ { build = 1; next }
  build && /minos / { print $2; build = 0 }
  /cmd LC_VERSION_MIN_MACOSX/ { legacy = 1; next }
  legacy && /version / { print $2; legacy = 0 }
' | python3 -c 'import sys
limit = (15, 0)
versions = [tuple(int(part) for part in line.strip().split(".")) for line in sys.stdin if line.strip()]
sys.exit(0 if versions and all(version <= limit for version in versions) else 1)'; then
  echo "error: PalmierPro still requires a macOS version newer than 15.0" >&2
  exit 1
fi

echo "Intel build validation passed"
