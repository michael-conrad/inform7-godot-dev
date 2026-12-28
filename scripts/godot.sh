#!/bin/sh
# Ad-hoc engine invocation wrapper (headless runs, imports, harnesses) against the
# .godotengine/ vendored binary — NOT the MCP route (that goes through launch.sh's
# editor instance). Isolated editor home per the numbers game's test-home hygiene.
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BIN="$ROOT/.godotengine/Godot_v4.8-stable_linux.x86_64"
[ -x "$BIN" ] || { echo "engine missing; run: scripts/provision-godot.sh" >&2; exit 1; }
ISOLATED="${GODOT_ISOLATED_HOME:-$ROOT/.godot-home/dev}"
mkdir -p "$ISOLATED"
XDG_DATA_HOME="$ISOLATED" XDG_CONFIG_HOME="$ISOLATED" XDG_CACHE_HOME="$ISOLATED" \
  exec "$BIN" --path "$ROOT/dev" "$@"
