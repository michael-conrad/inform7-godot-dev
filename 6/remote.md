## Intent and Executive Summary

**Problem Statement:** Two parent surfaces — `README.md` line 11 and `docs/repo-setup.md` step 2a — instruct `git submodule update --init --recursive`. The agent floor forbids any `--recursive` form of a git submodule command at the build-tooling severity class: submodule operations are per-path and non-recursive by construction. The repo's own docs therefore direct every future session to violate a binding rule.

**Root Cause / Motivation:** The recursive form was never need — this repo has exactly one submodule and nothing nested (`.gitmodules`, verified 2026-12-28) — so the docs' clone-mode command carries recursion with nothing to recurse into; whatever the form's origin, it is now floor-forbidden and the docs still prescribe it.

**Approach Chosen:** Replace both occurrences with the per-path non-recursive form `git submodule update --init dev/addons/glulxe_gd`, and verify the corrected command actually mounts the submodule in a fresh temp clone of the post-fix repo.

**Alternatives Considered & Why Discarded:**
- Delete the clone-mode step — discarded: later machines still need the documented mount command.
- Split into `git submodule init` + `git submodule update` — discarded: more ceremony, identical effect.
- Leave as-is — discarded: docs must not prescribe a floor-forbidden command.

**Key Design Decisions:** The replacement is per-path and non-recursive by construction (the floor's own form); the repo has one submodule, so the path is fixed at `dev/addons/glulxe_gd`; the temp-clone verification proves the documented command works — the same class of failure the fix targets (docs that do not match what works).

**User Intent / Original Prompt:** Developer statements (2026-12-28):
- "file follow-up specs for defects that need correcting."
Binding source: floor.md's recursion prohibition (deck rule). Observed failure: grep evidence — two `--recursive` occurrences in parent-owned files, verified 2026-12-28.

## Not Included

- Other submodule-doc cleanup — the stated defect is the two forbidden command forms; no other submodule documentation is implicated.
- The stale-path defect (#7) — separate spec with its own surfaces (different lines of the same two docs plus a Godot script).
- The gitignore defect (#8) — separate spec touching `.gitignore` only.
- Submodule content — this correction touches parent-owned docs only.
- `.gitmodules` — its URL repoint was the delivered #2 work; this defect does not touch it.

## Requirements

- R-1: `README.md` SHALL state the per-path non-recursive mount command `git submodule update --init dev/addons/glulxe_gd` with no `--recursive` token.
- R-2: `docs/repo-setup.md` step 2a SHALL state the same per-path form; the step's verification line (`GlkShim.gd` exists at `dev/addons/glulxe_gd/addons/glulxe_gd/glk/GlkShim.gd`) SHALL remain.
- R-3 (SHALL NOT): No parent-owned file SHALL contain a `--recursive` submodule form after this correction.
- R-4 (preservation): No other command, step, or line of the two files SHALL change as part of this correction (sibling #7's own lines are its work, not this one's).
- R-5: The corrected command SHALL actually mount the submodule: run in a fresh clone of the parent at the post-fix commit, it produces `dev/addons/glulxe_gd/addons/glulxe_gd/glk/GlkShim.gd`.

## Cost Frame

- SC-1: acting — read-back of two lines, near-zero; skipping — the corrected command text stays unverified on the surfaces.
- SC-2: acting — one bounded grep, near-zero; skipping — a residual forbidden form survives uncorrected.
- SC-3: acting — one temp clone + one submodule fetch (network; seconds-to-minutes); skipping — the corrected guidance remains unproven, the exact defect class this spec exists to remove.
- SC-4: acting — one pre-edit capture + one post-edit read-back, near-zero; skipping — the verification-text preservation claim goes unverified.
- SC-5: acting — one diff read as content, near-zero; skipping — a same-row over-edit would ship undetected.

## Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | Both surfaces' command text equals the per-path form exactly | structural | read-back of the two lines and compare against `git submodule update --init dev/addons/glulxe_gd` |
| SC-2 | No `--recursive` form remains in parent-owned files | structural | `grep -rn -- '--recursive'` over the parent tree excluding `.opencode/`, `.git/`, `.issues/`, and the submodule; zero matches |
| SC-3 | The documented command mounts the submodule in a fresh clone | behavioral | clone the parent (local path or pushed branch) at the post-fix commit into a temp dir; run the documented command; assert the `GlkShim.gd` path exists |
| SC-4 | Step 2a's verification text remains byte-identical to its pre-correction value | structural | capture the verification-cell text before the edit; read it back after the edit; assert the two are identical |
| SC-5 | The correction's diff shows only the command-token replacement on the two surfaces | structural | read `git diff`; assert each changed row differs only by `--init --recursive` → `--init dev/addons/glulxe_gd`; assert no other row changed |

> Full spec and plan artifacts: https://github.com/michael-conrad/inform7-godot-dev/tree/issues-data/6/
> Artifacts pointer (AI-facing, branch-relative): `6/` on the `issues-data` branch.
