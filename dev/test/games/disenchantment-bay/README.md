# Disenchantment Bay — adopted known-good sample story

## Provenance

- **Upstream source:** The Inform distribution's own sample project —
  `ganelson/inform` at `resources/Sample Projects/Disenchantment Bay/`,
  the compiler's own maintained canon source.
  - Story: https://raw.githubusercontent.com/ganelson/inform/master/resources/Sample%20Projects/Disenchantment%20Bay/Disenchantment%20Bay.i7
  - Cover: https://raw.githubusercontent.com/ganelson/inform/master/resources/Sample%20Projects/Disenchantment%20Bay/Cover.png
- The two files above are stored byte-for-byte as fetched from upstream
  (the story file is CRLF upstream; git EOL normalisation is disabled for
  this directory via repo-local `.git/info/attributes`). No hand edits;
  the `Release along with cover art.` line is upstream and the cover PNG it
  names sits beside the source for the build route.

## Compiler

Known-good with the current Inform generation: verified exit 0 on
**Inform 7 build 6M62** (the `alanbchristie/inform-compiler:latest`
community image, `ni` 6.33/lib 6/12N) — the route `scripts/build_story.sh`
uses when no local `inform7` CLI exists; the image's entrypoint
auto-generates the project's `uuid.txt`, and the cover art stages as
`/story.materials` (verified 2026-12-29).

## Build

```sh
scripts/build_story.sh dev/test/games/disenchantment-bay/Disenchantment\ Bay.i7 disenchantment-bay
# → dev/builds/disenchantment-bay.ulx (exit 0)
```

## Acceptance move script

The move script is the game's own walkthrough — the three upstream `Test`
scripts in the source text, flattened to one line each and played in order
(`test first`, `test second`, `test third`):

```
x captain
open case
i
ask captain for the key
give beer to captain
open bench
x nets
get nets
get coke
give coke to captain
s
open chest
drop nets
get glacier ice
get nets
get glacier ice
g
put glacier ice in chest
get coke
put coke in chest
x coke
g
g
g
get coke
n
give coke to captain
ask captain for key
open case
get rods
```

## Terminal shape (what the transcript instrument asserts)

- **Win:** taking the fishing rods (after the key exchange) ends the story
  finally — transcript shows `Success is yours! (Now if only you knew
  anything about fishing.)` followed by

  ```
      *** The End ***
  ```

- **Scoring:** the game uses scoring; `The maximum score is 5` in the
  source. On this walkthrough the win line reads `In that game you scored
  5 out of a possible 5, in 30 turns.`
- **Loss:** the game has no lose state — its only endings are this win and
  the ordinary `QUIT` prompt (`Are you sure you want to quit?`); a defeat
  branch does not exist in the source, so the instrument asserts win +
  scoring shape and no interpreter errors, and treats any other `***`
  ending banner as a failure.
- **Interpreter sanity:** the move script runs clean under the reference
  interpreter (`.tools/ref-terp/bin/glulxe`) — no interpreter errors,
  exit 0.
