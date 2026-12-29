# Spec — Parent dev project's plugin paths don't resolve under the documented submodule mount layout

## Intent and Executive Summary

**Problem Statement:** The parent dev project (`dev/`) references the glulxe_gd plugin at `res://addons/glulxe_gd/...`, but the submodule mounts as a full repository whose plugin content is nested one level deeper: on disk the plugin lives at `dev/addons/glulxe_gd/addons/glulxe_gd/` (`plugin.cfg`, `vm/GlulxeVM.gd`, `glk/GlkShim.gd`). That nested layout is exactly what the parent's own setup doc verifies (`docs/repo-setup.md` step 2a checks `dev/addons/glulxe_gd/addons/glulxe_gd/glk/GlkShim.gd`), so the mount is correct and the parent path references are the defect.

**Root Cause / Motivation:** The bootstrap trio was hand-authored pre-provision with plugin paths written as if the submodule root were the plugin directory. Evidence (2026-12-29, headless import during #5's setup):

- `dev/project.godot` `editor_plugins/enabled` lists `res://addons/glulxe_gd/plugin.cfg` — no `plugin.cfg` exists at `dev/addons/glulxe_gd/plugin.cfg`.
- `dev/scripts/dev_player.gd` preloads `res://addons/glulxe_gd/vm/GlulxeVM.gd` and `res://addons/glulxe_gd/glk/GlkShim.gd` — both fail: `SCRIPT ERROR: Parse Error: Preload file … does not exist` (headless import exit code still 0, so the failure hides behind a green exit).
- The hard constraint (observed 2026-12-29 in the editor scan): the plugin's **own scripts** use absolute `res://addons/glulxe_gd/...` paths internally (e.g. `GlulxeVM.gd:23` preloads `res://addons/glulxe_gd/vm/GlulxMemory.gd`). Godot has no resource-path remap mechanism. Therefore **no repointing of the parent's references can work**: the plugin directory itself must resolve at `res://addons/glulxe_gd/`, i.e. at disk path `dev/addons/glulxe_gd/`, while the submodule checkout can never occupy that path with its plugin at its root (the submodule root is a full repo — it contains `addons/glulxe_gd/`, `docs/`, `test/`).

Net effect: the glulxe_gd plugin is never actually loaded/enabled in the parent project; #5's M0 boot-chain criteria (SC-3/SC-4/SC-6) are blocked on this.

**Approach Chosen:** Parent-side remount + symlink bridge. Move the registered submodule from `dev/addons/glulxe_gd` to `dev/vendor/glulxe_gd` (a vendor checkout the parent owns for repo-level artifacts: docs, roadmap, test harness, its issue store), and track a symlink `dev/addons/glulxe_gd -> vendor/glulxe_gd/addons/glulxe_gd` in the parent repo. Godot follows the symlink, so `res://addons/glulxe_gd/...` resolves to the plugin's real files — satisfying the plugin's internal absolute paths, `project.godot`'s existing enablement text, and `dev_player.gd`'s as-authored preloads, all without touching the submodule (pointer `890b319`, content, tag all preserved). Doc surfaces then state this one convention.

**Alternatives Considered & Why Discarded:**
- Repoint the parent's references to the nested path (`res://addons/glulxe_gd/addons/glulxe_gd/...`) — discarded: the plugin's own scripts use absolute `res://addons/glulxe_gd/...` paths internally; repointing parent references would leave the plugin's internal preloads unresolvable, so loading still fails at scan (observed live 2026-12-29).
- Restructure the submodule so its repo root is the plugin dir — discarded: plugin-side change to the submodule's layout (docs/roadmap/test live beside the plugin), against #5's R-12 and the submodule's own README contract; heavier than the parent-side fix, and the submodule's internal paths would then resolve only for parents that mount the repo root as an addon, breaking its self-contained test harness layout.
- A second submodule registration of the same URL at the plugin path — discarded: the plugin dir is *inside* the submodule root; no registration point yields `dev/addons/glulxe_gd = plugin dir` (mounting at `dev/` is impossible — project-root collision).
- `.gdignore` or ignore-based suppression — discarded: hides the plugin from the project entirely, the opposite of enablement.

**Key Design Decisions:**
1. Vendor path `dev/vendor/glulxe_gd` for the submodule checkout (conventional vendor placement; the `dev/` tree is the parent's).
2. The symlink is a tracked parent-repo file; Godot's res:// resolution follows it on Linux (the repo's only current checkout platform — local-path origin; a Windows-checkout limitation is recorded in the convention doc).
3. The submodule's issue-store mount (`dev/vendor/glulxe_gd/.issues/`) moves with the checkout; the local-issues host-map configuration follows the new path in the same work.
4. Stacking with #5: this spec lands first (it owns the mount convention and the docs); #5's open branch then rebases onto the remount and resumes its boot-chain criteria (SC-3/SC-4/SC-6) against the composed state. The pointer SHA stays `890b319` (hash-permanence tag `inform7-godot-dev/5-glulxe_gd` already pushed).

**User Intent / Original Prompt:** Observed failures (2026-12-29, during inform7-godot-dev#5's setup — the spec's provenance anchor):
- Headless import capture: `SCRIPT ERROR: Parse Error: Preload file "res://addons/glulxe_gd/vm/GlulxeVM.gd" does not exist. at: GDScript::reload (res://scripts/dev_player.gd:18)` and the same for `glk/GlkShim.gd` (line 19) — import exit code still 0.
- Editor scan capture (`launch.sh --editor-only` log, same day): `SCRIPT ERROR: Parse Error: Preload file "res://addons/glulxe_gd/vm/GlulxMemory.gd" does not exist. at: GDScript::reload (res://addons/glulxe_gd/addons/glulxe_gd/vm/GlulxeVM.gd:23)` — the plugin's internal absolute path failing under the mount.
- Developer statement (2026-12-29, in response to the setup session's blocker report asking for direction on the resolution route): "I have no clue, you wrote the specs, not me." — recorded as the developer's deferral of the canonical-resolution decision to the authored records; the conversion and its approach are agent-authored under the issues card's work-entry conversion, and approval remains the developer's gate.

## Not Included

- Submodule content, pointer, or tag changes — the gitlink stays `890b319`; no plugin file is modified, committed, or deleted.
- #5's remaining setup criteria (provisioning already done; boot-chain criteria resume on #5's branch after this lands).
- Story-build pipeline and `dev/builds/` behavior (unchanged).
- Windows-checkout engineering beyond recording the limitation in the convention doc.

## Requirements

- R-1: The submodule SHALL be re-registered at `dev/vendor/glulxe_gd` in `.gitmodules` with the same origin and recorded SHA (`890b319`), content untouched.
- R-2: A tracked symlink `dev/addons/glulxe_gd` SHALL resolve to the plugin directory, so `res://addons/glulxe_gd/plugin.cfg` exists on disk (readlink + existence check).
- R-3 (behavior): The parent dev project SHALL load the plugin without missing-file errors: `scripts/godot.sh --headless --import` exits 0 with no `SCRIPT ERROR`/`ERROR:` lines.
- R-4 (behavior): A headless run SHALL print `addon classes loaded (GlulxeVM, GlkShim)` (the #5 R-3 mirror prints it to stdout).
- R-5 (behavior): A headless run SHALL print `story file present: res://builds/disenchantment-bay.ulx (N bytes)` with N > 0.
- R-6 (docs): `AGENTS.md`, `docs/repo-setup.md`, and any sibling doc naming the old mount path SHALL state one consistent convention: submodule checkout at `dev/vendor/glulxe_gd`, plugin reachable at `res://addons/glulxe_gd` through the tracked symlink; the Windows-checkout limitation recorded.
- R-7 (unchanged-behavior): The submodule SHALL remain at recorded pointer `890b319`, tree clean in the tracked-content sense (untracked limited to the sanctioned `.issues/` mount and Godot-4.8 `.uid` artifacts), and its pushed hash-permanence tag SHALL NOT be moved or deleted.
- R-8 (must-not-happen): The parent SHALL NOT reference a plugin file by a path that fails `ResourceLoader.exists`/disk existence after this work — the import/run instruments cover this.
- R-9 (unchanged-behavior): `scripts/build_story.sh` and `scripts/build_reference.sh` SHALL be unaffected by the remount (exit 0, same outputs).
- R-10 (preservation): The tri-point engine pin SHALL remain intact (no engine/feature/doc pin edits in this work).

## Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | Submodule registered at `dev/vendor/glulxe_gd`, pointer `890b319` | structural | `git submodule status` lists the new path at `890b319` non-dirty; `grep -A2 "vendor/glulxe_gd" .gitmodules` shows path + unchanged url |
| SC-2 | Symlink resolves to the plugin dir | structural | `readlink dev/addons/glulxe_gd` equals the expected target; `test -f dev/addons/glulxe_gd/plugin.cfg` passes |
| SC-3 | Headless import clean with the plugin mounted | behavioral | `scripts/godot.sh --headless --import`; exit 0 and captured output contains no `SCRIPT ERROR` / `ERROR:` lines |
| SC-4 | Boot chain: addon classes loaded | behavioral | headless run; captured stdout contains the exact line `addon classes loaded (GlulxeVM, GlkShim)` |
| SC-5 | Boot chain: story file present | behavioral | same capture; `story file present: res://builds/disenchantment-bay.ulx (N bytes)` with parsed N > 0 (runtime-reported count, not a byte comparison) |
| SC-6 | Docs state one convention; old mount references gone | structural | grep sweep over `AGENTS.md` and `docs/` for `dev/addons/glulxe_gd`; every hit is either the convention statement (vendor path + symlink) or an updated reference — no stale mount claim remains |
| SC-7 | Submodule pointer/content/tag preserved | structural | `git submodule status` = `890b319`; `git -C dev/vendor/glulxe_gd status --porcelain` limited to `.issues/` + `.uid` artifacts; `git ls-remote --tags origin` still peels `inform7-godot-dev/5-glulxe_gd` to `890b319` |
| SC-8 | Build pipelines unaffected | behavioral | `scripts/build_story.sh …` exit 0 + `dev/builds/disenchantment-bay.ulx` exists; `scripts/build_reference.sh` exit 0 + `test -x .tools/ref-terp/bin/glulxe` |
| SC-9 | Tri-point pin intact | structural | engine `--version` 4.8.stable; `config/features` `"4.8"`; docs pin record unchanged |

## Dependencies

| Reference | Relationship | Status |
|---|---|---|
| inform7-godot-dev#5 (M0 dev-folder setup) | blocker-resolver: this spec's SC-3/4/5 unblock #5's SC-3/4/6; #5 rebases onto this work and resumes; the pointer SHA (`890b319`) and its tag carry over | open — pending this spec's approval and implementation |
| Submodule `inform7-godot` at `890b319` (tag `inform7-godot-dev/5-glulxe_gd`) | the recorded pointer this work preserves | satisfied (verified 2026-12-29, `ls-remote` peels to `890b319`) |
| `dev/scripts/dev_player.gd` (as-authored preloads + #5's stdout mirror) | the references the symlink makes resolvable; no edit needed in this work | satisfied — #5's branch carries the mirror commit |
| local-issues host-map config (`.opencode/tools/local-issues-host-maps.conf`) | the submodule issue-store path moves with the checkout | to update in the same work |
| docs surfaces (`AGENTS.md`, `docs/repo-setup.md`, `docs/godotengine-directory.md`) | R-6's convention alignment | to edit in the same work |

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
| Submodule README (plugin lives at the repo's own `addons/glulxe_gd/`) | doc | `dev/addons/glulxe_gd/README.md` | read 2026-12-29 |
| Setup doc step 2a (verifies the nested disk layout) | doc | `docs/repo-setup.md` | read 2026-12-29 |
| Bootstrap trio (the defective references) | code | `dev/project.godot`, `dev/scripts/dev_player.gd` | read 2026-12-29 |
| Plugin internal res:// paths (the hard constraint) | code | `dev/addons/glulxe_gd/addons/glulxe_gd/vm/GlulxeVM.gd` (:23) et al. | read 2026-12-29 |
| Editor-scan error capture (evidence of the failure shape) | log | `/tmp/opencode/launch-editor-5.log` | captured 2026-12-29 |
| AGENTS.md mount contract | doc | `AGENTS.md` | read 2026-12-29 |

## Cost Frame

- SC-1/SC-2: one git submodule path move + one symlink, minutes; skipping leaves the plugin unresolvable and every consumer broken.
- SC-3/SC-4/SC-5: headless runs, seconds each; skipping leaves the enablement unproven — the defect this spec exists to close would persist.
- SC-6: doc sweep, minutes; skipping leaves the divergent-path trap documented for the next reader.
- SC-7/SC-9: read-backs, near-zero; skipping risks pointer/pin regressions.
- SC-8: story + reference builds, minutes (network only on first docker pull); skipping leaves the pipelines unguarded against the remount.

## Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| Symlink checkout on Windows (no symlink support in plain checkout) | the tracked symlink materializes as a text file | recorded limitation in the convention doc; no Windows checkout currently exists (local-path origin) |
| Godot does not follow the symlink | res://addons/glulxe_gd/... still missing at import | report-with-evidence; fall back to the discarded restructure alternative via developer direction |
| Editor re-injects MCPRuntimeProbe autoload / rewrites project.godot header | plugin-managed editor session state | out of this work's edits; the closing state restores `project.godot` to committed content (as #5 already does) |
| Submodule gitlink conflict between this branch and #5's open branch | both record `890b319`; path moves here | stacking: this lands first; #5 rebases and its pointer-capture commit re-records at the new path |
| `.uid` artifacts regenerate inside the vendor checkout | expected engine behavior | never committed by this work (R-7's allowance) |

## Completion gate

Every success criterion SC-1 … SC-9 passes before this deliverable is complete; partial fixes are not permitted.

🤖 Co-authored with AI: build/plan agent (deepseek-v4-pro)
