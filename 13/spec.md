# Spec — Parent dev project's plugin paths don't resolve under the documented submodule mount layout

## Intent and Executive Summary

**Problem Statement:** The parent dev project (`dev/`) references the glulxe_gd plugin at `res://addons/glulxe_gd/...`, and as of the original defect observation (2026-12-29) those references failed — the submodule then mounted as a full repository whose plugin content was nested one level deeper (`dev/addons/glulxe_gd/addons/glulxe_gd/`, exactly what `docs/repo-setup.md` step 2a verified). The parent's `project.godot` enablement text, `dev_player.gd`'s preloads, and the plugin's internal absolute `res://addons/glulxe_gd/...` paths all required the plugin directory to resolve at disk path `dev/addons/glulxe_gd/`.

**Root Cause / Motivation:** The bootstrap trio was hand-authored pre-provision assuming the submodule root was the plugin directory, while the submodule's layout nested the plugin under its own `addons/` directory; the plugin's internal absolute `res://addons/glulxe_gd/...` paths meant no repointing of the parent's references could work from the repo's configured surfaces (bounded read of `dev/project.godot` and the repo's docs, 2026-12-29). Evidence of the failure shape (2026-12-29, during #5's setup): headless import printed `SCRIPT ERROR: Parse Error: Preload file "res://addons/glulxe_gd/vm/GlulxeVM.gd" does not exist` (and the `glk/GlkShim.gd` twin) behind a green exit; the editor scan showed the plugin's own `GlulxeVM.gd:23` internal preload failing under the mount. The boot-chain lines this spec's behavioral criteria assert are the parent project's own smoke-boot outputs as committed (`dev/scripts/dev_player.gd`, read 2026-12-29): line 29 prints `addon classes loaded (GlulxeVM, GlkShim)` (after the two preloads at lines 26–27 whose failure is the observed capture above), and line 34 prints `story file present: %s (%d bytes)` over the `res://builds/disenchantment-bay.ulx` build — the lines whose printability the resolution criterion (R-4/R-5) verifies.

**Approach Chosen:** Ground fact: the submodule repository has merged its own #6 restructure (merge `0bc8908`, its current `origin/main`), relocating the plugin content to the submodule repo root — the nested layout this defect was filed on no longer exists upstream. On that state, the fix is to record the submodule pointer at `0bc8908` — a single parent-branch gitlink commit on the stacked branch — and preserve everything else: the plugin then resolves at `res://addons/glulxe_gd/` with no parent-side path machinery at all. The prior unverified-premise class (engine symlink following) is eliminated: no symlink exists in the revised approach. Verification keeps the empirical instruments the defect was filed on — clean headless import, the boot-chain stdout lines — and re-derives the docs criterion to the root-layout convention. Preservation duties carry over in re-derived form: `890b319` SHALL remain an ancestor of the recorded pointer (the hash-permanence tag `inform7-godot-dev/5-glulxe_gd` peels to `890b319` and is untouched), the submodule's tracked content is never edited from the parent side, and the tri-point engine pin is preserved.

**Alternatives Considered & Why Discarded:**
- Execute the originally approved approach verbatim (remount + symlink) — discarded: it manufactures a dead symlink and an unnecessary remount against the post-#6 layout; deliberately landing a knowingly-broken artifact contradicts SC fidelity in both directions.
- Repoint the parent's references to a nested path — discarded (moot): the nested layout no longer exists upstream; the parent's existing references are already correctly formed for the root layout.
- Restructure the submodule so its repo root is the plugin dir — discarded (moot): upstream #6 *is* exactly that restructure, already merged; re-doing it would diverge the submodule from its main.
- Hold the pointer at `890b319` — discarded: that commit predates #6; holding it re-introduces the original defect (nested layout, unresolvable preloads) and blocks #5's boot-chain criteria.
- `.gdignore` or ignore-based suppression — discarded: hides the plugin from the project entirely, the opposite of enablement.

