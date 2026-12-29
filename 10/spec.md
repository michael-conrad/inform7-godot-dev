# Spec — Defect: documented story-build toolchain cannot compile cloak.ni verbatim (2007-era phrasing vs all obtainable Inform libraries)

## Intent and Executive Summary

**Problem Statement:** The documented story-build command (`scripts/build_story.sh dev/addons/glulxe_gd/test/games/cloak_of_darkness/cloak.ni cloak`) fails with translation problems on every obtainable toolchain. The submodule's `cloak.ni` is the **March 2007 verbatim I7 source** (submodule `cloak_of_darkness/README.md`: "that I7 source verbatim"; origin page live-verified at mipmip.org/IFrescue/rf/inform/source.html). Its phrasing contract died in 2010–2014: `change (property) to` was deprecated 6E59 (June 2010) and removed 6L02 (May 2014); `end the game …` phrasings were renamed to `end the story …` in 6E59 and removed 6L02; scoring default flipped OFF in 6L02, so `increase score by 1` without `Use scoring.` problems.

**Root Cause / Motivation:** First exercised 2026-12-28 during #7's SC-3: the "docker (community compiler image)" fallback named in the parent's docs was never known to produce a `.ulx` — the roadmap's "First compile of `cloack.ni` via inform7 pipeline" item is **pending** — no `.ulx` has ever been produced in this project's history. Executed evidence: all obtainable docker images carry post-2011-era libraries and fail the identical translation (5 problems).

**Approach Chosen:** Provision or document a build route that compiles the verbatim 2007 `cloak.ni` (last verbatim-compatible release: 6G60, Dec 2010 — live-verified from the official release notes), riding the parent's `scripts/build_story.sh` interface; or carry the evidenced mismatch to the submodule side (out of the parent's authority) — the disposition of this spec decides which.

**Alternatives Considered & Why Discarded:**
- Edit `cloak.ni` to modern phrasing — discarded: the submodule README pins verbatim provenance, and the acceptance gate diffs transcripts against a reference interpreter over this exact game.
- Add `Use scoring.` alone — solves only 1 of 5 problems; the renamed/removed phrases remain.
- Modern Inform compatibility mode — none exists (release notes, live-verified): 9.1 release states deprecated-feature sources "will no longer work."
- Absorb the failure as #7-scoped — prohibited: the residual failure is upstream of the build script's invocation (now verified correct: the compiler pipeline runs to the translation stage — R-6's defect is fixed); passing through a failing instrument as pre-existing is never sanctioned.

**Key Design Decisions:** The build tooling stays inside the parent's documented interface (R-3); the submodule's source stays byte-intact (R-2); whatever route lands is recorded so docs match reality (R-4). The research grounds live in `.issues/10/` (version chronology with source URLs).

**User Intent / Original Prompt:** Developer directives (2026-12-28): "these are your specs to accomplish the project" — fix the build; blocker then re-adjudicated: root cause is the story/library contract, not the script — this spec owns that gap.

Observed failures: `scripts/build_story.sh <canonical path> cloak` → exit 1/127, "Translation failed: 5 problems found" (alanbchristie/katre images); library probe `jkmatila/inform7-docker` → SR `3/120430` (same library class).

## Not Included

