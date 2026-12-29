# Spec — Build the sample story under the current Inform generation (modernized cloak source; no era-frozen toolchains)

## Intent and Executive Summary

**Problem Statement:** The documented story-build command (`scripts/build_story.sh dev/addons/glulxe_gd/test/games/cloak_of_darkness/cloak.ni cloak`) cannot compile the submodule's sample source under the current Inform generation: the source carries 2010-era phrasings (`change (property) to`, `end the game …`, implicit scoring) that current libraries removed. Executed reproduction (2026-12-29): the latest obtainable image (`alanbchristie/inform-compiler:latest`; its `ni` self-reports Inform 7 build 6M62) fails the identical 5 problems on the current source — "Translation failed: 5 problems found"; the failure class was first exercised 2026-12-28 during #7's SC-3 (probe evidence across alanbchristie/katre/jkmatila images).

**Root Cause / Motivation:** The sample source is the March-2007 canonical Cloak of Darkness I7 text. Its phrasing contract does not exist in any current compiler, and no compatibility mode restores it. This spec's originally-filed approach — provisioning an era-frozen 2010-era (6G60) toolchain to compile the byte-verbatim source — was **cargo cult** with real bitrot cost: fossil-hunting for and pinning a 15-year-old compiler. The developer directive of 2026-12-29 superseded it: *"modern, no cargo culting, no bitrot"* — the sample source modernizes to current phrasing, and the build route targets the current compiler generation. The byte-verbatim provenance requirement is deleted everywhere it appeared (R-level, SC-level, docs).

**Approach Chosen:** One job split per the single-repo rule across two repositories, named by qualified reference:
- **Sibling (inform7-godot#2):** the submodule modernizes `test/games/cloak_of_darkness/cloak.ni` to current Inform phrasing, preserving the game's semantics so the acceptance-gate transcript shape (win/loss flow, scoring, room/object set) is unchanged.
- **This spec (parent):** the build route and its documentation — the documented command compiles the modernized source with the current Inform generation (a local `inform7` CLI, or the maintainer-current community docker image through the existing `scripts/build_story.sh` docker fallback, whichever the machine has), and the parent commits the submodule pointer bump riding the sibling's merge.

**Key Design Decisions:** The build tooling stays inside the parent's documented `scripts/build_story.sh` interface (R-3); no vintage compiler is provisioned or pinned anywhere (R-2); docs never again state a byte-verbatim-2007 compile requirement (R-4). The acceptance gate itself is unchanged — it diffs the built game's transcript against the reference interpreter — and it needs the game to compile and play the canonical game, not the source to be a 2007 byte-fossil.

**User Intent / Original Prompt:** Developer directives (2026-12-28): "these are your specs to accomplish the project" — fix the build. Developer direction (2026-12-29): the claim that the book cannot compile under latest Inform stands as observed fact on current source, but the fix is modern, not a vintage toolchain ("modern, no cargo culting, no bitrot").

**Superseded content (deleted in this revision, not retained elsewhere):** the 6G60 provisioning route; R-level verbatim-preservation requirement; SC-level `git diff -- cloak.ni` empty check (its intent is replaced by SC-3's pointer/modernization check); the era release-note chronology research as operative content (the surviving operative fact is one line, in Problem Statement above). The revision's scoping verdict: whole-artifact — the approach spine flipped, so every section was re-derived; the revision slims the era archaeology and adds the sibling dependency. Cross-concern stacking: the sibling spec's merge lands before this spec's route commit; the parent pointer bump rides that merge; SC-1/SC-2 instruments run only at/after the pointer bump; SC-3 names the sibling's merged commit as its object.

## Not Included

- Submodule content work itself (the `cloak.ni` modernization) — that is the sibling spec inform7-godot#2's entire scope (split discipline: spanning requirement, one spec per repository).
- The `build_story.sh` docker-invocation defect (exit 127) — fixed under inform7-godot-dev#7 R-6 (2026-12-28, commit `98080e0`-branch).
- The sibling text corrections (#7), the recursive-form fix (#6), the gitignore fix (#8) — separate specs.
- Reference-interpreter provisioning (`build_reference.sh`) — independent of story compilation; unaffected.

## Requirements

- R-1: The documented command `scripts/build_story.sh dev/addons/glulxe_gd/test/games/cloak_of_darkness/cloak.ni cloak` SHALL exit 0 and produce `dev/builds/cloak.ulx`, compiling the submodule's current sample source (post-sibling-modernization) with the current Inform generation.
- R-2 (SHALL NOT): No vintage or era-frozen Inform toolchain SHALL be provisioned, pinned, or documented (no 6G60-era image hunting, no version-pinned fossil route); no build toolchain outside the `scripts/build_story.sh` documented interface.
- R-3: At this spec's route commit, the parent's recorded submodule pointer for `dev/addons/glulxe_gd` SHALL resolve to the submodule commit carrying the modernized sample source (the sibling record's merged commit); the pointer bump rides a real parent-repo change (the route/docs commit), never a pointer-only commit.
- R-4: The parent's docs SHALL match the landed route: `docs/repo-setup.md` and the AGENTS.md harness section name the current-compiler route, and no parent-owned surface states a byte-verbatim-2007-source compile requirement.

## Cost Frame

- SC-1: acting — one docker/toolchain build run per attempt; skipping — the harness's compile step stays broken, blocking every later roadmap phase's transcripts.
- SC-2: acting — one interpreter transcript run; skipping — a built-but-broken game ships into the M1 diff.
- SC-3/SC-4: acting — one pointer read and two doc read-backs; skipping — a stale pointer or stale docs silently contradict the landed route.

## Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | The documented command builds the story from the modernized source | behavioral | run `scripts/build_story.sh dev/addons/glulxe_gd/test/games/cloak_of_darkness/cloak.ni cloak`; assert exit 0 and `dev/builds/cloak.ulx` exists |
| SC-2 | The compiled game's own transcript is sane (build-input sanity, not byte-verification) | behavioral | run the `.ulx` under the reference interpreter (`build_reference.sh`'s glulxe) through the opening moves (`look`, `north`, `drop cloak`, `east`, `hang cloak`, `west`, `x message`, `south`); assert a clean win/loss transcript shape the game defines |
| SC-3 | Submodule pointer carries the modernized source | structural | at the route commit: `git submodule status dev/addons/glulxe_gd` resolves to the sibling record's merged commit, and `git -C dev/addons/glulxe_gd log -1 -- test/games/cloak_of_darkness/cloak.ni` names that modernization commit |
| SC-4 | Docs match the landed route | structural | read-back: `docs/repo-setup.md` + AGENTS.md harness statement name the current-compiler route; no verbatim-2007 compile requirement remains on parent-owned surfaces |

## Dependencies

| Reference | Relationship | Status |
|---|---|---|
| inform7-godot#2 | the submodule modernization whose merge supplies the compileable source (SC-1/SC-2) and the commit SC-3 names | sibling spec, filed 2026-12-29 |
| inform7-godot-dev#7 | delivered R-6 (docker fallback invocation fix); SC-1's command runs only because of it | delivered branch work |
| inform7-godot-dev#5 | SC-3 of #5 routes here (this spec's SC-1 is #5's SC-3 equivalent) | open |
