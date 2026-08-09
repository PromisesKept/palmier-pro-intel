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
