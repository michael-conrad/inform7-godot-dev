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
  # A story whose source dir carries a Cover.png additionally stages that dir's
  # cover as /story.materials — inform's "Release along with cover art." line
  # requires it (the cBlorb pass reads <project>.materials/Cover.png).
  STAGE="$(mktemp -d "${TMPDIR:-/tmp}/inform-build.XXXXXX")" || exit 1
  mkdir -p "$STAGE/Source"
  cp "$ROOT/$SRC" "$STAGE/Source/story.ni"
  # The compiler runs as root and writes root-owned outputs into the mounted
  # stage; the stage is reclaimed below via an entrypoint-override chown using
  # the same (local) image — a non-root `docker -u` run fails here because the
  # image's entrypoint itself is not executable for a non-root user.
  MAT_OPT="run --rm -v $STAGE:/story.inform"
  if [ -f "$ROOT/$(dirname "$SRC")/Cover.png" ]; then
    MATSTAGE="$(mktemp -d "${TMPDIR:-/tmp}/inform-mat.XXXXXX")" || exit 1
    cp "$ROOT/$(dirname "$SRC")/Cover.png" "$MATSTAGE/Cover.png"
    MAT_OPT="run --rm -v $STAGE:/story.inform -v $MATSTAGE:/story.materials"
  fi
  if docker $MAT_OPT alanbchristie/inform-compiler; then
    mv "$STAGE/story.ulx" "$OUT/$NAME.ulx"
    # Reclaim the stage: the compiler ran as root, so chown it back to the
    # invoking user through the same image (entrypoint override), then clean.
    RECLAIM_OPT="-v $STAGE:/w"
    RECLAIM_DIRS="/w"
    if [ -n "${MATSTAGE:-}" ]; then
      RECLAIM_OPT="$RECLAIM_OPT -v $MATSTAGE:/m"
      RECLAIM_DIRS="$RECLAIM_DIRS /m"
    fi
    docker run --rm --entrypoint bash $RECLAIM_OPT \
      alanbchristie/inform-compiler -c "chown -R $(id -u):$(id -g) $RECLAIM_DIRS" \
      >/dev/null 2>&1 || true
    rm -rf "$STAGE" 2>/dev/null || true
    if [ -n "${MATSTAGE:-}" ]; then rm -rf "$MATSTAGE" 2>/dev/null || true; fi
    exit 0
  fi
  CODE=$?
  rm -rf "$STAGE" 2>/dev/null || true
  if [ -n "${MATSTAGE:-}" ]; then rm -rf "$MATSTAGE" 2>/dev/null || true; fi
  exit $CODE
else
  echo "no inform7 CLI and no docker; install one (see docs)" >&2; exit 1
fi
echo "wrote $OUT/$NAME.ulx"
