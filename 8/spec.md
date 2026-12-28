# Spec — Defect: .gitignore missing never-commit entries + foreign provenance comment

## Intent and Executive Summary

**Problem Statement:** `.gitignore` misses two never-commit surfaces and carries one stray foreign attribution. (1) `.godotengine/` — the vendored ~140 MB engine tree the provisioner creates — is missing while the repo's own docs state it is gitignored (`README` "What lives here" table; `docs/repo-setup.md` Boundaries; `docs/godotengine-directory.md` line 3), and issue #1's fresh-context reviewer already recorded the tension as a pre-existing observation. Once provisioning runs (spec #5), the engine tree is an unignored untracked tree — a direct commit hazard. (2) `.issues/` — the agent store mount shows as untracked in the parent (`git status --porcelain` → `?? .issues/`, verified 2026-12-28); a `git add -A` would stage the store into the main branch. (3) The file's first line carries a `catacomb-paws house policy` provenance comment — a project that has nothing to do with this repo (developer-confirmed 2026-12-28): the comment misattributes this repo's own boundary to an unrelated project.

**Root Cause / Motivation:** The ignore file does not match the repo's actual never-commit surfaces — the provisioner's `.godotengine/` tree, the `.issues/` store mount, and an accurate boundary comment are all missing from it — while the docs' "gitignored" claims outrun the file's content; the tension was recorded (issue #1 reviewer note) but never remediated.

**Approach Chosen:** Three-line correction to the ignore file: add the two missing entries (`.godotengine/` and `/.issues/`, the latter root-anchored to mirror the existing `/.opencode/` deck-checkout entry), correct the provenance comment to state this repo's own boundary without the foreign attribution, and verify the suppression with `git check-ignore` and a status probe — not by trusting the file edit alone.

**Alternatives Considered & Why Discarded:**
- Rely on discipline alone — discarded: the repo's own docs promise the ignore entries ("gitignored"), and the guard is the mechanism.
- Relocate the engine/store paths — discarded: provisioner, docs, and store tooling pin these locations.
- `.git/info/exclude` local-only entries — discarded: every clone needs the protection, not just this machine.
- Preserve the `catacomb-paws` comment — discarded: it misattributes this repo's policy to an unrelated project; accurate provenance is the boundary's own requirement.

**Key Design Decisions:** Entry forms `.godotengine/` (matches the sibling provisioned-artifact entries' style) and `/.issues/` (root-anchored, mirrors the deck-checkout entry); the comment correction drops the foreign project name and states the boundary accurately (`# project-local isolated tools + engine (never committed)` or equivalent accurate wording); nothing else in the ignore file changes.

**User Intent / Original Prompt:** Developer statements (2026-12-28):
- "file follow-up specs for defects that need correcting."
- "why are you cargo culting from catacomb paws?" / "catacomb paws has nothing to do with this project" — the foreign provenance comment is a defect to correct, not preserve.
Observed failures: `.gitignore` content vs the docs' gitignored claims; `?? .issues/` in `git status --porcelain`; issue #1's recorded reviewer observation.

## Not Included

- Other `.gitignore` cosmetic changes — the stated defects are the two missing entries and the foreign comment; no further cosmetic work is warranted by them.
- Other boundary docs — the docs' "gitignored" claims become true once the ignore entries land; no doc edits are needed to satisfy the stated defects.
- The sibling defects (#6, #7) — separate specs with their own surfaces; this spec touches `.gitignore` only.
- The setup work (#5) — its provisioning is the consumer of this fix, not part of the correction.

## Requirements

- R-1: `.gitignore` SHALL carry a `.godotengine/` entry.
- R-2: `.gitignore` SHALL carry a `/.issues/` entry (the store mount, mirroring the `/.opencode/` deck-checkout entry's anchored form).
- R-3 (SHALL NOT): The provenance comment SHALL NOT name the unrelated `catacomb-paws` project; the corrected comment SHALL state this repo's own never-commit boundary.
- R-4 (preservation): Every other `.gitignore` entry SHALL remain byte-identical — the correction's diff SHALL show exactly the two added lines and the corrected comment line.
- R-5: Both new entries SHALL take effect: `git check-ignore` names a `.gitignore` pattern for each path.
- R-6 (absence): Parent `git status --porcelain` SHALL show neither `.godotengine/` nor `.issues/` after the fix.

## Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | `.gitignore` contains the exact `.godotengine/` line | structural | read-back of the file; assert the line exists |
| SC-2 | `.gitignore` contains the exact `/.issues/` line | structural | read-back of the file; assert the line exists |
| SC-3 | The provenance comment names no foreign project and states the boundary | structural | read-back of the comment line; assert `catacomb-paws` absent and a never-commit boundary stated |
| SC-4 | The correction's diff shows exactly the two added entry lines and the corrected comment line | structural | read `git diff` of `.gitignore`; assert exactly two added lines whose content equals `.godotengine/` and `/.issues/`, one modified line whose before-text contains `catacomb-paws` and whose after-text states the never-commit boundary without it, and no other deltas |
| SC-5 | The engine path is ignored | structural | `git check-ignore -v -- .godotengine/Godot_v4.8-stable_linux.x86_64` exits 0 naming the `.gitignore` pattern |
| SC-6 | The store-mount path is ignored | structural | `git check-ignore -v -- .issues/` exits 0 naming the `.gitignore` pattern |
| SC-7 | Neither path appears in `git status --porcelain` | structural | create the `.godotengine/` directory with a probe file; run `git status --porcelain`; assert no `.godotengine/` or `.issues/` entry; remove the probe |

## Dependencies

| Reference | Relationship | Status |
|---|---|---|
| inform7-godot-dev#5 (setup/provisioner) | consumer — lands before #5's provisioning so the engine tree is ignored from first provisioning (stacking note; SC-7's probe keeps this spec self-contained regardless) | pending |
| `.issues/` store mount exists | SC-6's direct-observation target | satisfied (verified 2026-12-28) |
| inform7-godot-dev#6, inform7-godot-dev#7 | siblings, no shared surfaces | pending |

## Traceability

| Requirement | Verified by |
|---|---|
| R-1 | SC-1 |
| R-2 | SC-2 |
| R-3 | SC-3 |
| R-4 | SC-4 |
| R-5 | SC-5, SC-6 |
| R-6 | SC-7 |

## Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Current `.gitignore` content (including the foreign comment line) | config | `.gitignore` | read 2026-12-28 |
| "gitignored" claims for `.godotengine/` | doc | `README.md` "What lives here" table; `docs/repo-setup.md` Boundaries; `docs/godotengine-directory.md` line 3 | read 2026-12-28 |
| Reviewer-recorded tension (pre-existing observation) | record | `.issues/1/spec.md` §"Verification evidence" | read 2026-12-28 |
| Untracked store-mount evidence | command output | `git status --porcelain` → `?? .issues/` | executed 2026-12-28 |

## Cost Frame

- SC-1/SC-2/SC-3: acting — line read-backs, near-zero; skipping — an absent entry or a foreign attribution survives unnoticed.
- SC-4: acting — one diff read as content, near-zero; skipping — an over-edit beyond the three sanctioned lines ships undetected.
- SC-5/SC-6: acting — two `check-ignore` invocations, near-zero; skipping — the entries' effect stays unverified (a pattern that never matches).
- SC-7: acting — a mkdir + probe + `git status --porcelain` + cleanup, near-zero; skipping — the suppression itself goes unobserved; the failure mode is a staged ~140 MB tree or a staged store, costly to undo once committed.

## Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| Provisioning already ran before this fix lands | the unignored engine tree exists; adding the entry then suppresses it (no history damage — never committed) | none needed |
| A stray accidental commit of the engine tree before the fix | would be history pollution | not the current state (status clean except `.issues/`, verified 2026-12-28); the fix prevents the case going forward |
| `check-ignore` on a nonexistent engine path | pattern matching works without the file existing | none needed |
| The `.issues/` worktree's own status after the entry is added | store files are tracked in the store's own index — ignore entries never affect tracked files | none needed |

## Completion gate

Every success criterion SC-1 … SC-7 passes before this deliverable is complete; partial correction is not permitted.

🤖 Co-authored with AI: build/plan agent (deepseek-v4-pro)
