# Spec — Defect: stale `../inform7-godot` story-path references (README, repo-setup, dev_player.gd)

## Intent and Executive Summary

**Problem Statement:** Three parent surfaces state the story build with the pre-submodule sibling path `../inform7-godot/test/games/cloak_of_darkness/cloak.ni`: `README.md` line 13, `docs/repo-setup.md` step 4, and the dev smoke controller's guidance line (`dev/scripts/dev_player.gd` line 28). The canonical source is the submodule (`dev/addons/glulxe_gd/test/games/cloak_of_darkness/cloak.ni` — AGENTS.md's documented usage). The sibling path works only on this one machine, where `/home/muksihs/git/inform7-godot` happens to exist; on any other checkout it is dead guidance.

**Root Cause / Motivation:** First-add artifact — the repo was developed against a sibling checkout before the submodule import; the delivered repoint work (#2) made the submodule canonical but never updated these three references (grep evidence: 3 occurrences, verified 2026-12-28).

**Approach Chosen:** Replace each occurrence with the canonical submodule path; verify the corrected documented command builds the story; verify the `dev_player.gd` edit is text-only (runtime transcript unchanged except the corrected hint).

**Alternatives Considered & Why Discarded:**
- Keep pointing at the sibling — discarded: stale, machine-specific guidance.
- Delete the hint line from `dev_player.gd` — discarded: the hint is load-bearing in the smoke transcript when no story build exists; the minimal change is the path swap.

**Key Design Decisions:** Canonical path = the submodule's `test/games/` path (AGENTS.md's documented usage); the correction is text-only on all three surfaces (no command-shape change); the `dev_player.gd` edit lands through the authoring-mandate route in force at edit time (gdmcp post-provision; bootstrap exception pre-provision — fact-decidable).

**User Intent / Original Prompt:** Developer statements (2026-12-28):
- "file follow-up specs for defects that need correcting."
- "do not do byte verification checks on things the compiler already handles" — SC-3's instrument observes that the documented command works (exit 0, output file exists); it does not byte-verify the compiler's product.
Observed failure: the three grep hits.

## Not Included

