#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VENDOR_ROOT="$ROOT/Vendor/convex-swift"
DESTINATION="$VENDOR_ROOT/libconvexmobile-rs.xcframework"
MOBILE_URL="https://github.com/get-convex/convex-mobile.git"
MOBILE_REVISION="720a79a752e76297cc8c905d4f6e2dfbbc82bae7"
SWIFT_REVISION="125b71b2f8725931a5b0e8252f0799ef2adad120"
RUST_TOOLCHAIN="1.93.0"
TARGET="x86_64-apple-darwin"
DEPLOYMENT_TARGET="15.0"
REMAP_ROOT="/palmier-convex-build"

if [ "$(uname -m)" != "x86_64" ]; then
  echo "error: the Convex Intel artifact must be built on an Intel Mac" >&2
  exit 1
fi

for tool in git rustup cmake xcodebuild xcrun python3 shasum otool; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "error: required tool is missing: $tool" >&2
    exit 1
  fi
done

rustup toolchain install "$RUST_TOOLCHAIN" --profile minimal --target "$TARGET"

WORK_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/palmier-convex-intel.XXXXXX")"
STAGE_ROOT="$(mktemp -d "$VENDOR_ROOT/.convex-intel-stage.XXXXXX")"
BACKUP_ROOT="$(mktemp -d "$VENDOR_ROOT/.convex-intel-backup.XXXXXX")"
INSTALL_COMMITTED=false
FRAMEWORK_BACKED_UP=false
CHECKSUM_BACKED_UP=false
NEW_FRAMEWORK_INSTALLED=false
NEW_CHECKSUM_INSTALLED=false
cleanup() {
  if [ "$INSTALL_COMMITTED" = false ]; then
    if [ "$NEW_FRAMEWORK_INSTALLED" = true ]; then
      rm -rf "$DESTINATION"
    fi
    if [ "$NEW_CHECKSUM_INSTALLED" = true ]; then
      rm -f "$VENDOR_ROOT/ARTIFACT.sha256"
    fi
    if [ "$FRAMEWORK_BACKED_UP" = true ]; then
      mv "$BACKUP_ROOT/libconvexmobile-rs.xcframework" "$DESTINATION"
    fi
    if [ "$CHECKSUM_BACKED_UP" = true ]; then
      mv "$BACKUP_ROOT/ARTIFACT.sha256" "$VENDOR_ROOT/ARTIFACT.sha256"
    fi
  fi
  rm -rf "$WORK_ROOT" "$STAGE_ROOT" "$BACKUP_ROOT"
}
trap cleanup EXIT INT TERM

SOURCE_ROOT="$WORK_ROOT/convex-mobile"
TARGET_ROOT="$WORK_ROOT/target"
FFI_ROOT="$WORK_ROOT/ffi"
HEADERS_ROOT="$WORK_ROOT/headers"
STAGED_FRAMEWORK="$STAGE_ROOT/libconvexmobile-rs.xcframework"

git clone --filter=blob:none --no-checkout "$MOBILE_URL" "$SOURCE_ROOT"
git -C "$SOURCE_ROOT" checkout "$MOBILE_REVISION"
git -C "$SOURCE_ROOT" submodule update --init ios

ACTUAL_SWIFT_REVISION="$(git -C "$SOURCE_ROOT/ios" rev-parse HEAD)"
if [ "$ACTUAL_SWIFT_REVISION" != "$SWIFT_REVISION" ]; then
  echo "error: convex-mobile points to unexpected convex-swift revision" >&2
  exit 1
fi

mkdir -p "$FFI_ROOT" "$HEADERS_ROOT"

BUILD_ENV=(
  CARGO_TARGET_DIR="$TARGET_ROOT"
  MACOSX_DEPLOYMENT_TARGET="$DEPLOYMENT_TARGET"
  CMAKE_OSX_DEPLOYMENT_TARGET="$DEPLOYMENT_TARGET"
  CFLAGS="-mmacosx-version-min=$DEPLOYMENT_TARGET"
  CXXFLAGS="-mmacosx-version-min=$DEPLOYMENT_TARGET"
  RUSTFLAGS="--remap-path-prefix=$WORK_ROOT=$REMAP_ROOT"
)

