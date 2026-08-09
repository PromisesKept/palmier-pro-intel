#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CONVEX_INFO="$ROOT/.build/checkouts/convex-swift/libconvexmobile-rs.xcframework/Info.plist"

if [ ! -f "$CONVEX_INFO" ]; then
  echo "error: Convex XCFramework is unresolved; run swift package resolve first" >&2
  exit 1
fi

if ! plutil -convert json -o - "$CONVEX_INFO" | python3 -c 'import json, sys; data = json.load(sys.stdin); sys.exit(0 if any(lib.get("SupportedPlatform") == "macos" and "x86_64" in lib.get("SupportedArchitectures", []) for lib in data.get("AvailableLibraries", [])) else 1)'; then
  echo "error: ConvexMobile has no x86_64 macOS slice" >&2
  echo "next: complete the Convex x86_64 feasibility stage and pin the rebuilt package" >&2
  exit 1
fi

echo "Intel dependency preflight passed"
