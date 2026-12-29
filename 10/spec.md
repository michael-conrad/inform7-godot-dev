# Spec — Build the sample story under the current Inform generation (known-good adopted sample; no synthetic or era-frozen sources)

## Intent and Executive Summary

**Problem Statement:** The documented story-build command (`scripts/build_story.sh dev/addons/glulxe_gd/test/games/cloak_of_darkness/cloak.ni cloak`) cannot compile the sample source under the current Inform generation: the game text carries 2010-era phrasings (`change (property) to`, `end the game …`, implicit scoring) that current libraries removed. Executed reproduction (2026-12-29): the latest obtainable image (`alanbchristie/inform-compiler:latest`; its `ni` self-reports build 6M62) fails the identical 5 problems on the current text — "Translation failed: 5 problems found"; the failure class was first exercised 2026-12-28 during #7's SC-3.

**Root Cause / Motivation:** The sample text is the March-2007 canonical Cloak of Darkness I7 source. Its phrasing contract does not exist in any current compiler, and no compatibility mode restores it. Three routes the developer rejected (2026-12-29): provisioning an era-frozen 6G60 toolchain ("cargo cult… bitrot"); hand-modernizing the 2007 text (a hand-edited, never-tested file is synthetic test data — every transcript validation built on it is invalid in principle); and keeping the sample game inside the interpreter submodule, where the skeleton commit placed it. The standing directive: *"modern, no cargo culting, no bitrot; we need to use a gamebook already known to work with inform 7."*

**Approach Chosen:** The sample game is harness test content, not interpreter content — it moves to the parent's own test tree. The parent adopts a sample game already known to compile under the current Inform generation (an upstream-maintained current-Inform-compatible source: the Inform distribution's own example library or an equivalent maintained canon source) at `dev/test/games/<game>/`; the documented build command compiles it through `scripts/build_story.sh` with the current Inform (a local `inform7` CLI, or the maintainer-current community docker image through the existing docker fallback, whichever the machine has); a landing-record README beside the game states its provenance, the acceptance move script, and the game's own terminal shape; docs and the docs' command paths update to the adopted sample. The stale 2007 text leaves the interpreter submodule via sibling inform7-godot#1 (removal only — no submodule game authoring).

**Key Design Decisions:** The game file lives in the parent (architecture directive: the submodule is the interpreter; test content is parent-owned). The build tooling stays inside the parent's documented `scripts/build_story.sh` interface (R-2). No vintage compiler is provisioned or pinned anywhere; no synthetic hand-edited source enters the acceptance chain (R-2). The acceptance gate itself is unchanged — it diffs the built game's transcript against the reference interpreter — and it is meaningful exactly because the game source is verified known-good, not synthetic.

**User Intent / Original Prompt:** Developer directives (2026-12-28): "these are your specs to accomplish the project" — fix the build. Developer direction (2026-12-29): "modern, no cargo culting, no bitrot"; "we need to use a gamebook already known to work with inform 7"; "otherwise all the fucking validations are defective in principle as you are now using synthetic data which is not a valid test"; "why are you placing the game file inside the submodule which is only the interpreter?"

