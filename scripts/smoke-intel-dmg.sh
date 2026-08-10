#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DMG="${1:-$ROOT/.build/PalmierPro-Intel.dmg}"
MOUNT_POINT="$(mktemp -d "${TMPDIR:-/tmp}/palmier-intel-smoke-mount.XXXXXX")"
INSTALL_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/palmier-intel-smoke-install.XXXXXX")"
MOUNTED=false

cleanup() {
  if [ "$MOUNTED" = true ]; then
    if hdiutil detach "$MOUNT_POINT" -quiet >/dev/null 2>&1; then
      MOUNTED=false
    elif hdiutil detach "$MOUNT_POINT" -force -quiet >/dev/null 2>&1; then
      MOUNTED=false
    else
      echo "warning: could not detach $MOUNT_POINT" >&2
    fi
  fi
  if [ "$MOUNTED" = false ]; then
    rmdir "$MOUNT_POINT" >/dev/null 2>&1 || true
  fi
  rm -rf "$INSTALL_ROOT"
}
trap cleanup EXIT INT TERM

"$ROOT/scripts/verify-intel-distribution.sh" --qa "$DMG"
hdiutil attach "$DMG" -readonly -nobrowse -mountpoint "$MOUNT_POINT" -quiet
MOUNTED=true
/usr/bin/ditto "$MOUNT_POINT/PalmierPro.app" "$INSTALL_ROOT/PalmierPro.app"
hdiutil detach "$MOUNT_POINT" -quiet
MOUNTED=false

"$ROOT/scripts/smoke-intel-app.sh" "$INSTALL_ROOT/PalmierPro.app"

echo "Intel DMG install smoke passed"
echo "  source: $DMG"
echo "  installed copy: isolated temporary directory"