env "${BUILD_ENV[@]}" rustup run "$RUST_TOOLCHAIN" cargo build \
  --manifest-path "$SOURCE_ROOT/rust/Cargo.toml" \
  --locked \
  --lib \
  --release \
  --target "$TARGET"

(
  cd "$SOURCE_ROOT/rust"
  env "${BUILD_ENV[@]}" rustup run "$RUST_TOOLCHAIN" cargo run \
    --locked \
    --release \
    --features=uniffi/cli \
    --bin uniffi-bindgen \
    -- generate \
    --library "$TARGET_ROOT/$TARGET/release/libconvexmobile.dylib" \
    --language swift \
    --out-dir "$FFI_ROOT"
)

if ! cmp -s "$FFI_ROOT/convexmobile.swift" "$VENDOR_ROOT/Sources/UniFFI/convexmobile.swift"; then
  echo "error: generated Swift bindings differ from vendored convex-swift $SWIFT_REVISION" >&2
  exit 1
fi

mv "$FFI_ROOT/convexmobileFFI.modulemap" "$FFI_ROOT/module.modulemap"
cp "$FFI_ROOT/convexmobileFFI.h" "$HEADERS_ROOT/"
cp "$FFI_ROOT/module.modulemap" "$HEADERS_ROOT/"

xcodebuild -create-xcframework \
  -library "$TARGET_ROOT/$TARGET/release/libconvexmobile.a" \
  -headers "$HEADERS_ROOT" \
  -output "$STAGED_FRAMEWORK"

if ! plutil -convert json -o - "$STAGED_FRAMEWORK/Info.plist" | python3 -c 'import json, sys
data = json.load(sys.stdin)
valid = any(item.get("SupportedPlatform") == "macos" and item.get("SupportedArchitectures") == ["x86_64"] for item in data.get("AvailableLibraries", []))
sys.exit(0 if valid else 1)'; then
  echo "error: generated XCFramework metadata is invalid" >&2
  exit 1
fi

STAGED_LIBRARY="$STAGED_FRAMEWORK/macos-x86_64/libconvexmobile.a"
if ! xcrun lipo "$STAGED_LIBRARY" -verify_arch x86_64; then
  echo "error: generated library is not x86_64" >&2
  exit 1
fi

if ! otool -l "$STAGED_LIBRARY" | awk '
  /cmd LC_BUILD_VERSION/ { build = 1; next }
  build && /minos / { print $2; build = 0 }
  /cmd LC_VERSION_MIN_MACOSX/ { legacy = 1; next }
  legacy && /version / { print $2; legacy = 0 }
' | python3 -c 'import sys
limit = (15, 0)
versions = [tuple(int(part) for part in line.strip().split(".")) for line in sys.stdin if line.strip()]
sys.exit(0 if versions and all(version <= limit for version in versions) else 1)'; then
  echo "error: generated library requires a macOS version newer than 15.0" >&2
  exit 1
fi

ARTIFACT_CHECKSUM="$(shasum -a 256 "$STAGED_LIBRARY" | awk '{print $1}')"
printf '%s\n' "$ARTIFACT_CHECKSUM" > "$STAGE_ROOT/ARTIFACT.sha256"

if [ -e "$DESTINATION" ]; then
  mv "$DESTINATION" "$BACKUP_ROOT/libconvexmobile-rs.xcframework"
  FRAMEWORK_BACKED_UP=true
fi
if [ -e "$VENDOR_ROOT/ARTIFACT.sha256" ]; then
  mv "$VENDOR_ROOT/ARTIFACT.sha256" "$BACKUP_ROOT/ARTIFACT.sha256"
  CHECKSUM_BACKED_UP=true
fi
mv "$STAGED_FRAMEWORK" "$DESTINATION"
NEW_FRAMEWORK_INSTALLED=true
mv "$STAGE_ROOT/ARTIFACT.sha256" "$VENDOR_ROOT/ARTIFACT.sha256"
NEW_CHECKSUM_INSTALLED=true
INSTALL_COMMITTED=true

echo "ConvexMobile Intel artifact installed"
echo "convex-mobile: $MOBILE_REVISION"
echo "convex-swift: $SWIFT_REVISION"
echo "sha256: $ARTIFACT_CHECKSUM"
