#!/bin/bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
RUNTIME_ROOT="$REPO_ROOT/.build/intel-runtime"
DOWNLOAD_ROOT="$RUNTIME_ROOT/downloads/siglip2-base-patch16-256"
MODEL_ROOT="$RUNTIME_ROOT/siglip2-base-patch16-256"
BASE_URL="https://huggingface.co/palmier-io/siglip2-base-coreml/resolve/main"

mkdir -p "$DOWNLOAD_ROOT" "$RUNTIME_ROOT"

download() {
    local name="$1"
    local expected_sha="$2"
    local expected_bytes="$3"
    local destination="$DOWNLOAD_ROOT/$name"

    if [[ -f "$destination" ]] && [[ "$(shasum -a 256 "$destination" | awk '{print $1}')" == "$expected_sha" ]]; then
        echo "Using verified $name"
        return
    fi

    if [[ -f "$destination" ]] && [[ "$(stat -f '%z' "$destination")" -ge "$expected_bytes" ]]; then
        rm -f "$destination"
    fi

    curl --fail --location --retry 3 --continue-at - --output "$destination" "$BASE_URL/$name"
    local actual_sha
    actual_sha="$(shasum -a 256 "$destination" | awk '{print $1}')"
    if [[ "$actual_sha" != "$expected_sha" ]]; then
        echo "Checksum mismatch for $name: expected $expected_sha, got $actual_sha" >&2
        exit 1
    fi
}

has_complete_model() {
    [[ -d "$MODEL_ROOT/ImageEncoder.mlpackage" ]] \
        && [[ -d "$MODEL_ROOT/TextEncoder.mlpackage" ]] \
        && [[ -f "$MODEL_ROOT/tokenizer/tokenizer.json" ]] \
        && [[ -f "$MODEL_ROOT/manifest.json" ]]
}

if has_complete_model; then
    echo "Visual-search runtime is ready: $MODEL_ROOT"
    exit 0
fi

download "ImageEncoder.mlpackage.zip" "426115f240ead5faf69b073e08dd1b959d850ca5c592537cd81886992283b2fb" 91700398
download "TextEncoder.mlpackage.zip" "48f80e35ce40a9dcdc55bef986a104d3153e1cfa78229bb45c4724f3f3427368" 258593083
download "tokenizer.zip" "c37f2a8e8555d8561109564c4f60ee962b0072abddcfcfd599d321469d6d1ef5" 5460173

STAGING_ROOT="$(mktemp -d "$RUNTIME_ROOT/siglip2-staging.XXXXXX")"
cleanup() {
    rm -rf "$STAGING_ROOT"
}
trap cleanup EXIT

ditto -x -k "$DOWNLOAD_ROOT/ImageEncoder.mlpackage.zip" "$STAGING_ROOT/image"
ditto -x -k "$DOWNLOAD_ROOT/TextEncoder.mlpackage.zip" "$STAGING_ROOT/text"
ditto -x -k "$DOWNLOAD_ROOT/tokenizer.zip" "$STAGING_ROOT/tokenizer-archive"
curl --fail --location --retry 3 --output "$STAGING_ROOT/manifest.json" "$BASE_URL/manifest.json"

IMAGE_PACKAGE="$(find "$STAGING_ROOT/image" -mindepth 1 -maxdepth 1 -type d -name '*.mlpackage' -print -quit)"
TEXT_PACKAGE="$(find "$STAGING_ROOT/text" -mindepth 1 -maxdepth 1 -type d -name '*.mlpackage' -print -quit)"
TOKENIZER_DIR="$(find "$STAGING_ROOT/tokenizer-archive" -type f -name tokenizer.json -exec dirname {} \; -quit)"

if [[ -z "$IMAGE_PACKAGE" || -z "$TEXT_PACKAGE" || -z "$TOKENIZER_DIR" ]]; then
    echo "Downloaded visual-search archives have an unexpected layout" >&2
    exit 1
fi

PREPARED_ROOT="$STAGING_ROOT/prepared"
mkdir -p "$PREPARED_ROOT"
mv "$IMAGE_PACKAGE" "$PREPARED_ROOT/ImageEncoder.mlpackage"
mv "$TEXT_PACKAGE" "$PREPARED_ROOT/TextEncoder.mlpackage"
mv "$TOKENIZER_DIR" "$PREPARED_ROOT/tokenizer"
mv "$STAGING_ROOT/manifest.json" "$PREPARED_ROOT/manifest.json"

if [[ -e "$MODEL_ROOT" ]]; then
    rm -rf "$MODEL_ROOT"
fi
mv "$PREPARED_ROOT" "$MODEL_ROOT"

echo "Visual-search runtime is ready: $MODEL_ROOT"
