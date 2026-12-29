#!/bin/sh
# Compile an Inform 7 story source (.ni) to a Glulx story file.
#   scripts/build_story.sh <path-to.ni> <output-name>   e.g. cloak
# Prefers a local inform7 CLI; falls back to the community Docker image.
# (The Inform compiler is never part of the runtime — offline build step only.)
set -eu
SRC="${1:?usage: build_story.sh <story.ni> <name>}"
NAME="${2:?usage: build_story.sh <story.ni> <name>}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/dev/builds"
mkdir -p "$OUT"
if command -v inform7 >/dev/null 2>&1; then
  inform7 -compile -o "$OUT/$NAME.ulx" "$SRC"   # TODO(M0): validate CLI flags against installed version
elif command -v docker >/dev/null 2>&1; then
  # The alanbchristie/inform-compiler image's entrypoint expects a story
  # "project" dir at /story.inform with Source/story.ni, and emits
  # /story.inform/story.ulx. Stage the layout in a temp dir, run, copy out.
  STAGE="$(mktemp -d "${TMPDIR:-/tmp}/inform-build.XXXXXX")" || exit 1
  mkdir -p "$STAGE/Source"
  cp "$ROOT/$SRC" "$STAGE/Source/story.ni"
  if docker run --rm -v "$STAGE:/story.inform" alanbchristie/inform-compiler; then
    mv "$STAGE/story.ulx" "$OUT/$NAME.ulx"
    rm -rf "$STAGE"
    exit 0
  fi
  CODE=$?
  rm -rf "$STAGE"
  exit $CODE
else
  echo "no inform7 CLI and no docker; install one (see docs)" >&2; exit 1
fi
echo "wrote $OUT/$NAME.ulx"
