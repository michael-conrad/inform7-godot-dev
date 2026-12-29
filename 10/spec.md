# Spec — Build the sample story under the current Inform generation (known-good adopted sample; no synthetic or era-frozen sources)

## Intent and Executive Summary

**Problem Statement:** The documented story-build command (`scripts/build_story.sh dev/addons/glulxe_gd/test/games/cloak_of_darkness/cloak.ni cloak`) cannot compile the submodule's sample source under the current Inform generation: the source carries 2010-era phrasings (`change (property) to`, `end the game …`, implicit scoring) that current libraries removed. Executed reproduction (2026-12-29): the latest obtainable image (`alanbchristie/inform-compiler:latest`; its `ni` self-reports Inform 7 build 6M62) fails the identical 5 problems on the current source — "Translation failed: 5 problems found"; the failure class was first exercised 2026-12-28 during #7's SC-3.

**Root Cause / Motivation:** The sample source is the March-2007 canonical Cloak of Darkness I7 text. Its phrasing contract does not exist in any current compiler, and no compatibility mode restores it. This spec's originally-filed approach — provisioning an era-frozen 2010-era (6G60) toolchain to compile the byte-verbatim source — was cargo cult with real bitrot cost, and is superseded. A middle route the developer also rejected (2026-12-29): hand-modernizing the 2007 text — a hand-edited, never-tested source is synthetic test data, and every transcript validation built on it would be invalid in principle. The standing directive, 2026-12-29: *"modern, no cargo culting, no bitrot"* + *"we need to use a gamebook already known to work with inform 7"* — the sample game is replaced by one already known to compile with the current Inform 7, and the build route targets the current compiler generation.

**Approach Chosen:** One job split per the single-repo rule across two repositories, named by qualified reference:
- **Sibling (inform7-godot#1):** the submodule replaces the 2007 `cloak_of_darkness` sample with a sample game already known to compile under the current Inform generation — an upstream-maintained current-Inform-compatible source (the Inform distribution's own example library or an equivalent maintained canon source), never a hand-modernized or hand-rolled source, with the executed compile as the known-good evidence.
- **This spec (parent):** the build route and its documentation — the documented command compiles the adopted sample with the current Inform generation (a local `inform7` CLI, or the maintainer-current community docker image through the existing `scripts/build_story.sh` docker fallback, whichever the machine has), and the parent commits the submodule pointer bump riding the sibling's merge.

**Key Design Decisions:** The build tooling stays inside the parent's documented `scripts/build_story.sh` interface (R-3); no vintage compiler is provisioned or pinned anywhere and no synthetic hand-edited source enters the acceptance chain (R-2); docs name the current route and the adopted sample, with no byte-verbatim-2007 compile claim remaining (R-4). The acceptance gate itself is unchanged — it diffs the built game's transcript against the reference interpreter — and it is meaningful exactly because the game source is verified known-good, not synthetic.

**User Intent / Original Prompt:** Developer directives (2026-12-28): "these are your specs to accomplish the project" — fix the build. Developer direction (2026-12-29): the spec's era-frozen toolchain premise rejected ("modern, no cargo culting, no bitrot"); the hand-modernization route rejected as synthetic data ("we need to use a gamebook already known to work with inform 7"; "otherwise all the fucking validations are defective in principle as you are now using synthetic data which is not a valid test").

**Revision record (2026-12-29):** scoping verdict whole-artifact — the approach spine flipped from era-frozen verbatim-route to adopted-known-good-sample, so every section was re-derived; the revision deletes the vintage-provisioning route, the hand-modernization alternative, and all byte-verbatim provenance requirements. Cross-concern stacking: the sibling spec's merge lands before this spec's route commit; the parent pointer bump rides that merge; SC-1/SC-2 instruments run only at/after the pointer bump; SC-3 names the sibling's merged commit (and the adopted sample it carries) as its object.

## Not Included

- The submodule-side sample adoption work itself — that is sibling spec inform7-godot#1's entire scope (split discipline: spanning requirement, one spec per repository).
- The `build_story.sh` docker-invocation defect (exit 127) — fixed under inform7-godot-dev#7 R-6 (2026-12-28, commit `98080e0`-branch).
- The sibling text corrections (#7), the recursive-form fix (#6), the gitignore fix (#8) — separate specs.
- Reference-interpreter provisioning (`build_reference.sh`) — independent of story compilation; unaffected.

## Requirements

- R-1: The documented command `scripts/build_story.sh <adopted-sample-source-path> <name>` SHALL exit 0 and produce the matching `dev/builds/<name>.ulx`, compiling the submodule's adopted known-good sample with the current Inform generation; the parent's docs state the adopted sample's canonical path in the documented command (the `cloak_of_darkness` path no longer appears).

> *The adopted sample's exact path and name are the sibling spec's landing decision; this spec's instruments bind to whatever canonical path the docs state after the sibling merge.*

- R-2 (SHALL NOT): No vintage or era-frozen Inform toolchain SHALL be provisioned, pinned, or documented (no 6G60-era image hunting, no version-pinned fossil route); no synthetic (hand-modernized or hand-rolled) sample source SHALL enter the acceptance chain; no build toolchain outside the `scripts/build_story.sh` documented interface.
- R-3: At this spec's route commit, the parent's recorded submodule pointer for `dev/addons/glulxe_gd` SHALL resolve to the submodule commit carrying the adopted sample (the sibling record's merged commit); the pointer bump rides a real parent-repo change (the route/docs commit), never a pointer-only commit.
- R-4: The parent's docs SHALL match the landed route: `docs/repo-setup.md` and the AGENTS.md harness section name the current-compiler route and the adopted sample's canonical build command, and no parent-owned surface states a byte-verbatim-2007-source compile requirement.

## Cost Frame

- SC-1: acting — one docker/toolchain build run per attempt; skipping — the harness's compile step stays broken, blocking every later roadmap phase's transcripts.
- SC-2: acting — one interpreter transcript run; skipping — a built-but-broken game ships into the M1 diff.
- SC-3/SC-4: acting — one pointer read and two doc read-backs; skipping — a stale pointer or stale docs silently contradict the landed route.

## Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | The documented command builds the adopted sample with the current compiler | behavioral | run the documented command naming the adopted sample's canonical path; assert exit 0 and the matching `dev/builds/<name>.ulx` exists |
| SC-2 | The compiled game's own transcript is sane (build-input sanity, not byte-verification) | behavioral | run the `.ulx` under the reference interpreter (`build_reference.sh`'s glulxe) through the game's stated opening-move script; assert a clean transcript shape the game itself defines |
| SC-3 | Submodule pointer carries the adopted sample | structural | at the route commit: `git submodule status dev/addons/glulxe_gd` resolves to the sibling record's merged commit, and that commit contains the adopted sample (not the 2007 text) |
| SC-4 | Docs match the landed route | structural | read-back: `docs/repo-setup.md` + AGENTS.md harness statement name the current-compiler route and the adopted sample's command; no verbatim-2007 compile requirement remains on parent-owned surfaces |

## Dependencies

| Reference | Relationship | Status |
|---|---|---|
| inform7-godot#1 | the sample adoption whose merge supplies the compileable game (SC-1/SC-2) and the commit SC-3 names | sibling spec, filed 2026-12-29 |
| inform7-godot-dev#7 | delivered R-6 (docker fallback invocation fix); SC-1's command runs only because of it | delivered branch work |
| inform7-godot-dev#5 | SC-3 of #5 routes here (this spec's SC-1, on the adopted sample, is #5's SC-3 equivalent) | open |