- Sibling-path references inside the submodule repo itself — submodule content is out of the parent's store; this correction touches parent-owned surfaces only.
- The `--recursive` defect (#6) — separate spec; it touches different lines of the same two docs.
- The gitignore defect (#8) — separate spec touching `.gitignore` only.
- ~~Build pipeline changes — the pipeline works as-is; only the stale path references change.~~ **Amended 2026-12-28, developer directive:** the docker fallback's `inform7` exec was refuted by executed evidence (exit 127; the image ships `ni`/`cBlorb` under `/usr/local/share/inform7/Compilers`, no `inform7` on PATH). The developer directed fixing it: `scripts/build_story.sh` is now in scope.

## Requirements

- R-1: Each of the three surfaces SHALL state the canonical submodule story path `dev/addons/glulxe_gd/test/games/cloak_of_darkness/cloak.ni` in place of the sibling path.
- R-2 (SHALL NOT): No parent-owned surface SHALL reference the `../inform7-godot` sibling path after this correction.
- R-3: The corrected documented command SHALL build: `scripts/build_story.sh dev/addons/glulxe_gd/test/games/cloak_of_darkness/cloak.ni cloak` exits 0 and produces `dev/builds/cloak.ulx` at the expected path.
- R-4 (preservation): The `dev/scripts/dev_player.gd` change SHALL be confined to the hint line — no other source in the file SHALL change; runtime behavior is preserved because the edit is a text literal only.
- R-5: The `dev_player.gd` edit SHALL land through the route the authoring mandate's fact-gate selects at edit time — the gdmcp route if the project is provisioned, the pre-provision bootstrap exception otherwise — and the edit's provenance record SHALL name the deciding fact.
- R-6 (amended 2026-12-28, developer directive): `scripts/build_story.sh`'s docker fallback SHALL invoke the compiler the `alanbchristie/inform-compiler` image actually provides, so R-3's documented command succeeds on a machine with docker and no local inform7 CLI.

### SC-3 disposition (2026-12-28)

R-6 **delivered and verified**: the docker fallback now stages the image's `/story.inform` layout and drives its ni→inform6→cBlorb pipeline; executed evidence — the compiler ran to the translation stage (5 problems) instead of the prior exit 127. SC-3 as written is thereafter **BLOCKED with root cause outside this spec's surface**: the submodule's `cloak.ni` is 2007-era verbatim source whose phrasing contract was removed from every obtainable Inform library (SR `3/120430` probed in alanbchristie/katre/jkmatila images, evidence 2026-12-28); no compatibility mode exists. SC-3's remedy is routed to the owning spec **inform7-godot-dev#10** (`scripts/build_story.sh`-interface toolchain fix; SC-1 there is this spec's SC-3 equivalent). Per the implement card, BLOCKED is recorded with root cause; the criterion is not weakened.

## Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | All three surfaces' story-path text equals the canonical path | structural | read-back of the three lines and compare against `dev/addons/glulxe_gd/test/games/cloak_of_darkness/cloak.ni` |
| SC-2 | No `../inform7-godot` reference remains in parent-owned files | structural | `grep -rn '\.\./inform7-godot'` over the parent tree excluding `.opencode/`, `.git/`, `.issues/`, and the submodule; zero matches |
| SC-3 | The corrected documented command builds the story | behavioral | run `scripts/build_story.sh dev/addons/glulxe_gd/test/games/cloak_of_darkness/cloak.ni cloak`; assert exit 0 and `dev/builds/cloak.ulx` exists |
| SC-4 | The `dev_player.gd` correction's diff shows only the hint line changed | structural | `git diff` of `dev/scripts/dev_player.gd`; assert the sole delta is the hint line's path literal |
| SC-5 | The edit's provenance record names the provisioned-state fact and the route used | structural | read the edit record and verify the fact + route are named |

## Dependencies

| Reference | Relationship | Status |
|---|---|---|
| `cloak.ni` in the submodule (`dev/addons/glulxe_gd/test/games/cloak_of_darkness/cloak.ni`) | build input for SC-3 | satisfied (verified 2026-12-28) |
| docker | build fallback for SC-3 | satisfied (verified 2026-12-28) |
| inform7-godot-dev#5 (setup) | shares the story-build command surface (its R-4/SC-5); its R-3 stdout mirror touches `_print` in the same file — different lines, stacking noted; no ordering constraint | pending |
| inform7-godot-dev#6 (recursive-form fix) | shares `README.md` + `docs/repo-setup.md` surfaces (different lines) | pending |
| inform7-godot-dev#8 (gitignore fix) | sibling, no shared surface | pending |

## Traceability

| Requirement | Verified by |
|---|---|
| R-1 | SC-1 |
| R-2 | SC-2 |
| R-3 | SC-3 |
| R-4 | SC-4 |
| R-5 | SC-5 |
| R-6 | SC-3 (the documented command exercises the docker fallback directly); fallback verified operating, residual translated to #10 |

## Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Local-path first-add record (supports the Root Cause's sibling-checkout history) | doc | `docs/repo-setup.md` §"First-time-add note" (lines 20–27) | read 2026-12-28 |
| Canonical build usage (`build_story.sh dev/addons/glulxe_gd/test/games/...`) | doc | parent `AGENTS.md` (harness section) | read 2026-12-28 |
| Quickstart story-build line | doc | `README.md` line 13 | read 2026-12-28 |
| Setup step 4 | doc | `docs/repo-setup.md` line 16 | read 2026-12-28 |
| Smoke guidance line | code | `dev/scripts/dev_player.gd` line 28 | read 2026-12-28 |
| gdmcp-primary rule: all Godot file/scene/project-config edits route through launch → gdmcp; bootstrap exception = the hand-authored trio `dev/project.godot`, `dev/scenes/dev_main.tscn`, `dev/scripts/dev_player.gd` (the source that supports R-5's fact-gate for `dev_player.gd` specifically) | doc | parent `AGENTS.md` (session floor) | read 2026-12-28 |
| Parent owns project files; plugin repo carries none | doc | submodule `docs/spec/file-spec.md` | read 2026-12-28 |

## Cost Frame

- SC-1: acting — three line read-backs, near-zero; skipping — the stale guidance stays undetected on the three surfaces.
- SC-2: acting — one bounded grep, near-zero; skipping — residual sibling-path references survive uncorrected (the systemic guard).
- SC-3: acting — one docker build run (image pull on first use); skipping — the corrected documented command remains unproven, the exact defect class this spec exists to remove.
- SC-4: acting — a git-diff read, near-zero; skipping — the text-only claim stays unverified against a runtime file; a fix that changed runtime behavior would ship uncaught.
- SC-5: acting — record read-back, near-zero; skipping — authoring-route compliance becomes unverifiable.

## Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| The hint line appears in the smoke transcript only when no story build exists | the source edit is unconditional — the literal is replaced regardless of build state | none needed (the criterion observes the source diff, not the transcript) |
| Docker image pull fails | `build_story.sh` exits with the install-`inform7` hint | per `docs/repo-setup.md` failure map: install the inform7 CLI |
| Edit occurs pre-provision (bootstrap window) vs post-provision | the route fact-gate decides: gdmcp post-provision, bootstrap exception pre-provision | the edit record names the deciding fact (R-5) |

## Completion gate

Every success criterion SC-1 … SC-5 passes before this deliverable is complete; partial correction is not permitted.

🤖 Co-authored with AI: build/plan agent (deepseek-v4-pro)