- Submodule content edits (`cloak.ni` modernization) — submodule discipline: those ride the `inform7-godot` tracker if ever warranted.
- The `build_story.sh` docker-invocation defect (exit 127) — fixed under inform7-godot-dev#7 R-6 (2026-12-28, commit `98080e0`-branch).
- The sibling text corrections (#7), the recursive-form fix (#6), the gitignore fix (#8) — separate specs.
- Reference-interpreter provisioning (`build_reference.sh`) — independent of story compilation; unaffected.

## Requirements

- R-1: A build route provisioned or documented SHALL compile `dev/addons/glulxe_gd/test/games/cloak_of_darkness/cloak.ni` verbatim (no source edits) to a Glulx `.ulx`.
- R-2 (SHALL NOT): The submodule's `cloak.ni` SHALL NOT be edited to make it compile under 2011+ libraries — its verbatim provenance is the acceptance-gate reference.
- R-3 (preservation): The route SHALL land through, or be added to, the parent's documented `scripts/build_story.sh` interface — no ad-hoc build toolchain outside it.
- R-4: The route's provision state SHALL be recorded so `docs/repo-setup.md` and the AGENTS.md harness section match reality.

## Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | The documented command builds the story, verbatim source | behavioral | run `scripts/build_story.sh dev/addons/glulxe_gd/test/games/cloak_of_darkness/cloak.ni cloak`; assert exit 0 and `dev/builds/cloak.ulx` exists |
| SC-2 | The compiled game's own transcript is sane (build-input sanity, not byte-verification) | behavioral | run the `.ulx` under the reference interpreter (`build_reference.sh`'s glulxe) through the opening moves (`look`, `north`, `drop cloak`, `east`, `hang cloak`, `west`, `x message`, `south`); assert a clean win/loss transcript shape the game defines |
| SC-3 | Source provenance preserved | structural | `git -C dev/addons/glulxe_gd diff -- test/games/cloak_of_darkness/cloak.ni` empty at the compile commit |
| SC-4 | Docs match the landed route | structural | read-back: `docs/repo-setup.md` + AGENTS.md harness statement name the route that actually ran |

## Dependencies

| Reference | Relationship | Status |
|---|---|---|
| `cloak.ni` (submodule, verbatim) | compile input — R-2 guards it | satisfied (verified 2026-12-28) |
| inform7-godot-dev#5 (setup/provisioner) | consumer-of-fix ordering; #7/#8 stack ahead | pending |
| inform7-godot-dev#7 | the discovering ticket — SC-3 there is blocked on this spec's instrument-class gap | open |
| inform7-godot-dev#8 | gitignore — independent surface | independent |

## Traceability

| Requirement | Verified by |
|---|---|
| R-1 | SC-1 |
| R-2 | SC-3 |
| R-3 | SC-1, SC-4 |
| R-4 | SC-4 |

## Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| 2007 source text of record (all three phrases verbatim; "March 2007") | web | https://mipmip.org/IFrescue/rf/inform/source.html | live-verified 2026-12-28 |
| Version chronology (4S08 Mar 2007 … 6E59 Jun 2010 … 6L02 May 2014 … 10.1.2) | web | https://github.com/ganelson/inform/blob/master/notes/version_history.md | live-verified 2026-12-28 |
| 6E59 release notes (renaming `end the game …`→`end the story …`; deprecating `change … to`) | web | https://github.com/ganelson/inform/blob/master/notes/release/8-1.md | live-verified 2026-12-28 |
| 6L02 release notes (34 withdrawn phrases; `Use scoring.`; no compatibility mode; "Bronze took about an hour's work to adapt") | web | https://github.com/ganelson/inform/blob/master/notes/release/9-1.md | live-verified 2026-12-28 |
| Image library probes (SR 3/120430 ×3) | executed | docker run evidence, this session 2026-12-28 | executed 2026-12-28 |
| Verbatim provenance statement | doc | submodule `test/games/cloak_of_darkness/README.md` | read 2026-12-28 |
| First-compile pending entry | doc | submodule `docs/roadmap/roadmap.yaml` | read 2026-12-28 |

## Cost Frame

- SC-1: acting — one docker/toolchain build run per attempt; skipping — the harness's compile step stays broken forever, blocking every later phase's transcripts.
- SC-2: acting — one interpreter transcript run; skipping — a built-but-broken game ships into the M1 diff.
- SC-3: acting — one git diff read; skipping — an accidental source edit would silently change the acceptance reference.
- SC-4: acting — two doc read-backs; skipping — documented command keeps promising a route that does not exist.

## Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| No verbatim-compatible toolchain obtainable at all | R-2 stands; spec escalates to the submodule-side decision (modernize or vendor a 6G60-era compiler build) | decide at triage of this spec |
| A future Inform adds back-compat | re-run SC-1 instrument; no spec change needed | none |
| The `x message` phrasing differs between versions of the transcript | SC-2 asserts the documented transcript contract, not exact bytes at this stage | acceptance M1 owns the diff gate |

## Completion gate

Every success criterion SC-1 … SC-4 passes before this deliverable is complete; partial correction is not permitted.

🤖 Co-authored with AI: GLM-5.3-Flash (glm-5.3-flash)
