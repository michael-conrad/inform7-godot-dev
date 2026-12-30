#!/bin/sh
# Build the reference interpreter (glulxe + cheapglk) used as the acceptance oracle.
# Installs into .tools/ref-terp/ (never committed).
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$ROOT/.tools/ref-terp/src"
BIN="$ROOT/.tools/ref-terp/bin"
if [ -x "$BIN/glulxe" ]; then echo "reference interpreter already built: $BIN/glulxe"; exit 0; fi
mkdir -p "$SRC" "$BIN"
git clone --quiet --depth 1 https://github.com/erkyrath/glulxe "$SRC/glulxe"
git clone --quiet --depth 1 https://github.com/erkyrath/cheapglk "$SRC/cheapglk"
# glulxe links cheapglk; upstream layout: point Makefile at the cheapglk tree.
cp "$SRC/glulxe/"*.c "$SRC/glulxe/"*.h "$SRC/cheapglk/"
cd "$SRC/cheapglk"
make glulxe
cp glulxe "$BIN/glulxe"
# glulxdump: header/memory-map dump oracle for the M0 exit gate (SC-2 diff instrument).
# glulxdump ships in the glulxe tree and includes opcodes.h from there; it defines
# its own glk_* stubs, so compile it standalone with an include path to the glulxe
# headers (verified 2026-12-29: cc -O2 -I../glulxe against the shallow-cloned upstream).
cp "$SRC/glulxe/glulxdump.c" "$SRC/cheapglk/"
cc -O2 -I"$SRC/glulxe" -o "$BIN/glulxdump" "$SRC/cheapglk/glulxdump.c"
echo "reference interpreter: $BIN/glulxe; oracle: $BIN/glulxdump (TODO(M0): validate make targets upstream)"
