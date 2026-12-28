# Plan — inform7-godot-dev#6: replace floor-forbidden `--recursive` submodule commands with the per-path form

## Goal

Implements the validated spec of inform7-godot-dev#6: replace the two floor-forbidden `git submodule update --init --recursive` prescriptions — `README.md` line 11 (Quickstart) and `docs/repo-setup.md` step 2a (clone-mode row) — with the per-path non-recursive form `git submodule update --init dev/addons/glulxe_gd`, and prove the corrected command mounts the submodule in a fresh clone of the post-fix parent.

## Execution surface

- Repository: the parent repo (`inform7-godot-dev`), working on a feature branch off the verified trunk tip.
- Surfaces: `README.md` (line 11) and `docs/repo-setup.md` (step 2a row, line 13) only.
- SC-3's instrument needs a fresh clone: it clones the parent into a temp dir. Because the branch is not yet merged, the clone targets the local repository path plus `--branch <feature>` (the spec's "local path or pushed branch" allowance). The submodule fetches from whatever `.gitmodules` records at the post-fix commit — the GitHub origin the delivered #2 work repointed it to.
- **SC-2 tracked-scope sweep (definition used by Items 1–2):** `git grep -n -I -- '--recursive'` over the parent repo's **committed scope** — the parent-tracked files, which by construction exclude `.opencode/`, `.git/`, `.issues/`, the submodule's checkout (`dev/addons/glulxe_gd` is a separate repo — git grep in the parent does not descend into it), and the gitignored provisioned artifacts (`.tools/`, `.godot-home/`, `.godotengine/`, `dev/builds/`, vendored `dev/addons/godot_mcp/`). Ground: spec R-3's criterion is "parent-owned files," not every byte under the working tree — untracked and ignored provisioned content (e.g. vendored npm code under `.tools/node/` carrying `--recursive` strings) is not parent-owned documentation; the tracked-scope sweep is the grep instrument's faithful realization, replacing the spec row's working-tree form, whose physical-tree run would sweep non-owned, machine-generated state the criterion never names.

**Boundary exclusions** (each with ground):
- Not `docs/repo-setup.md`'s stale-path lines or `scripts/provision-godot.sh` — sibling #7's own spec owns those surfaces (different lines of the same docs).
- Not `.gitignore` — sibling #8's spec owns it; no shared surface here.
- Not `.gitmodules` — its URL was the delivered #2 work; this correction does not touch it.
- Not the submodule's content or checkout — parent-owned docs only.
- No other line or step of the two touched files changes (spec R-4; sibling #7's lines are its work).

## Items

**Item 1 — README Quickstart mount command (SC-1, SC-2, SC-5, SC-4 pre-capture groundwork)**
- **Deliverable:** `README.md` line 11's mount command reads `git submodule update --init dev/addons/glulxe_gd`; the trailing `# mount the plugin (dev/addons/glulxe_gd)` comment stays.
- **RED:** read-back of `README.md` line 11 shows the `--recursive` form (`grep -n 'recursive' README.md` matches) — fails the per-path comparison of SC-1.
- **GREEN:** replace the token block `--init --recursive` with `--init dev/addons/glulxe_gd`; no other edit.
- **Instrument:** read-back of the edited line, compared character-for-character against the SC-1 target form; plus the SC-2 tracked-scope sweep (its README half of the match set must be gone; final zero-match assertion completes at Item 2).
- **Guard:** SC-4's pre-capture (done before any edit, see Item ordering) plus SC-5's diff assertion — after both items, `git diff` shows only the two command-token replacements and no other row changed.
- **Tier marks:** no authored tests — instruments are fact checks and read-backs (recorded evidence).

**Item 2 — repo-setup step 2a mount command (SC-1, SC-2, SC-4, SC-5)**
- **Deliverable:** `docs/repo-setup.md` step 2a's command cell reads `git submodule update --init dev/addons/glulxe_gd`; the verification cell (`GlkShim.gd` exists path text) is byte-identical to its pre-correction capture.
- **RED:** read-back of the step 2a row shows the `--recursive` form in the command cell — fails the per-path comparison.
- **GREEN:** replace the command cell's token block exactly as in Item 1; command-cell text outside the token block and the verification cell stay untouched.
- **Instrument:** (a) command-cell read-back vs target form (SC-1); (b) verification-cell text compared against the pre-edit capture — byte-identical (SC-4); (c) the SC-2 tracked-scope sweep now returns zero matches (SC-2); (d) `git diff` over both files shows each changed row differing only by `--init --recursive` → `--init dev/addons/glulxe_gd` (SC-5).
- **Guard:** SC-4 verification-cell capture compare (above) and SC-5 diff assertion.
- **Tier marks:** no authored tests — instruments are fact checks, read-backs, and the tracked-scope sweep.

**Item 3 — fresh-clone mount proof (SC-3, behavioral)**
- **Deliverable:** executed proof that the documented command mounts the submodule: in a fresh temp clone of the parent at the post-fix commit (feature branch), running `git submodule update --init dev/addons/glulxe_gd` produces `dev/addons/glulxe_gd/addons/glulxe_gd/glk/GlkShim.gd`.
- **RED:** before the correction's token form exists, no clone run has exercised the documented post-fix command — the assertion "the documented per-path command mounts the submodule in a fresh clone at the post-fix commit" is unverified and cannot pass against the pre-Item-2 state (the post-fix state it names is absent, so the clone run either hits the old command's state or, against a mid-fix clone, the corrected docs are not both present).
- **GREEN:** no further file change (this item delivers executed instrument evidence, not a diff).
- **Instrument:** `git clone <local-parent-path> --branch <feature> <tmp>/clone && cd <tmp>/clone && git submodule update --init dev/addons/glulxe_gd && test -f dev/addons/glulxe_gd/addons/glulxe_gd/glk/GlkShim.gd` — exit 0 with the file present is PASS. Temp clone under `/tmp/opencode`, removed after the run.
- **Guard:** the run mutates nothing outside the temp dir; the working repo's submodule checkout stays untouched (run in the clone only).
- **Tier marks:** no authored test — a one-shot behavioral instrument run recorded in the work record.

