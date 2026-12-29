# Plan — #13 Parent dev project's plugin-resolve path (remount + symlink bridge)

## Goal

Execute the validated spec (`.issues/13/spec.md`): re-register the glulxe_gd submodule at `dev/vendor/glulxe_gd` (pointer `890b319` untouched), track a symlink `dev/addons/glulxe_gd -> vendor/glulxe_gd/addons/glulxe_gd`, align the parent docs to the one convention, and demonstrate the plugin resolving at `res://addons/glulxe_gd/` through the parent's own scripts. **Stacked with #5's work**: the items land on `feature/5-dev-folder-setup` (issue #5's open branch, per the developer's stacking directive and the git-workflow-branch one-branch-per-scope rule), the PR carrying one squashed commit per issue and closing both #13 and #5. Submodule content is untouched; the symlink premise is established empirically by this plan's own instruments.

## Execution surface

- Repository: `michael-conrad/inform7-godot-dev` (root). Branch: stacked on `feature/5-dev-folder-setup` (no new branch — the developer's `stack with #5 work` directive; the branch was created by this agent, is unmerged, and no other party holds it).
- Base state carried from the #5 work: pointer capture commit `efb5be4`, R-3 mirror commit `ec01924`, trunk tip `06a8c91`.
- Environment: engine tooling provisioned (`.godotengine/`, `scripts/godot.sh` sanctioned); docker present.
- Boundary exclusions: no submodule file is authored — I-1's move relocates the checkout and changes only the parent's `.gitmodules` path entry; no engine pin edits (R-10/SC-9); no story/reference pipeline change (SC-8 verifies unchanged behavior); no deck-checkout file is touched (the cycle-1 validation finding removed the host-map surface; the submodule store's re-discovery is issues-card workspace maintenance, out of scope).

## Items

- **I-1 — Submodule remount (R-1, SC-1)**
  - Deliverable: submodule re-registered at `dev/vendor/glulxe_gd` — `.gitmodules` path entry and gitlink moved, same origin and SHA.
  - RED: `git submodule status` lists the checkout at `dev/addons/glulxe_gd` (current state); `.gitmodules` names that path.
  - GREEN: `git mv dev/addons/glulxe_gd dev/vendor/glulxe_gd`; verify `.gitmodules` auto-updates (correct it manually only if the tool leaves it stale).
  - Tier marks: instrument class — fact check (`git submodule status`, `.gitmodules` read-back); no authored test.
  - Instrument: `git submodule status` lists `dev/vendor/glulxe_gd` at `890b319` non-dirty; `grep -A2` on `.gitmodules` shows the new path with the unchanged origin URL.
  - Guard: `git -C dev/vendor/glulxe_gd status --porcelain` unchanged from the pre-move state (same `.issues/` + `.uid` untracked entries only) — the move relocates, never rewrites; the submodule's `git submodule status` inside stays consistent (its own `.issues/` worktree travels with it — report-with-evidence if the worktree registration breaks, then issues-card §7 repair).

- **I-2 — Tracked symlink bridge (R-2, SC-2)**
  - Deliverable: `dev/addons/glulxe_gd` as a tracked symlink to `vendor/glulxe_gd/addons/glulxe_gd` (relative target).
  - RED: `dev/addons/glulxe_gd/plugin.cfg` does not exist on disk (verified 2026-12-29).
  - GREEN: `ln -s vendor/glulxe_gd/addons/glulxe_gd dev/addons/glulxe_gd`; git adds the symlink as mode 120000.
  - Tier marks: instrument class — fact check (`readlink`, `test -f`, `git ls-files -s`); no authored test.
  - Instrument: `readlink dev/addons/glulxe_gd` equals the expected relative target; `test -f dev/addons/glulxe_gd/plugin.cfg` passes; `git ls-files -s dev/addons/glulxe_gd` shows mode `120000` (tracked symlink, no content leak).
  - Guard: the symlink target is relative (survives any checkout location); resolution ends inside the vendor checkout's plugin dir — no path outside the two repos' surfaces.

- **I-3 — Headless import clean (R-3, SC-3; establishes the symlink premise empirically)**
  - Deliverable: import run proving the plugin resolves at `res://addons/glulxe_gd/`.
  - RED: the captured import from #5's cycle showed `SCRIPT ERROR: Preload file … does not exist` lines (2026-12-29).
  - GREEN: consequence of I-1 + I-2; this item runs the instrument.
  - Tier marks: instrument class — fact check (exit + output scan); no authored test.
  - Instrument: `scripts/godot.sh --headless --import`; exit 0 and captured output contains no `SCRIPT ERROR` / `ERROR:` lines.
  - Guard: the run must not create tracked files — the SC-10-class git-status check after the run (parent `.uid` artifacts: `dev/scripts/dev_player.gd.uid` already committed; any new untracked `.uid` under `dev/` is reported, never committed without decision).

- **I-4 — Boot-chain demonstration (R-4, R-5, SC-4, SC-5)**
  - Deliverable: headless run capture with the exact `addon classes loaded (GlulxeVM, GlkShim)` line and the `story file present: res://builds/disenchantment-bay.ulx (N bytes)` line, N > 0.
  - RED: no in-cycle capture exists asserting these lines (the #5 blocking finding).
  - GREEN: consequence of I-3; this item runs the instrument.
  - Tier marks: instrument class — fact check (captured stdout match + N-parse); no authored test.
  - Instrument: `scripts/godot.sh --headless` (dev project main scene), capture; assert the exact addon line; assert the story line with parsed N > 0 (runtime-reported count, not a byte comparison — R-13 of #5's spec applies by extension).
  - Guard: `dev_player.gd` is untouched by this work (its as-authored preloads are the references the symlink makes resolvable).

- **I-5 — Docs convention alignment (R-6, SC-6)**
  - Deliverable: one consistent convention in `AGENTS.md`, `docs/repo-setup.md`, and any sibling doc naming the old mount path: submodule checkout at `dev/vendor/glulxe_gd`, plugin reachable at `res://addons/glulxe_gd` through the tracked symlink; Windows-checkout limitation recorded.
  - RED: the docs verify the nested disk layout (`docs/repo-setup.md` step 2a) and name `dev/addons/glulxe_gd/` as the submodule root (AGENTS.md, repo-setup step 2) — both now divergent from the landed convention.
  - GREEN: edit the named doc surfaces directly — docs are plain markdown (not Godot files), so the gdmcp authoring mandate (R-11, Godot project/scene/config files) does not govern them. Update: AGENTS.md (layout line), repo-setup.md (steps 2/2a — the mount path and its verification path), godotengine-directory.md only if it names the old path (sweep-gated).
  - Tier marks: instrument class — fact check (grep sweep); no authored test.
  - Instrument: `grep -rn "dev/addons/glulxe_gd" AGENTS.md docs/` — every hit is either the convention statement (vendor path + symlink) or an intentional reference to the *symlink* path (which is legitimate: the symlink lives at `dev/addons/glulxe_gd`); no stale claim that the submodule checkout root is `dev/addons/glulxe_gd`.
  - Guard: no doc claim is deleted — stale ones are replaced with the convention, preserving the failure-map and instruction content.

- **I-6 — Build-pipeline unchanged-behavior check (R-9, SC-8)**
  - Deliverable: both build pipelines verified unaffected by the remount.
  - RED: no post-remount run exists.
  - GREEN: none — read/run-only item.
  - Tier marks: instrument class — fact check (script exits + path existence); no authored test.
  - Instrument: `scripts/build_story.sh "dev/test/games/disenchantment-bay/Disenchantment Bay.i7" disenchantment-bay` exit 0 + `test -f dev/builds/disenchantment-bay.ulx`; `scripts/build_reference.sh` exit 0 + `test -x .tools/ref-terp/bin/glulxe`. No byte verification of outputs (R-13).
  - Guard: outputs land in the same gitignored paths; no pipeline file is edited.

- **I-7 — Preservation read-backs (R-7, R-10, SC-7, SC-9)**
  - Deliverable: none — read-back item over the closing state.
  - RED: the preservation facts are unverified post-remount in this cycle.
  - GREEN: none — consequence of I-1/I-2; runs the instruments.
  - Tier marks: instrument class — fact check (git read-backs); no authored test.
  - Instrument: `git submodule status` = `890b319` at the vendor path; `git -C dev/vendor/glulxe_gd status --porcelain` shows only `.issues/` + `.uid` untracked entries; `git -C dev/vendor/glulxe_gd ls-remote --tags origin | grep 5-glulxe_gd` peels to `890b319`; engine `--version` = 4.8.stable + `grep config/features dev/project.godot` = `"4.8"` + docs pin row unchanged.
  - Guard: any drift from `890b319` or a changed pin halts the cycle (report-with-evidence).

## Dependency order

I-1 → I-2 → I-3 → I-4 → I-5 → I-6 → I-7 (closure).

Reasons: the move (I-1) must precede the symlink's creation (I-2) — the target path only exists after the checkout relocates; the symlink must exist before any res:// run (I-3, I-4, I-6) because those instruments observe the resolution; the docs alignment (I-5) follows the landed convention (the facts it states must exist); preservation read-backs (I-7) close over the final state. The stacked composition's recording (spec Key Design Decision 3 + the verification summary's citation statement) is a citation fact, not a work item. No cycles.

## Deferrals

- If the symlink premise fails (I-3 still shows missing-file errors with the symlink in place) → report-with-evidence-and-halt for developer direction; the spec's Edge Cases fallback (restructure alternative) is not self-authorized.
- Any new untracked `.uid` artifact under `dev/` (parent surfaces) beyond the already-committed `dev_player.gd.uid` → report and await direction (per the #5 work-record precedent, `.uid` artifacts are engine-managed; but new parent-side ones are a disposition decision, not plan scope).
- Git history shape at PR: #5's pointer-capture commit (`efb5be4`) and mirror commit (`ec01924`) plus this work's commits squash to one per-issue commit set at PR creation (agent-owned rewrite, rule 3) — deferred to PR prep, stated here as the stacking outcome.
- No deferred decisions otherwise: every spec SC's implementation route is stated by the spec's instruments.

## Traceability

| Item | SC(s) |
|---|---|
| I-1 | SC-1 |
| I-2 | SC-2 |
| I-3 | SC-3 |
| I-4 | SC-4, SC-5 |
| I-5 | SC-6 |
| I-6 | SC-8 |
| I-7 | SC-7, SC-9 |

## Verification summary

- All items verify through fact checks (script exits, git read-backs, captured stdout) — no authored test files exist; the spec's instrument set is the verification surface.
- Cycle-time runs: I-3, I-4, I-6, I-7 instruments execute in this session with captured output; I-1/I-2's git read-backs execute at their items. PR-check time: the structural sweeps (I-5's grep, I-7's read-backs) re-run at verify time against the final state.
- Stacked composition recording (the spec's Key Design Decision 3): I-3's and I-4's captures are, by their single-sourcing statement, cited as **#5's** SC-3/SC-4/SC-6 evidence in the PR body — one run, two specs' criteria, no duplicate runs.
- Failure modes the instrument set does not observe: Windows-symlink checkouts (recorded limitation, no Windows checkout exists — reviewer judgment at the verify dispatch); the symlink-failure contingency (Edge Cases fallback — caught by I-3's own instrument failing, routed to the halt disposition above); doc claims beyond the sweep's reach (caught by the fresh-context verify dispatch).