**Key Design Decisions:**
1. Mount path unchanged: the submodule stays registered at `dev/addons/glulxe_gd` — the post-#6 root layout makes the mount path the plugin path (`plugin.cfg` directly beneath it), which is what every parent-side reference already names.
2. Pointer bump is this spec's only repo-content change: one gitlink commit recording `0bc8908` (= submodule `origin/main` at cycle time); the submodule's tracked content, `.gitmodules`, and docs-referenced procedures are otherwise untouched.
3. Stacking with #5 (unchanged, re-derived): this spec lands on `feature/5-dev-folder-setup` (the open branch this agent created for #5, unmerged, no other party holds it); the PR carries one squashed commit per issue and closes both #13 and #5. The gitlink bump precedes the boot-chain instruments so #5's resolvable-preload criteria verify against the composed state.

**User Intent / Original Prompt:** Observed failures (2026-12-29, during inform7-godot-dev#5's setup — the spec's provenance anchor): the headless-import and editor-scan captures quoted under Root Cause. Developer statements: (2026-12-29) "I have no clue, you wrote the specs, not me." — deferral of the canonical-resolution decision to the authored records; (2026-12-29, after implementation entry) "approved for PR" on this issue, then, on the implementation-entry blocker: "this is your spec. if you did it wrong, fix it" — directing the in-place revision this artifact carries.

## Not Included

- Submodule tracked-content changes — no plugin file is modified, committed, or deleted from the parent side; the checkout advances to `0bc8908` and nothing else in the submodule tree changes.
- New parent-side path machinery (vendor remount, symlink bridge, Windows-checkout engineering) — eliminated, not deferred: the post-#6 root layout makes all of it moot.
- The submodule issue-store's re-registration after any checkout change — the `.issues/` mount travels with the checkout and its re-registration is issues-card session-start workspace maintenance, not deliverable content.
- Story-build pipeline and `dev/builds/` behavior (unchanged; verified, not edited).
- #5's provisioning criteria (already done); #5's boot-chain criteria are exercised by this work's instruments rather than re-run later.

## Requirements

- R-1: The parent branch SHALL record the glulxe_gd submodule pointer at the submodule's current `origin/main` commit (`0bc8908`, hash per git-describe `inform7-godot-dev/5-glulxe_gd-3-g0bc8908` at cycle time), via a single gitlink commit on the stacked branch; `.gitmodules` path and origin are untouched.
- R-2 (resolution): `res://addons/glulxe_gd/plugin.cfg` SHALL exist on disk through the existing mount (post-#6 root layout: `dev/addons/glulxe_gd/plugin.cfg`, `dev/addons/glulxe_gd/vm/GlulxeVM.gd`, `dev/addons/glulxe_gd/glk/GlkShim.gd`).
- R-3 (behavior): The parent dev project SHALL load the plugin without missing-file errors: `scripts/godot.sh --headless --import` exits 0 with no `SCRIPT ERROR` lines and no `does not exist`/preload parse failures (plain `ERROR:` lines sourced to engine shutdown noise outside this work's surfaces — the godot_mcp plugin's `_exit_tree` diagnostics, engine exit-leak reporting — are recorded and out of scope: an engine/plugin-session state this deliverable does not own).
- R-4 (behavior): A headless run SHALL print `addon classes loaded (GlulxeVM, GlkShim)` (the #5 R-3 mirror prints it to stdout).
- R-5 (behavior): A headless run SHALL print `story file present: res://builds/disenchantment-bay.ulx (N bytes)` with N > 0.
- R-6 (docs): `AGENTS.md` and `docs/repo-setup.md` SHALL state one consistent convention matching the post-#6 reality: the submodule checkout at `dev/addons/glulxe_gd` is a full repository whose root **is** the plugin directory, so `res://addons/glulxe_gd/...` resolves directly; any sibling doc naming the superseded nested layout (`.../addons/glulxe_gd/` two-level path) SHALL be aligned or removed. Stale claims are replaced, never deleted wholesale — failure-map and instruction content is preserved.
- R-7 (preservation, re-derived): `890b319` SHALL remain an ancestor of the recorded pointer; the submodule's pushed tag `inform7-godot-dev/5-glulxe_gd` SHALL NOT be moved or deleted; the submodule worktree SHALL stay clean in the tracked-content sense (untracked limited to the sanctioned `.issues/` mount and Godot-4.8 `.uid` artifacts); the local-path origin in `.gitmodules` stays as recorded.
- R-8 (must-not-happen): The parent SHALL NOT reference a plugin file by a path that fails `ResourceLoader.exists`/disk existence after this work — the import/run instruments cover this.
- R-9 (unchanged-behavior): `scripts/build_story.sh` and `scripts/build_reference.sh` SHALL be unaffected by the pointer bump (exit 0, outputs land in the same gitignored paths).
- R-10 (preservation): The tri-point engine pin SHALL remain intact (no engine/feature/doc pin edits in this work).

## Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | Parent branch records submodule pointer `0bc8908` at `dev/addons/glulxe_gd`; `.gitmodules` untouched | structural | `git submodule status` lists dev/addons/glulxe_gd at `0bc8908` with no `+`/dirty marker; `git diff HEAD~1 -- .gitmodules` (over the bump commit) is empty; `git ls-files -s dev/addons/glulxe_gd` gitlink = `0bc8908…` in the closing commit |
| SC-2 | Root-layout mount resolves the parent's references | structural | `test -f dev/addons/glulxe_gd/plugin.cfg` passes; `test -f dev/addons/glulxe_gd/vm/GlulxeVM.gd` passes; `test -f dev/addons/glulxe_gd/glk/GlkShim.gd` passes |
| SC-3 | Headless import clean with the plugin mounted | behavioral | `scripts/godot.sh --headless --import`; exit 0 and captured output contains no `SCRIPT ERROR` lines and no `does not exist`/preload parse failures; plain `ERROR:` lines sourced to engine shutdown noise outside this work's surfaces (godot_mcp `_exit_tree`, exit-leak diagnostics) are recorded and out of scope (re-evaluation amendment, cycle 4) |
| SC-4 | Boot chain: addon classes loaded | behavioral | headless run; captured stdout contains the exact line `addon classes loaded (GlulxeVM, GlkShim)` |
| SC-5 | Boot chain: story file present | behavioral | same capture; `story file present: res://builds/disenchantment-bay.ulx (N bytes)` with parsed N > 0 (runtime-reported count, not a byte comparison) |
| SC-6 | Docs state the root-layout convention; nested-layout claims gone | structural | grep sweep over `AGENTS.md` and `docs/` for `addons/glulxe_gd` and `dev/vendor`; every hit is the root-layout convention statement or a legitimate symlink-free path reference; no stale two-level `addons/glulxe_gd/addons/…` claim, no `dev/vendor` reference remains |
| SC-7 | Pointer ancestry, tag, and worktree preserved | structural | `git -C dev/addons/glulxe_gd merge-base --is-ancestor 890b319 0bc8908` passes; `git -C dev/addons/glulxe_gd ls-remote --tags origin` still peels `inform7-godot-dev/5-glulxe_gd` to `890b319`; `git -C dev/addons/glulxe_gd status --porcelain` limited to `.issues/` + `.uid` artifacts |
| SC-8 | Build pipelines unaffected | behavioral | `scripts/build_story.sh …` exit 0 + `dev/builds/disenchantment-bay.ulx` exists; `scripts/build_reference.sh` exit 0 + `test -x .tools/ref-terp/bin/glulxe` |
| SC-9 | Tri-point pin intact | structural | engine `--version` 4.8.stable; `config/features` `"4.8"`; docs pin record unchanged |

## Dependencies

| Reference | Relationship | Status |
|---|---|---|
| inform7-godot-dev#5 (M0 dev-folder setup) | blocker-resolver: this spec's SC-3/4/5 unblock #5's boot-chain criteria in the same PR (stacked branch); the PR carries one commit per issue and closes both | open — pending this spec's implementation |
| Submodule `inform7-godot` at `0bc8908` (= its `origin/main`; tag `inform7-godot-dev/5-glulxe_gd` peels to ancestor `890b319`) | the state this work's pointer commit records | verified 2026-12-29: checkout at `0bc8908` == origin/main; describe `5-glulxe_gd-3-g0bc8908` |
| Submodule upstream #6 ("relocate plugin content to repo root", merge `0bc8908`) | the external fact that superseded this spec's original approach (revision trigger) | merged upstream 2026-12-29 (post-original-approval) |
| `dev/scripts/dev_player.gd` (as-authored preloads + #5's stdout mirror) | the references the root-layout mount resolves; no edit needed in this work | satisfied — #5's branch carries the mirror commit |
| docs surfaces (`AGENTS.md`, `docs/repo-setup.md`) | R-6's convention alignment; `docs/godotengine-directory.md` only if the sweep names the nested layout | to edit in the same work |

## Traceability

| Requirement | Verified by |
|---|---|
| R-1 | SC-1 |
| R-2 | SC-2 |
| R-3 | SC-3 |
| R-4 | SC-4 |
| R-5 | SC-5 |
| R-6 | SC-6 |
| R-7 | SC-7 |
| R-8 | SC-3, SC-4, SC-5 |
| R-9 | SC-8 |
| R-10 | SC-9 |

## Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Submodule post-#6 root layout (plugin at repo root) | code | `dev/addons/glulxe_gd/` working tree at `0bc8908` (`plugin.cfg`, `vm/GlulxeVM.gd`, `glk/GlkShim.gd` at root; no `addons/` dir) | read 2026-12-29 |
| Submodule upstream PR #7 (the #6 merge) | git | `dev/addons/glulxe_gd` log: `0bc8908 Merge pull request #7 from michael-conrad/feature/6-deployable-plugin-root`; `d96e67c refactor(#6): relocate plugin content to repo root (pure move)` | read 2026-12-29 |
| Parent reference surfaces | code | `dev/project.godot` (`editor_plugins/enabled`), `dev/scripts/dev_player.gd` preloads | read 2026-12-29 — unchanged from the original defect's observation; the root layout now satisfies them |
| Pointer freshness | git | `git -C dev/addons/glulxe_gd status -sb` (`main...origin/main`, even); `git submodule status` (`+0bc8908…` drift vs recorded gitlink `890b319`) | read 2026-12-29 |
| Stale nested-layout doc claims | doc | `docs/repo-setup.md` step 2a; `AGENTS.md` layout block | read 2026-12-29 |
| Setup doc step 2 (mount at `dev/addons/glulxe_gd`) | doc | `docs/repo-setup.md` | read 2026-12-29 — the mount path statement survives in re-derived form |
| AGENTS.md mount contract | doc | `AGENTS.md` | read 2026-12-29 |
| Bootstrap trio (defect surfaces, as-authored) | code | `dev/project.godot`, `dev/scripts/dev_player.gd`, AGENTS.md bootstrap note | read 2026-12-29; no edit needed in this work |

## Cost Frame

- SC-1: one gitlink commit, minutes; skipping leaves the recorded pointer stale and every fresh checkout broken.
- SC-2: three `test -f` calls, seconds; the cheap fact the whole approach rests on.
- SC-3/SC-4/SC-5: headless runs, seconds each; skipping leaves the enablement unproven — the defect this spec exists to close would persist.
- SC-6: doc sweep, minutes; skipping leaves a divergence trap documented as a working path for the next reader.
- SC-7/SC-9: read-backs, near-zero; skipping risks pointer/tag/pin regressions.
- SC-8: story + reference builds, minutes (network only on first docker pull); skipping leaves the pipelines unguarded against the pointer bump.

## Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| Submodule main advances further before implementation runs | the gitlink commit records the then-current `origin/main` SHA; the spec's name-shape (`0bc8908` as cycle-time value) is satisfied by the recorded state, not the literal | re-read `origin/main` at bump time; the SC-1 instrument asserts the state actually recorded, and R-7's ancestry duty (`890b319`) still holds |
| `.uid` artifacts regenerate inside the submodule checkout | expected engine behavior | never committed (R-7's allowance) |
| Editor re-injects autoloads / rewrites `project.godot` header | plugin-managed editor session state | out of this work's edits; the closing state matches committed content (as #5 already does) |
| `.gitmodules` entry modified by a submodule toolchain side effect during the bump | regression against R-1 | SC-1's `.gitmodules` diff instrument catches it; remediate by restoring `.gitmodules` before the commit |
| Gitlink bump conflicts between this branch and remote trunk | trunk has no glulxe_gd pointer change (merge #12 predates the drift) | rebase resolution records the single fresh pointer; report-with-evidence if trunk moved underneath |

## Completion gate

Every success criterion SC-1 … SC-9 passes before this deliverable is complete; partial fixes are not permitted.

🤖 Co-authored with AI: GLM-5.3-Flash (glm-5.3-flash)
