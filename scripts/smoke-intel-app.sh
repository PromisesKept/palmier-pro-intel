#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="${1:-$ROOT/.build/PalmierPro-Intel.app}"
BIN="$APP/Contents/MacOS/PalmierPro"
LOG_FILE="$(mktemp "${TMPDIR:-/tmp}/palmier-intel-smoke.XXXXXX")"
HEADER_FILE="$(mktemp "${TMPDIR:-/tmp}/palmier-intel-mcp-headers.XXXXXX")"
BODY_FILE="$(mktemp "${TMPDIR:-/tmp}/palmier-intel-mcp-body.XXXXXX")"
LIST_BODY_FILE="$(mktemp "${TMPDIR:-/tmp}/palmier-intel-mcp-list.XXXXXX")"
TEST_HOME="$(mktemp -d "${TMPDIR:-/tmp}/palmier-intel-smoke-home.XXXXXX")"
APP_PID=""

cleanup() {
  if [ -n "$APP_PID" ] && kill -0 "$APP_PID" 2>/dev/null; then
    kill "$APP_PID" 2>/dev/null || true
    wait "$APP_PID" 2>/dev/null || true
  fi
  rm -f "$LOG_FILE" "$HEADER_FILE" "$BODY_FILE" "$LIST_BODY_FILE"
  rm -rf "$TEST_HOME"
}
trap cleanup EXIT INT TERM

"$ROOT/scripts/verify-intel-app.sh" "$APP"

if lsof -nP -iTCP:19789 -sTCP:LISTEN >/dev/null 2>&1; then
  echo "error: MCP port 19789 is already in use" >&2
  exit 1
fi

CFFIXED_USER_HOME="$TEST_HOME" \
PALMIER_TEST_HOME="$TEST_HOME" \
  "$BIN" >"$LOG_FILE" 2>&1 &
APP_PID=$!

READY=false
for _ in $(seq 1 80); do
  if ! kill -0 "$APP_PID" 2>/dev/null; then
    echo "error: Intel app exited during launch" >&2
    sed -n '1,160p' "$LOG_FILE" >&2
    exit 1
  fi
  if curl --silent --fail http://127.0.0.1:19789/.well-known/oauth-protected-resource >/dev/null; then
    READY=true
    break
  fi
  sleep 0.25
done
[ "$READY" = true ] || {
  echo "error: MCP service did not become ready" >&2
  sed -n '1,160p' "$LOG_FILE" >&2
  exit 1
}

REQUEST_BODY='{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"intel-runtime-smoke","version":"1"}}}'
curl --silent --show-error --fail \
  --dump-header "$HEADER_FILE" \
  --output "$BODY_FILE" \
  --request POST \
  --header 'Content-Type: application/json' \
  --header 'Accept: application/json, text/event-stream' \
  --header 'MCP-Protocol-Version: 2025-06-18' \
  --data "$REQUEST_BODY" \
  http://127.0.0.1:19789/mcp

grep -qi '^MCP-Session-Id:' "$HEADER_FILE" || {
  echo "error: MCP initialize returned no session" >&2
  exit 1
}
grep -q '"serverInfo":{"name":"palmier-pro"' "$BODY_FILE" || {
  echo "error: MCP initialize returned an unexpected server identity" >&2
  exit 1
}
grep -q '"tools":{"listChanged":true}' "$BODY_FILE" || {
  echo "error: MCP initialize did not advertise tool capability" >&2
  exit 1
}

SESSION_ID="$(awk 'BEGIN { IGNORECASE=1 } /^MCP-Session-Id:/ { gsub("\r", "", $2); print $2 }' "$HEADER_FILE")"
curl --silent --show-error --fail \
  --output "$LIST_BODY_FILE" \
  --request POST \
  --header 'Content-Type: application/json' \
  --header 'Accept: application/json, text/event-stream' \
  --header 'MCP-Protocol-Version: 2025-06-18' \
  --header "MCP-Session-Id: $SESSION_ID" \
  --data '{"jsonrpc":"2.0","id":2,"method":"tools/list"}' \
  http://127.0.0.1:19789/mcp

for tool in manage_project get_timeline export_project detect_beats generate_video; do
  grep -q "\"name\":\"$tool\"" "$LIST_BODY_FILE" || {
    echo "error: MCP tools/list omitted required Intel tool $tool" >&2
    exit 1
  }
done
for tool in denoise_audio remove_silence; do
  if grep -q "\"name\":\"$tool\"" "$LIST_BODY_FILE"; then
    echo "error: MCP tools/list exposed unsupported Intel tool $tool" >&2
    exit 1
  fi
done

echo "Intel app runtime smoke passed"
echo "  launch: stable"
echo "  MCP: initialized with a stateful session and validated tool discovery"
