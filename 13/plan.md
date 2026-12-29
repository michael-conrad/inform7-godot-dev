# Plan — #13 Parent dev project's plugin-resolve pointer (post-#6 revision)

## Goal

Execute the revised spec (`.issues/13/spec.md`, revision cycle 3): record the glulxe_gd submodule pointer at its current main (`0bc8908` — the upstream #6 root-layout merge) with a single gitlink commit on the stacked branch, verify the existing mount resolves the parent's references through the post-#6 root layout (clean import + boot-chain captures), align the parent docs to the root-layout convention, and run the unchanged-behavior and preservation read-backs. **No remount, no symlink** — superseded surfaces from the original plan are deleted, not deferred. **Stacked with #5's work**: items land on `feature/5-dev-folder-setup` (the open branch this agent created for #5), the PR carrying one squashed commit per issue and closing both #13 and #5. Submodule tracked content is never edited from the parent side.

## Execution surface

- Repository: `michael-conrad/inform7-godot-dev` (root). Branch: `feature/5-dev-folder-setup` (stacking per the developer's directive carried from the original plan; git-workflow-branch one-branch-per-scope, no new branch).
- Base state carried from #5's work: pointer-capture commit `efb5be4` (records `890b319`), mirror commit `ec01924`, trunk tip `06a8c91`.
- Environment: engine tooling provisioned (`.godotengine/`, `scripts/godot.sh` sanctioned); docker present; story file present at `dev/builds/disenchantment-bay.ulx` (or rebuilt by I-6's instrument).
- Boundary exclusions: no submodule file is authored; no engine pin edits (SC-9); no story/reference pipeline file is edited (SC-8 verifies unchanged behavior); no deck-checkout file is touched; no new parent-side path machinery (vendor path, symlink, Windows notes — all deleted with the original approach).

## Items

- **I-1 — Pointer bump (R-1, SC-1)**
  - Deliverable: single gitlink commit recording `0bc8908` at `dev/addons/glulxe_gd`.
  - RED: `git submodule status` shows the `+` drift (recorded gitlink `890b319`, checkout `0bc8908`); `git status` shows `M dev/addons/glulxe_gd` (verified 2026-12-29 at implementation entry).
  - GREEN: stage and commit the gitlink only (`git add dev/addons/glulxe_gd`; commit message per repo convention, `fix(#13)` class). If `origin/main` advanced between entry and this run, re-read it and record the then-current SHA (spec Edge Cases row 1) — the SC-1 instrument asserts the recorded state, not the literal `0bc8908`.
  - Tier marks: instrument class — fact check (`git submodule status`, `git ls-files -s`, `.gitmodules` diff); no authored test.
  - Instrument: `git submodule status` lists `dev/addons/glulxe_gd` at the recorded SHA with no leading marker; `git ls-files -s dev/addons/glulxe_gd` gitlink matches; the commit's diff touches only the submodule entry (`.gitmodules` diff empty).
  - Guard: no submodule-internal file is staged; the commit contains exactly one path.
- **I-2 — Mount-resolution read-back (R-2, SC-2)**
  - Deliverable: none — read-back item over the bumped state.
  - RED: the original defect's premise (nested layout) is superseded; the read-back runs post-bump.
  - GREEN: none — consequence of I-1; runs the instrument.
  - Tier marks: instrument class — fact check; no authored test.
  - Instrument: `test -f dev/addons/glulxe_gd/plugin.cfg`, `test -f dev/addons/glulxe_gd/vm/GlulxeVM.gd`, `test -f dev/addons/glulxe_gd/glk/GlkShim.gd` — all pass. Guard: the paths resolve through the real directory, no symlink involved (`test ! -L dev/addons/glulxe_gd`).
- **I-3 — Headless import clean (R-3, SC-3)**
  - Deliverable: import run proving the plugin resolves at `res://addons/glulxe_gd/`.
  - RED: the captured import from #5's cycle showed `SCRIPT ERROR: Preload file … does not exist` lines (2026-12-29, against the pre-bump pointer).
  - GREEN: consequence of I-1; this item runs the instrument.
  - Tier marks: instrument class — fact check (exit + output scan); no authored test.
  - Instrument: `scripts/godot.sh --headless --import`; exit 0 and captured output contains no `SCRIPT ERROR` lines and no `does not exist`/preload parse failures. Plain `ERROR:` lines sourced to engine shutdown noise outside this work's surfaces (godot_mcp `_exit_tree`, engine exit-leak diagnostics — per the cycle-4 amendment recorded in the issue's validation record) are recorded and out of scope.
  - Guard: the run must not create tracked files — git-status check after the run; any new untracked `.uid` under `dev/` (parent surfaces) is reported, never committed without decision.
- **I-4 — Boot-chain demonstration (R-4, SC-4)**
  - Deliverable: headless run capture with the exact `addon classes loaded (GlulxeVM, GlkShim)` line.
  - RED: no in-cycle capture exists asserting this line against the bumped state (the #5 blocking finding).
  - GREEN: consequence of I-3; this item runs the instrument.
  - Tier marks: instrument class — fact check (captured stdout match); no authored test.
  - Instrument: `scripts/godot.sh --headless` (dev project main scene), bounded capture (the M0 scene does not quit — kill after capture; termination is instrument mechanics, not the assertion); assert the exact addon line.
  - Guard (amended by the cycle-5 record): the as-authored preloads are untouched (their resolution is what the line witnesses); other dev_player.gd lines change only under their own item (I-8).
- **I-8 — Story-witness correction (R-5, SC-5; discovered cycle 5)**
  - Deliverable: one line in `dev/scripts/dev_player.gd` — FileAccess.file_exists as the story-witness check (hand-authored bootstrap content, gdmcp-exempt; stacked #5 surface).
  - RED: two boot captures (i4-boot2/i4-boot3) printed the no-story else-branch with the 556,288-byte build present on disk — ResourceLoader.exists can never witness an unimported .ulx extension.
  - GREEN: replace the witness call with FileAccess.file_exists(story_path).
  - Tier marks: instrument class — fact check (captured stdout match + N-parse); no authored test.
  - Instrument: post-fix boot run prints `story file present: res://builds/disenchantment-bay.ulx (N bytes)` with parsed N > 0 (runtime-reported count, not a byte comparison); the preload/enablement lines are otherwise unchanged.
- **I-5 — Docs convention alignment (R-6, SC-6)**
  - Deliverable: one consistent convention in `AGENTS.md` and `docs/repo-setup.md`: the submodule checkout at `dev/addons/glulxe_gd` is a full repository whose root is the plugin directory, so `res://addons/glulxe_gd/...` resolves directly; `docs/godotengine-directory.md` only if the sweep names the nested layout (sweep-gated).
  - RED: `docs/repo-setup.md` step 2a verifies the nested two-level path (`dev/addons/glulxe_gd/addons/glulxe_gd/glk/GlkShim.gd`) — stale against the post-#6 layout (verified by grep, 2026-12-29).
  - GREEN: edit the named doc surfaces directly — docs are plain markdown (not Godot files), so the gdmcp authoring mandate (Godot project/scene/config files) does not govern them. Stale claims are replaced with the root-layout convention; failure-map and instruction content is preserved.
  - Tier marks: instrument class — fact check (grep sweep); no authored test.
  - Instrument: `grep -rn "addons/glulxe_gd" AGENTS.md docs/` — every hit is the convention statement or a legitimate path reference; no two-level `addons/glulxe_gd/addons/…` claim remains; `grep -rn "dev/vendor" AGENTS.md docs/` returns nothing.
  - Guard: no doc claim is deleted wholesale — replaced, preserving instruction content.
- **I-6 — Build-pipeline unchanged-behavior check (R-9, SC-8)**
  - Deliverable: both build pipelines verified unaffected by the pointer bump.
  - RED: no post-bump run exists.
  - GREEN: none — read/run-only item.
  - Tier marks: instrument class — fact check (script exits + path existence); no authored test.
  - Instrument: `scripts/build_story.sh "dev/test/games/disenchantment-bay/Disenchantment Bay.i7" disenchantment-bay` exit 0 + `test -f dev/builds/disenchantment-bay.ulx`; `scripts/build_reference.sh` exit 0 + `test -x .tools/ref-terp/bin/glulxe`. No byte verification of outputs.
  - Guard: outputs land in the same gitignored paths; no pipeline file is edited.
- **I-7 — Preservation read-backs (R-7, R-10, SC-7, SC-9)**
  - Deliverable: none — read-back item over the closing state.
  - RED: the preservation facts are unverified post-bump in this cycle.
  - GREEN: none — consequence of I-1; runs the instruments.
  - Tier marks: instrument class — fact check (git read-backs); no authored test.
  - Instrument: `git -C dev/addons/glulxe_gd merge-base --is-ancestor 890b319 0bc8908` passes; `git -C dev/addons/glulxe_gd ls-remote --tags origin | grep 5-glulxe_gd` peels to `890b319`; `git -C dev/addons/glulxe_gd status --porcelain` shows only `.issues/` + `.uid` untracked entries; engine `--version` = 4.8.stable + `grep config/features dev/project.godot` = `"4.8"` + docs pin row unchanged.
  - Guard: any drift from ancestry or a changed pin halts the cycle (report-with-evidence).

## Dependency order

I-1 → I-2 → I-3 → I-8 → I-4 → I-5 → I-6 → I-7 (closure).

Reasons: the gitlink commit (I-1) records the bumped pointer before any instrument observes the composed state; the mount read-back (I-2) is the prerequisite fact for the import (I-3); I-8's witness correction precedes the boot demonstration (I-4) so the story line is printable when the boot instrument runs; docs alignment (I-5) states the landed convention; the build pipelines (I-6) verify unchanged behavior; preservation read-backs (I-7) close over the final state. I-8 was discovered during I-4's first run (recorded as cycle 5 in the issue's validation record); its position reflects the dependency (boot capture needs a printable story line). No cycles.

## Deferrals

- If `origin/main` of the submodule advances between spec cycle time (`0bc8908`) and the bump commit, the recorded SHA tracks it (spec Edge Cases row 1) — reported in the completion record, not a halt.
- Any new untracked `.uid` artifact under `dev/` (parent surfaces) beyond the already-committed `dev_player.gd.uid` → report and await direction (per the #5 work-record precedent).
- Git history shape at PR: the #5 commits (`efb5be4`, `ec01924`) plus this work's gitlink and docs commits squash to one per-issue commit set at PR creation (agent-owned scoped rewrite; the branch is this agent's own, unmerged, no other party holds it) — deferred to PR prep, stated here as the stacking outcome.
- No other deferred decisions: every spec SC's implementation route is stated by the spec's instruments.

## Traceability

| Item | SC(s) |
|---|---|
| I-1 | SC-1 |
| I-2 | SC-2 |
| I-3 | SC-3 |
| I-8 | SC-5 |
| I-4 | SC-4 |
| I-5 | SC-6 |
| I-6 | SC-8 |
| I-7 | SC-7, SC-9 |

## Verification summary

- All items verify through fact checks (script exits, git read-backs, captured stdout) — no authored test files exist; the spec's instrument set is the verification surface.
- Cycle-time runs: I-3, I-4, I-6, I-7 instruments execute in this session with captured output; I-1/I-2's git read-backs execute at their items. Verify time: the structural sweeps (I-5's grep, I-7's read-backs) re-run against the final state.
- Stacked composition recording: I-3's and I-4's captures are cited as **#5's** boot-chain SC evidence in the PR body — one run, two specs' criteria, no duplicate runs.
- Failure modes the instrument set does not observe: doc claims beyond the sweep's reach (caught by the fresh-context verify dispatch); a submodule main advance mid-cycle in the narrow window between I-1's re-read and the commit (git's own commit state is the record).

🤖 Co-authored with AI: GLM-5.3-Flash (glm-5.3-flash)
