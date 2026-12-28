#!/bin/bash
# launch.sh — co-process launcher for the vendored Godot environment.
# Adapted from mukunum-akisuwok-mayuk (the numbers game) launch.sh: fenced OpenCode
# client launch, --editor-only/--no-opencode, idempotent editor adoption, Xvfb
# default display, --editor + -- --mcp-server plugin forcing, loopback :9080
# health check, trap-based engine-PID cleanup (own children only).
set -u

opencode_fenced() {
  if [ -n "${OPENCODE_SESSION_ID:-}" ]; then
    echo "OpenCode launch fenced: OPENCODE_SESSION_ID present; client launch suppressed." >&2
    return 0
  fi
  if [ "${OPENCODE:-}" = "1" ]; then
    echo "OpenCode launch fenced: OPENCODE=1 present; client launch suppressed." >&2
    return 0
  fi
  return 1
}

EDITOR_ONLY=0
FORWARD_ARGS=()
for arg in "$@"; do
  case "$arg" in
  --editor-only | --no-opencode) EDITOR_ONLY=1 ;;
  *) FORWARD_ARGS+=("$arg") ;;
  esac
done

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$ROOT/dev"
GODOT_BIN="$ROOT/.godotengine/Godot_v4.8-stable_linux.x86_64"

[ -d "$PROJECT_DIR" ] || { echo "project missing: $PROJECT_DIR" >&2; exit 1; }
[ -x "$GODOT_BIN" ] || { echo "engine missing; run: scripts/provision-godot.sh" >&2; exit 1; }

GODOT_PID=""
cleanup() {
  local was_set="${GODOT_PID}" child
  if [ -n "$was_set" ] && kill -0 "$was_set" 2>/dev/null; then
    for child in $(pgrep -P "$was_set"); do kill "$child" 2>/dev/null; done
    kill "$was_set" 2>/dev/null
    wait "$was_set" 2>/dev/null
  fi
}
trap cleanup EXIT INT TERM

RUNNING_PID="$(pgrep -f -- "--path $PROJECT_DIR" | head -1)"
if [ -n "$RUNNING_PID" ]; then
  echo "Godot editor already running for this project (pid $RUNNING_PID); adopting, not duplicating."
  [ "$EDITOR_ONLY" -eq 0 ] && ! opencode_fenced && opencode "${FORWARD_ARGS[@]}" || true
  exit 0
fi

DISPLAY_MODE="${LAUNCH_DISPLAY:-xvfb}"
if [ "$DISPLAY_MODE" = "xvfb" ]; then
  XVFB_RES="${XVFB_RES:-1920x1080}"
  XVFB_CMD=(xvfb-run -a --server-args="-screen 0 ${XVFB_RES}x24")
  if ! command -v xvfb-run >/dev/null 2>&1; then
    echo "xvfb-run unavailable; install xvfb, or set LAUNCH_DISPLAY=live." >&2
    exit 1
  fi
else
  XVFB_CMD=()
fi

echo "Starting Godot editor (display: $DISPLAY_MODE)..."
# `-e` is required for project plugins to load (the godot_mcp plugin needs it);
# `-- --mcp-server` forces the plugin's server mode: :9080 binds without a
# manual Start step (observed on the numbers game rig, 2026-12-03).
"${XVFB_CMD[@]}" "$GODOT_BIN" -e --path "$PROJECT_DIR" -- --mcp-server &
GODOT_PID=$!

MCP_URL="http://127.0.0.1:9080"
mcp_up=0
for _i in $(seq 1 45); do
  kill -0 "$GODOT_PID" 2>/dev/null || { echo "Godot failed to start." >&2; exit 1; }
  if curl -s -o /dev/null --max-time 1 "$MCP_URL"; then mcp_up=1; break; fi
  sleep 1
done
[ "$mcp_up" -eq 1 ] && echo "MCP service reachable at $MCP_URL (pid $GODOT_PID)." \
  || echo "Warning: MCP service not reachable at $MCP_URL; gdmcp calls will fail until it answers." >&2

if [ "$EDITOR_ONLY" -eq 1 ]; then
  echo "Editor-only mode: client launch skipped. Ctrl-C to stop the editor."
  wait "$GODOT_PID"; exit $?
fi

if opencode_fenced; then
  wait "$GODOT_PID"; exit $?
fi
echo "Starting OpenCode..."
opencode "${FORWARD_ARGS[@]}"
