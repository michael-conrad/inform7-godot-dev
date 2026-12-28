#!/bin/bash
# run-tests.sh — headless harness entry (turn-diff transcript oracle, roadmap M1+).
# Audio note (adopted from the numbers game SOP #168/#60): when M5 sound tests land,
# headless runs must use an explicit real audio routing (never the default dummy),
# with per-run capture — do not let the default dummy driver hide sound regressions.
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
"$ROOT/scripts/godot.sh" --headless --script res://addons/glulxe_gd/test/harness/turn_diff.gd "$@"