**Preconditions (not an item):** before any edit, the pre-edit captures are taken in-surface — the step 2a verification-cell text and both command lines read and held in session (they feed Items 1–2's SC-4/SC-5 assertions; they are observations, never a committed artifact).

## Dependency order

Item 1 (README) → Item 2 (repo-setup): the SC-2 zero-match sweep and SC-5 whole-diff assertion are only assertable once both surfaces are edited, so Item 2's instrument closes the sweep Item 1 opens. Item 3 (clone proof) last: it verifies the final post-fix state of both files — its clone must contain the completed correction.

Each item commits atomically; sibling #7's later work on the same files lands as its own commits, giving the shared-branch separation the spec's Dependencies table notes.

## Deferrals

- Sibling surface work (#7 stale paths, #8 gitignore): owned by their own specs — not this plan's decisions.
- The feature branch's base: `git-workflow-branch` verifies trunk freshness live at branch time — no deferred choice.

No deferred decisions beyond the two routed above.

## Traceability

| Item | SC(s) |
|---|---|
| 1 | SC-1, SC-2 (partial → closed by Item 2), SC-5 |
| 2 | SC-1, SC-2, SC-4, SC-5 |
| 3 | SC-3 |

SC-2 is jointly closed by Items 1+2 (single sweep over both surfaces); SC-5 likewise (single diff assertion).

## Verification summary

- Author of no test files: all five SCs verify through fact checks, read-backs, the SC-2 tracked-scope sweep, a diff assertion, and one behavioral clone run — all recorded as executed-instrument evidence in the work record; scratch output stays ephemeral.
- Cycle-time runs: Items 1–2's fact-check instruments run at implementation; Item 3's clone run re-confirms at PR-check time (its evidence also carried in the PR body's test-evidence section).
- Unobserved failure modes closed otherwise: (a) a `--recursive` form in a parent-tracked file outside the two surfaces — caught by SC-2's tracked-scope sweep, not by per-item read-backs (an occurrence in gitignored machine-generated content is out of R-3's "parent-owned files" reach — see the sweep definition's ground); (b) collateral edit to an untouched line of the two files — caught by SC-5's whole-diff assertion; (c) the documented command failing on a fresh machine for a reason unrelated to the token form (network, auth) — outside the spec's criterion, which asserts the mount mechanics of the per-path form; network failure in Item 3 is reported as instrument-blocked, never as a spec failure.
