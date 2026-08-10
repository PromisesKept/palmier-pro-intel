#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
RUNTIME_DIR="$ROOT/.build/intel-runtime/siglip2-base-patch16-256"
ARCHIVE_DIR="$ROOT/.build/intel-runtime/downloads/siglip2-base-patch16-256"
TEST_HOME="$(mktemp -d "${TMPDIR:-/tmp}/palmier-visual-install.XXXXXX")"

cleanup() {
  rm -rf "$TEST_HOME"
}
trap cleanup EXIT INT TERM

"$ROOT/scripts/prepare-intel-visual-search.sh"

SIGLIP2_RUNTIME_DIR="$RUNTIME_DIR" \
  swift test --package-path "$ROOT" --filter VisualIndexerTests

CFFIXED_USER_HOME="$TEST_HOME" \
PALMIER_TEST_HOME="$TEST_HOME" \
SIGLIP2_ARCHIVE_DIR="$ARCHIVE_DIR" \
  swift test --package-path "$ROOT" --filter IntelVisualModelInstallRuntimeTests

echo "Intel visual-search runtime passed"
