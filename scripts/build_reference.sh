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
echo "reference interpreter: $BIN/glulxe (TODO(M0): validate make targets upstream)"
