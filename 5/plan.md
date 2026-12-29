# Plan — #5 Setup: dev/ Godot work folder for glulxe_gd submodule development (roadmap M0)

## Goal

Execute the validated spec (`.issues/5/spec.md`) on the parent repo's dev surfaces: provision the engine tooling, verify the M0 wiring chain headlessly, land the smoke controller's stdout transcript mirror (R-3, the spec's one anticipated edit, routed through gdmcp), exercise the story-build and reference-oracle pipelines, smoke the editor/MCP route, close the lifecycle, and land the pending submodule pointer-bump capture. The deliverable is one feature branch on **michael-conrad/inform7-godot-dev** carrying the pointer bounce and the R-3 edit; all provisioned artifacts stay untracked (R-9). Submodule content is untouched (R-12).

## Execution surface

- Repository: `michael-conrad/inform7-godot-dev` (root repo, parent project). Branch: `feature/5-dev-folder-setup`, cut from the live-verified trunk tip `main = origin/main = 06a8c91` (verified 2026-12-29 this session), with the per-submodule remote-tip comparison executed: `dev/addons/glulxe_gd` HEAD `890b319` = `origin/main` tip `890b319` → outcome `at-tip`.
- Environment: docker present; `inform7` CLI absent (docker fallback route); network required for provisioning; `.godotengine/`, `.godot-home/`, `dev/builds/` are untracked provisioned/pinned artifacts.
- Boundary exclusions: no plugin (submodule) file is modified — R-12/SC-12 owns the clean-tree and recorded-pointer facts, and the submodule repo is not even branched; no roadmap M1+ work — the R-3 mirror is a runtime-print clause on the existing smoke controller, not behavior work; no CI or build-framework change — this spec only *exercises* the documented scripts; no sibling-defect fixes — #6/#7/#8 landed, and any new defect found becomes a filed issue, never an ad-hoc fix in this cycle.

## Items

Item ordering states one deliverable chain; each item's run output is its evidence.

- **I-1 — Provision the engine tooling**
  - Deliverable: `.godotengine/` engine binary, `.tools/gdmcp/bin/gdmcp`, `dev/addons/godot_mcp/` plugin, all at pinned versions, via `scripts/provision-godot.sh`.
  - RED: `.godotengine/Godot_v4.8-stable_linux.x86_64` absent; the three version probes fail (verified 2026-12-29: `.godotengine/` does not exist).
  - GREEN: run `scripts/provision-godot.sh`; idempotent by design.
  - Tier marks: instrument class — fact check (script exit + version probes); no authored test.
  - Instrument: engine `--version` → `4.8.stable`; `gdmcp --version` → `1.0.8`; `grep version dev/addons/godot_mcp/plugin.cfg` → `1.0.8`.
  - Guard: tri-point pin (R-10) — SC-11's read-back after provisioning asserts the provisioned binary still matches `dev/project.godot` `"4.8"` and the docs pin.

- **I-2 — Submodule pointer-capture commit**
  - Deliverable: parent-side commit bumping `dev/addons/glulxe_gd` gitlink to `890b319` (from the recorded older pointer).
  - RED: `git submodule status` shows the `+`-dirty row (current workspace state, verified 2026-12-29); the parent branch records the stale gitlink.
  - GREEN: commit the pointer on the feature branch (branch-level capture commit, sanctioned by `git-workflow-branch` rule 3) — pointer rides with real changes in the PR's squashed per-issue commit. Deck-mandated precondition owned by the same rule: because this commit records the pointer, the recorded SHA must carry a pushed annotated hash-permanence tag — `890b319` currently carries none (verified 2026-12-29: `git tag --points-at` empty; the describe string is not a tag) — so the tag `inform7-godot-dev/5-glulxe_gd` is created on `890b319`, pushed to the submodule remote, and verified via `git ls-remote --tags`, executed as `git-workflow-branch` rule 3 discipline inside I-2's execution; it is not a spec-derived plan work item and not an SC trace.
  - Tier marks: instrument class — fact check (`git submodule status`, `git ls-remote --tags`); no authored test.
  - Instrument: `git submodule status` shows the gitlink at `890b319` with no dirty marker after the commit; `git ls-remote --tags` lists the tag resolving to `890b319`.
  - Guard: `git -C dev/addons/glulxe_gd status --porcelain` shows no entry outside the sanctioned `.issues/` mount after capture (R-12, amended; the `?? .issues/` line is expected). Hash-permanence duty stays owned by `git-workflow-branch` rule 3; `git-workflow-pr` §2(d-2) re-verifies the pushed tag at PR creation.

- **I-3 — Addon-enabled read-back**
  - Deliverable: none (read-back item). The addon enablement is already present in `dev/project.godot`; this item pins it against any later edit.
  - RED: `grep -n "glulxe_gd/plugin.cfg" dev/project.godot` fails (would fail only if enablement lost; pre-verified present 2026-12-29).
  - GREEN: none needed — if the read-back fails, enabling the addon is a Godot project-config edit routed through launch → gdmcp (R-11 mandate).
  - Tier marks: instrument class — fact check (read-back); no authored test.
  - Instrument: `grep` read-back of the `enabled` line, asserting `res://addons/glulxe_gd/plugin.cfg` appears.
  - Guard: the `godot_mcp` entry in the same `enabled` array is preserved — the read-back asserts both entries.

- **I-4 — Headless import**
  - Deliverable: imported `.godot/` resource cache for the dev project, produced with the addon mounted.
  - RED: `scripts/godot.sh --headless --import` has never run post-provision on this tree.
  - GREEN: run it after I-1.
  - Tier marks: instrument class — fact check (exit code + output scan); no authored test.
  - Instrument: exit code 0; output contains no `SCRIPT ERROR`/`ERROR:`/missing-dependency lines (grep-filtered capture).
  - Guard: the run must not create tracked files — SC-10's git-status check after the run.

- **I-5 — R-3 stdout transcript mirror + wiring correction (the authored edit)**
  - Deliverable: `dev/scripts/dev_player.gd` gains (a) the `print()` stdout mirror inside `_print`, so headless captures witness the wiring, and (b) the wiring correction the SC-3 import run evidenced: the two preloads point at the plugin content's real mounted path (`res://addons/glulxe_gd/addons/glulxe_gd/vm/GlulxeVM.gd`, `…/glk/GlkShim.gd` — the mount layout `docs/repo-setup.md` step 2a itself verifies). Edit routes through launch → gdmcp (R-11: provisioning done ⇒ bootstrap exception closed) — gdmcp command surface discovered from the running MCP service. The remaining `project.godot` enablement/mount mismatch is NOT fixed here — it is a filed sibling defect (see Deferrals).
  - RED: current `_print` (read 2026-12-29) writes only to the RichTextLabel — a headless run's captured stdout carries none of the asserted SC-4 lines; and the SC-3 run capture (executed 2026-12-29) shows `SCRIPT ERROR: Preload file "res://addons/glulxe_gd/vm/GlulxeVM.gd" does not exist` — the wiring cannot boot headless at all.
  - GREEN: add the stdout `print` inside `_print` (minimal change; keeps `_on_line_input` echo intact) and correct the two preload paths to the mounted layout. Provenance note naming provisioned-state fact + gdmcp route rides the work record (SC-13).
  - Tier marks: instrument class — fact check (headless run capture); no authored test file (the headless-run capture is the SC's own instrument class per the spec).
  - Instrument: SC-4's headless run capture (after I-6's build run) asserting the exact `addon classes loaded (GlulxeVM, GlkShim)` line — the post-build capture in I-6's instrument also carries the SC-4 line assertion.
  - Guard: `_on_line_input` behavior and RichTextLabel output unchanged — the headless run still shows the appends in the transcript path (behavioral preservation read during the SC-4 run); scene wiring untouched.

- **I-6 — Story-build pipeline + post-build smoke witness**
  - Deliverable: `dev/builds/disenchantment-bay.ulx` regenerable via the documented command; the post-build headless capture witnessing SC-6.
  - RED: command unexercised in this cycle (the existing `.ulx` predates this session's evidence bar); no captured run asserts the SC-6 line.
  - GREEN: run `scripts/build_story.sh "dev/test/games/disenchantment-bay/Disenchantment Bay.i7" disenchantment-bay` (docker fallback).
  - Tier marks: instrument class — fact check (exit + path existence + captured stdout match, R-13: no byte-verification of compiler output); no authored test.
  - Instrument: exit 0 AND `test -f dev/builds/disenchantment-bay.ulx` (existence, not content), AND one post-build headless run capture (via `scripts/godot.sh --headless` on `dev/`) asserting `story file present: res://builds/disenchantment-bay.ulx (N bytes)` with parsed N > 0 (SC-6's instrument), and carrying the SC-4 line in the same capture.
  - Guard: no R-13 violation — N is a runtime-reported count, not a byte-compared value.

- **I-8 — Reference acceptance oracle**
  - Deliverable: `.tools/ref-terp/bin/glulxe` built and executable.
  - RED: oracle build not exercised this cycle (`build_reference.sh` unrun in-session; `.tools/ref-terp` exists from prior dated work — this item re-establishes the evidence under the session's record).
  - GREEN: run `scripts/build_reference.sh`.
  - Tier marks: instrument class — fact check (exit + `test -x`); no authored test.
  - Instrument: exit 0 AND `test -x .tools/ref-terp/bin/glulxe`.
  - Guard: nothing at risk — one-way build into untracked `.tools/`.

- **I-9 — Editor/MCP reachability smoke**
  - Deliverable: launched editor with verified MCP service on `127.0.0.1:9080` (via `./launch.sh --editor-only`, adopting any running instance → direct curl probe) — establishes the gdmcp authoring route I-5 requires.
  - RED: no MCP service verified in-session; the editor was never launched this session.
  - GREEN: run the launcher; assert reachable.
  - Tier marks: instrument class — fact check (launcher output line / curl exit). No authored test.
  - Instrument: fresh path — launcher's `MCP service reachable` line; adoption path — `curl -s -o /dev/null --max-time 1 http://127.0.0.1:9080` exit 0.
  - Guard: the launcher's own startup output preserved in capture; the run report records fresh-launch vs adoption with the observed evidence.

- **I-16 — Editor lifecycle close**
  - Deliverable: the verified editor instance stopped after the last gdmcp use (I-5 — the editor need not outlive the smoke), or a recorded handoff if another active session owns the adopted instance.
  - RED: while I-9's instance runs, the lifecycle clause is unsatisfied — an idle editor would violate the session-resource rule.
  - GREEN: on the stop branch: stop the verified instance; on the handoff branch: record the handoff in the run report (branch decided by the ownership fact, per SC-8).
  - Tier marks: instrument class — fact check (process listing / recorded report). No authored test.
  - Instrument: stop branch — `pgrep -f -- '--path <project-dir>'` empty after the stop; handoff branch — the run report records the handoff.
  - Guard: no other session's process is stopped — the pgrep pattern binds to this project's path only.

- **I-10 — Harness entry**
  - Deliverable: `scripts/run_tests.sh` executed, demonstrating the deliberate M0 `quit(2)` stub path.
  - RED: unrun in-session.
  - GREEN: run it; the exit 2 is the expected stub behavior (documented deliberate stub).
  - Tier marks: instrument class — fact check (captured exit + stub message); no authored test.
  - Instrument: captured exit code 2 and the stub message in output.
  - Guard: nothing at risk.

- **I-11 — No provisioned-artifact paths tracked (SC-10)**
  - Deliverable: none — read-back item.
  - RED: the check is unverified in-session; the workspace currently carries the `M dev/addons/glulxe_gd` pointer row that I-2 will remove.
  - GREEN: none needed — the item runs its instrument; a failure names the offending tracked path for a filed defect.
  - Tier marks: instrument class — fact check (git status read-back); no authored test.
  - Instrument: `git status --porcelain` capture; assert no entry begins with `.godotengine/`, `.tools/`, `.godot-home/`, `dev/builds/`, or `dev/addons/godot_mcp/`.
  - Guard: the pointer-capture commit (I-2) and the R-3 edit (I-5) are the only expected parent changes.

- **I-12 — Tri-point pin agreement (SC-11)**
  - Deliverable: none — read-back item.
  - RED: the three surfaces are unverified as agreeing post-provision in-session.
  - GREEN: none needed — read-back; a mismatch is a provisioner defect handled per the spec's edge-case map.
  - Tier marks: instrument class — fact check (three-surface read-back); no authored test.
  - Instrument: engine `--version` output vs `dev/project.godot` `config/features` `"4.8"` vs the `docs/godotengine-directory.md` pin record, all asserting 4.8 / 4.8-stable / 4.8-stable agreement.
  - Guard: no surface is edited — read-only assertions.

- **I-13 — Submodule pointer + clean tree (SC-12)**
  - Deliverable: none — read-back item.
  - RED: the workspace's current `+`-dirty submodule row is the unremediated debt I-2 clears.
  - GREEN: none needed — consequence of I-2; this item verifies the end state.
  - Tier marks: instrument class — fact check (git read-backs); no authored test.
  - Instrument: `git submodule status` shows the gitlink at `890b319` with no dirty marker; `git -C dev/addons/glulxe_gd status --porcelain` shows no entry outside the sanctioned `.issues/` mount and engine-generated `.uid` artifacts (per the amended R-12/SC-12 — those untracked lines are expected).
  - Guard: no submodule HEAD movement or content change since I-2 — the read-back runs after the last mutating item; `.issues/` and `.uid` artifacts are never committed, ignored, or deleted by this work.

- **I-14 — Edit-record provenance (SC-13)**
  - Deliverable: none — read-back item over the work's edit record.
  - RED: no edit record exists yet in-session (the R-3 edit has not happened).
  - GREEN: none needed to author — the item verifies the record produced by I-5 (or states none-made for surfaces untouched).
  - Tier marks: instrument class — fact check (record read-back); no authored test.
  - Instrument: read-back of I-5's provenance note naming the provisioned-state fact (`.godotengine/` present — bootstrap exception closed) and the gdmcp route used; assert no Godot-file edit occurred outside that record.
  - Guard: the record's completeness is judged against the parent diff — every Godot-file edit appearing in the final diff has a record entry.

- **I-15 — No byte-verification instrument (SC-14)**
  - Deliverable: none — read-back item.
  - RED: the SC set's instruments are unverified as R-13-clean in the plan-of-record reading.
  - GREEN: none needed — read-back.
  - Tier marks: instrument class — fact check (read-back); no authored test.
  - Instrument: read-back of the executed instrument set (I-6's in particular), asserting no instrument checks story-build artifact bytes (magic, checksums, or content equality).
  - Guard: SC-6's N-parse remains the runtime-reported count, not a byte comparison.

## Dependency order

I-1 → I-2 → I-3 → I-4 → I-9 → I-5 → I-6 → I-8 → I-10 → I-16 → I-11…I-15.

Reasons: provisioning creates the `.godotengine/` binary every `godot.sh` call (I-4, I-6's capture) requires and closes the bootstrap exception that routes I-5 through gdmcp (R-11's fact is decidable only after I-1). I-9 (launch/verify the MCP service) precedes I-5 because I-5's edit routes through the gdmcp service only I-9 has verified reachable. I-5 precedes I-6's post-build capture (the asserted SC-4 line only exists after the mirror). I-2 (pointer capture, branch-level, sanctioned early) precedes I-4's import so the working tree is clean of pointer debt before run evidence is captured. I-8 and I-10 are independent of the editor lifecycle and sequence after the build chain. I-16 (stop/handoff) follows the last gdmcp use (I-5) — the editor never outlives the smoke. The read-backs (I-11…I-15) come last so each asserts the final state. No cycles.

## Deferrals

- Defects discovered during setup → sibling issue filings per spec Not-Included (route: `issues` card), never ad-hoc fixes in this cycle. One such defect already encountered: the parent plugin-path/mount mismatch (`project.godot` enablement references `res://addons/glulxe_gd/plugin.cfg`, which does not exist under the documented mount layout; plugin not actually loadable in the parent project) — filed as a sibling issue, not fixed here.
- The gdmcp edit command surface for I-5 → discovered live from the running MCP service (route: the provisioned tool's own `--help`/docs at execution time), not pre-specified.
- Fresh-launch vs adoption on I-9 → runtime fact (whether an editor instance is already running); both paths instrumented, the branch decided by the launcher's own output (spec SC-8/SC-15).
- The tagged-SHA duty on the I-2 pointer capture → owned by `git-workflow-branch` rule 3 as deck discipline (a precondition of recording the pointer), verified at PR creation by `git-workflow-pr` §2(d-2); not a spec-SC work item.
- R-12 (clean working tree): the tracked-content sense — untracked entries limited to the sanctioned `.issues/` mount and engine-generated `.uid` artifacts; no tracked dirt (amended in place 2026-12-29, twice, revision-recorded).
- The submodule `.issues/` mount's untracked presence → expected workspace fact under the amended R-12/SC-12 (spec revision 2026-12-29); no disposition change needed.
- Godot-4.8 `.uid` artifacts landing in the submodule tree → expected engine behavior under the second amended R-12/SC-12 (2026-12-29); never committed by this work; the parent-side sibling surface is #13.
- No deferred decisions otherwise: every SC's implementation route is stated by the spec's instruments.

## Traceability

| Item | SC(s) |
|---|---|
| I-1 | SC-1 |
| I-2 | SC-12 (capture side) |
| I-3 | SC-2 |
| I-4 | SC-3 |
| I-5 | SC-4, SC-6, SC-13 |
| I-6 | SC-5, SC-6 |
| I-8 | SC-7 |
| I-9 | SC-15 |
| I-10 | SC-9 |
| I-16 | SC-8 |
| I-11 | SC-10 |
| I-12 | SC-11 |
| I-13 | SC-12 |
| I-14 | SC-13 |
| I-15 | SC-14 |

## Verification summary

- All items verify through fact checks (script exits, version probes, captured stdout, read-backs) — no authored test files exist; the spec's instrument set is the verification surface.
- Cycle-time runs: I-1, I-4, I-5, I-6, I-8, I-9, I-10, I-16 instruments execute in this session with captured output. PR-check time: nothing runs beyond the recorded evidence; the structural read-backs (I-11…I-15) re-run at verification time against the branch's final state.
- Failure modes the instrument set does not observe: editor/MCP instability beyond the reachable probe (caught by reviewer judgment at the verify dispatch); provisioning network failure mid-run (caught by the provisioner's own nonzero exit, spec edge-case map); git history shape defects (caught by the fresh-context verify dispatch and the PR checklist gates).
