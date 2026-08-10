#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CONVEX_ROOT="$ROOT/Vendor/convex-swift"
CONVEX_FRAMEWORK="$CONVEX_ROOT/libconvexmobile-rs.xcframework"
CONVEX_INFO="$CONVEX_FRAMEWORK/Info.plist"
CONVEX_LIBRARY="$CONVEX_FRAMEWORK/macos-x86_64/libconvexmobile.a"
CONVEX_CHECKSUM="$CONVEX_ROOT/ARTIFACT.sha256"

if [ ! -f "$CONVEX_INFO" ] || [ ! -f "$CONVEX_LIBRARY" ]; then
  echo "error: vendored Convex XCFramework is missing" >&2
  echo "next: run scripts/build-convex-intel.sh" >&2
  exit 1
fi

if ! plutil -convert json -o - "$CONVEX_INFO" | python3 -c 'import json, sys; data = json.load(sys.stdin); sys.exit(0 if any(lib.get("SupportedPlatform") == "macos" and "x86_64" in lib.get("SupportedArchitectures", []) for lib in data.get("AvailableLibraries", [])) else 1)'; then
  echo "error: ConvexMobile has no x86_64 macOS slice" >&2
  echo "next: run scripts/build-convex-intel.sh" >&2
  exit 1
fi

if [ ! -f "$CONVEX_CHECKSUM" ]; then
  echo "error: Convex artifact checksum is missing" >&2
  exit 1
fi

EXPECTED_CHECKSUM="$(tr -d '[:space:]' < "$CONVEX_CHECKSUM")"
ACTUAL_CHECKSUM="$(shasum -a 256 "$CONVEX_LIBRARY" | awk '{print $1}')"
if [ "$EXPECTED_CHECKSUM" != "$ACTUAL_CHECKSUM" ]; then
  echo "error: vendored Convex artifact checksum does not match" >&2
  echo "next: run scripts/build-convex-intel.sh" >&2
  exit 1
fi

if ! xcrun lipo "$CONVEX_LIBRARY" -verify_arch x86_64; then
  echo "error: vendored Convex library is not x86_64" >&2
  exit 1
fi

if ! otool -l "$CONVEX_LIBRARY" | awk '
  /cmd LC_BUILD_VERSION/ { build = 1; next }
  build && /minos / { print $2; build = 0 }
  /cmd LC_VERSION_MIN_MACOSX/ { legacy = 1; next }
  legacy && /version / { print $2; legacy = 0 }
' | python3 -c 'import sys
limit = (15, 0)
versions = [tuple(int(part) for part in line.strip().split(".")) for line in sys.stdin if line.strip()]
sys.exit(0 if versions and all(version <= limit for version in versions) else 1)'; then
  echo "error: Convex contains objects requiring a macOS version newer than 15.0" >&2
  echo "next: run scripts/build-convex-intel.sh" >&2
  exit 1
fi

echo "Intel dependency preflight passed"