**Revision record (2026-12-29):** two revisions, both whole-artifact. First: approach spine flipped from era-frozen verbatim route to adopted known-good sample (vintage-provisioning route, hand-modernization alternative, and byte-verbatim provenance requirements deleted). Second: the spanning split dissolved per the developer's architecture ruling — the sample game's home is the parent's test tree, so the per-repo split's submodule side reduces to removal of the stale text (inform7-godot#1 re-scoped) and every requirement re-homes under this spec. Cross-concern stacking: sibling #1's removal commit precedes this spec's route commit; the parent pointer bump rides the route commit after that merge; SC-1/SC-2 instruments run at the route commit; SC-3 reads the resulting state.

## Not Included

- The stale submodule sample removal itself — that rides sibling inform7-godot#1 (a deletion only; no submodule game authoring per the architecture ruling).
- The `build_story.sh` docker-invocation defect (exit 127) — fixed under inform7-godot-dev#7 R-6 (2026-12-28, commit `98080e0`-branch).
- The sibling text corrections (#7), the recursive-form fix (#6), the gitignore fix (#8) — separate specs.
- Reference-interpreter provisioning (`build_reference.sh`) — independent of story compilation; unaffected.

## Requirements

- R-1: The documented command `scripts/build_story.sh dev/test/games/<game>/<source>.ni <name>` SHALL exit 0 and produce `dev/builds/<name>.ulx`, compiling the adopted known-good sample in the parent's test tree with the current Inform generation.
- R-2 (SHALL NOT): No vintage or era-frozen Inform toolchain SHALL be provisioned, pinned, or documented; no synthetic (hand-modernized or hand-rolled) sample source SHALL enter the acceptance chain; no build toolchain outside the `scripts/build_story.sh` documented interface; no submodule source change in this work's route commit.
- R-3 (landing record): the adopted game's README (in its `dev/test/games/<game>/` folder) SHALL state the upstream source it came from and the Inform it is known to compile with; the acceptance move script the transcript instrument uses; and the game's own terminal shape (its win/loss outcome conditions and scoring structure) — the anchor SC-2's instrument binds to.
- R-4: The parent's docs SHALL match the landed route: `docs/repo-setup.md` and the AGENTS.md harness section name the current-compiler route and the adopted sample's canonical build command; and the sweep population (this spec's tracked parent-owned text surfaces — `README.md`, `AGENTS.md`, everything under `docs/`, the guidance text of `scripts/*.sh`, the `dev/` bootstrap sources; the `.issues/` stores and the `.opencode/` deck are explicitly outside the population) carries zero matching occurrences of the pattern set `{cloak_of_darkness, byte-verbatim, verbatim source, 6G60}` and no statement of a byte-verbatim-2007-source compile requirement.
- R-5: After sibling #1's removal commit merges, the parent's recorded submodule pointer for `dev/addons/glulxe_gd` SHALL be bumped to that commit, the bump riding a real parent-repo change (the route/docs commit), never a pointer-only commit.

## Cost Frame

- SC-1: acting — one docker/toolchain build run per attempt; skipping — the harness's compile step stays broken, blocking every later roadmap phase's transcripts.
- SC-2: acting — one interpreter transcript run; skipping — a built-but-broken game ships into the M1 diff.
- SC-3/SC-4/SC-5: acting — one pointer/absence read, one route-commit scope read, one pattern sweep, and two doc/record read-backs; skipping — a stale pointer, stale docs, or an unanchored landing record silently contradicts the landed route.

## Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | The documented command builds the adopted sample with the current compiler | behavioral | run the documented command naming the adopted sample's canonical path; assert exit 0 and `dev/builds/<name>.ulx` exists |
| SC-2 | The compiled game's own transcript is sane (build-input sanity, not byte-verification) | behavioral | run the `.ulx` under the reference interpreter (`build_reference.sh`'s glulxe) through the acceptance move script R-3's landing record states; assert the stated terminal shape (the game's win/loss outcome and scoring conditions, as the landing record defines them) and no interpreter errors |
| SC-3 | Sample lives in the parent tree; the submodule carries no stale game text; the route commit respects the boundaries | structural | the adopted sample exists at the documented `dev/test/games/` path; after #1's merge: `git submodule status dev/addons/glulxe_gd` resolves to the removal commit's pointer state and the submodule's `test/games/cloak_of_darkness/` no longer exists; and the route commit's `git show --stat` lists only the submodule pointer bump plus R-4's enumerated parent-owned surfaces (zero content changes under `dev/addons/`, zero build entry points outside `scripts/build_story.sh`, and the docker route still referencing the maintainer-current unpinned image — no version-pinned vintage route) |
| SC-4 | Docs match the landed route | structural | read-back: `docs/repo-setup.md` + AGENTS.md harness statement name the current-compiler route and the adopted sample's command; and a text sweep over R-4's enumerated sweep population (`.issues/` stores and `.opencode/` excluded) asserts zero occurrences of each pattern in `{cloak_of_darkness, byte-verbatim, verbatim source, 6G60}`; and the same population's read-back asserts no byte-verbatim-2007-source compile requirement statement |
| SC-5 | The landing record states its provisions (and grounds the no-synthetic-source negative) | structural | read-back over the adopted game's README: it states the upstream source the game came from, the Inform generation it is known to compile with, the acceptance move script SC-2's instrument uses, and the game's terminal shape SC-2 asserts; the stated upstream source is an upstream-maintained current-Inform-compatible source (never a hand-modernized or hand-rolled source) |

## Traceability

| Requirement | Verifying criteria |
|---|---|
| R-1 (documented command builds adopted sample) | SC-1 |
| R-2 (no vintage toolchain; no synthetic source; no toolchain outside the interface; no submodule change in the route commit) | SC-3 (interface-only route + zero submodule content changes + no version-pinned vintage route), SC-4 (`6G60`-class pattern negatives in the documented population), SC-5 (provenance statement grounds the no-synthetic-source negative) |
| R-3 (landing record provisions) | SC-5 (content read-back), SC-2 (consumer instrument) |
| R-4 (docs match the route) | SC-4 |
| R-5 (pointer bump rides a real parent change) | SC-3 (post-merge pointer state + route-commit scope) |

## Dependencies

| Reference | Relationship | Status |
|---|---|---|
| inform7-godot#1 | removal of the stale 2007 sample from the submodule; SC-3 consumes its merged commit via R-5's pointer bump | sibling spec, filed 2026-12-29 |
| inform7-godot-dev#5 | R-4/SC-5 (open) hard-code the superseded `dev/addons/glulxe_gd/test/games/cloak_of_darkness/cloak.ni` build command; the corrected documented command this spec delivers (R-4/SC-4) supersedes those provisions | open |
| inform7-godot-dev#7 | delivered R-6 (docker fallback invocation fix); SC-1's command runs only because of it; #7's SC-3-disposition section (closed) carries the routing pointer to this spec — this spec's SC-1 on the adopted sample is that disposition's equivalent | closed, delivered |
