# Spec — Setup: dev/ Godot work folder for glulxe_gd submodule development (roadmap M0)

## Intent and Executive Summary

**Problem Statement:** The parent repo's `dev/` Godot project — the development work folder that hosts the `glulxe_gd` plugin submodule — exists only in unverified bootstrap form. Engine tooling has never been provisioned on this machine (no `.godotengine/` binary, no `.tools/gdmcp/`, no `dev/addons/godot_mcp/` — verified 2026-12-28), `dev/builds/` is empty, and roadmap M0's parent-project item ("minimal scene wiring `GlkShim` → UI nodes; addon enabled") has never been exercised at runtime. Until these hold, no roadmap phase's acceptance gate can be attempted from this work folder.

**Root Cause / Motivation:** The documented setup sequence (`docs/repo-setup.md` steps 3–6) has not been executed on this machine; the bootstrap trio (`dev/project.godot`, `dev/scenes/dev_main.tscn`, `dev/scripts/dev_player.gd`) was hand-authored pre-provision and its runtime behavior is unverified. Every roadmap milestone needs this folder: story builds land in `dev/builds/`, the harness runs inside the parent project, and the gdmcp authoring route serves all subsequent Godot edits (AGENTS.md).

**Approach Chosen:** Execute the repo's own documented setup sequence through its sanctioned scripts — `scripts/provision-godot.sh` (idempotent), `scripts/build_reference.sh`, `scripts/build_story.sh`, `scripts/godot.sh` (headless runs), `scripts/run_tests.sh`, `./launch.sh --editor-only` (editor/MCP smoke) — and verify each step's documented verification evidence. The one bootstrap completion this spec anticipates is the smoke controller's stdout transcript mirror (R-3); it lands through the gdmcp route (AGENTS.md authoring mandate). Defects discovered during setup are tracked in the sibling specs (#6, #7, #8), not fixed ad hoc here.

**Alternatives Considered & Why Discarded:**
- Hand-crafting engine/CLI installs or invoking the vendored binary directly — discarded: violates AGENTS.md's provisioner-first rule and the build-tooling exclusivity principle; the repo's scripts are the sanctioned toolchain.
- Treating the bootstrap files as sufficient without runtime verification — discarded: M0's parent-project bullet requires the wiring addon-enabled and working; bootstrap is unverified by definition.
- Omitting the reference oracle build — discarded: AGENTS.md's harness section makes the oracle the acceptance gate for every phase; a work folder without the oracle cannot run acceptance.
- Verifying only headlessly and skipping the editor/MCP smoke — discarded: the gdmcp authoring route is the mandated path for every subsequent Godot edit; an unverified authoring path stalls the first real edit.

**Key Design Decisions:**
1. Provisioning runs the repo's idempotent provisioner — it restores mismatched pins instead of failing.
2. Every post-provision Godot file/scene/config edit routes through launch → gdmcp (bootstrap exception applies only pre-provision — fact-decidable at edit time).
3. The story build uses the parent-side adopted sample `dev/test/games/disenchantment-bay/Disenchantment Bay.i7` with the docker fallback (no `inform7` CLI on this machine — verified 2026-12-28; adopted-sample route landed via inform7-godot-dev#10, 2026-12-29).
4. The editor launch is a bounded verification step with stop-after discipline (editor = session resource, never idle fixture — `docs/godotengine-directory.md` lifecycle SOP).

**User Intent / Original Prompt:** Developer statements (2026-12-28):
- "review roadmap, we need to setup the dev game engine work folder for working with the submodule. file spec(s) as needed for this."
- "I assume you have the submodule properly imported so you can access the full submodule? not just a subfolder in the submodule?" / "if needed, import the submodule a second time" — full-tree submodule access is a stated developer concern; verified: full tree present at the recorded pointer `c0883ff`, clean (2026-12-28).
- "do not do byte verification checks on things the compiler already handles" — instruments SHALL NOT byte-verify compiler output; the setup's claim is that the documented pipeline works, not that the compiler's product is valid.

Observed state (2026-12-28): provisioning never run; no story build; bootstrap files present; submodule mounted and clean; docker present; `inform7` CLI absent.

Observed state (2026-12-29, re-evaluation): provisioning still never run (`.godotengine/`, `.tools/gdmcp/`, `.godot-home/`, `dev/addons/godot_mcp/` all absent); the story-build pipeline has been exercised via #10 (docker route) — `dev/builds/disenchantment-bay.ulx` exists; the reference oracle is built and executable (`.tools/ref-terp/bin/glulxe`); submodule at `890b319` (three roadmap-relevant commits since `c0883ff`), parent-side pointer-bump commit pending; `inform7` CLI still absent.

**Revision record (2026-12-29, mid-implementation):** during plan cycle-2 validation the submodule's `.issues/` issue-store mount was verified present, untracked, and unignored (`?? .issues/` in `git -C dev/addons/glulxe_gd status --porcelain`), making R-12's absolute-clean-tree instrument unsatisfiable as written; R-12/SC-12 amended in place (tracked-content sense, the sanctioned `.issues/` mount explicitly allowed) — the requirement's intent (no plugin content touched) unchanged. Same cycle: the plan cycle-1 reviewer's "already tagged" claim about `890b319` was verified false (`git tag --points-at` empty; the describe string `inform7-godot-dev/4-glulxe_gd-1-g890b319` is not a tag); the tagged-SHA pointer discipline duty for the record-able pointer stands owned by `git-workflow-branch` rule 3 (deck discipline, outside the SC set).

**Revision record (2026-12-29, implementation discovery):** the headless import (SC-3's instrument run) surfaced the parent bootstrap's plugin-path mismatch: the submodule mounts as a full repo whose plugin content is nested at disk path `dev/addons/glulxe_gd/addons/glulxe_gd/` (matching `docs/repo-setup.md` step 2a's own verification path), while `dev/project.godot`'s enablement line and `dev/scripts/dev_player.gd`'s preloads reference `res://addons/glulxe_gd/` directly (no `plugin.cfg` there — `SCRIPT ERROR: Preload file … does not exist`, exit still 0). Disposition under this spec's existing clauses: the `dev_player.gd` wiring correction is the spec's anticipated edge case (Edge Cases row: wiring correction needed post-provision routes through launch → gdmcp) and lands in-scope as part of R-3's edit; the `project.godot` enablement-vs-mount mismatch (plugin not actually loadable/enabled in the parent project) is a defect, tracked in a sibling issue rather than fixed ad hoc — the approach clause's sibling-spec routing. No SC change.

**Revision record (2026-12-29):** re-evaluation against the roadmap updates landing in the submodule after the original read (`c0883ff` → `890b319`): (1) inform7-godot#1 removed the unbuildable stale cloak_of_darkness sample — the original R-4/SC-5 command referenced that removed path; R-4/SC-5/SC-6 updated to #10's adopted-sample build command (`dev/test/games/disenchantment-bay/Disenchantment Bay.i7` → `dev/builds/disenchantment-bay.ulx`), and `dev_player.gd`'s runtime strings now name `res://builds/disenchantment-bay.ulx`, so SC-6's instrument target follows. (2) Roadmap M1 RNG amendment (exact xoshiro128** port; seed 0 = native entropy carve-out, commit `dc26fc1`) and M3 save-format decision (glulx-compatible, reference serial.c format, commit `3ef04a7`) land outside this spec's folder-setup scope — no criterion change. (3) Dependencies and observed state reconciled: siblings #6/#7/#8/#10 landed; provisioning still never run. Scope unchanged: stand up the M0 work folder (provisioning, wiring smoke, oracle, harness entry).

## Not Included

- Roadmap M0's VM work (`GlulxeVM.load_story()` header parsing) — plugin-side, submodule repo, out of the parent's folder setup.
- M0's exit gate (memory-map dump diff vs `glulxdump`) — acceptance work, not folder setup.
- The defect corrections in siblings #6 (forbidden `--recursive` doc form), #7 (stale `../inform7-godot` story path), #8 (missing `.gitignore` entries) — their own specs; this spec depends on #8 only.
- Plugin-side changes of any kind (submodule content stays untouched).
- Roadmap M1+ work — this spec stands up the work folder for M0; the milestones that follow have their own roadmap items and gates.

## Requirements

- R-1: The engine tooling SHALL be provisioned by `scripts/provision-godot.sh` (idempotent): the vendored Godot 4.8-stable binary at `.godotengine/` (reports `4.8.stable` via `--version`), the gdmcp CLI v1.0.8 at `.tools/gdmcp/bin/gdmcp`, and the godot_mcp plugin v1.0.8 at `dev/addons/godot_mcp/`.
- R-2: The glulxe_gd addon SHALL be enabled in `dev/project.godot` (`editor_plugins` includes `res://addons/glulxe_gd/plugin.cfg`) and the project SHALL import headlessly with the addon present (`scripts/godot.sh --headless --import` exits 0 without missing-dependency errors).
- R-3: The dev scene SHALL carry roadmap M0's minimal wiring — `GlkShim` bound to the UI nodes (TextBox/Status/Input) — and a headless run SHALL demonstrate it at runtime: the smoke controller SHALL mirror its transcript lines to stdout (`print`), so the headless capture witnesses the wiring.
- R-4: The story build pipeline SHALL work: `scripts/build_story.sh "dev/test/games/disenchantment-bay/Disenchantment Bay.i7" disenchantment-bay` exits 0 and produces `dev/builds/disenchantment-bay.ulx` at the expected path (docker fallback path).
- R-5: The headless smoke run SHALL show the complete boot chain: addon classes loaded AND story file present with a nonzero byte count.
- R-6: The reference acceptance oracle SHALL build via `scripts/build_reference.sh`, producing an executable `.tools/ref-terp/bin/glulxe`.
- R-7: The editor/MCP authoring route SHALL smoke-test: the MCP service SHALL be reachable at `http://127.0.0.1:9080` (fresh-launch: the launcher's own reachable line; adoption: the launcher's own curl probe run directly), and the editor instance SHALL be stopped afterward — or handed off, when another active session owns the adopted instance (session-resource rule — never left idle).
- R-8: The harness entry SHALL respond through `scripts/run_tests.sh` (the deliberate roadmap-M0 `quit(2)` stub path executes).
- R-9 (SHALL NOT): Provisioned/pinned artifacts (`.godotengine/`, `.tools/`, `.godot-home/`, `dev/builds/`, `dev/addons/godot_mcp/`) SHALL NOT appear in the parent's `git status` output after setup — the never-commit boundary holds.
- R-10 (preservation): The tri-point version pin SHALL remain intact: engine binary 4.8-stable ↔ `dev/project.godot` `config/features` `"4.8"` ↔ `docs/godotengine-directory.md` pin record agree.
- R-11 (SHALL NOT): No Godot project/scene/config edit in this work SHALL bypass the gdmcp authoring route once the project is provisioned; the pre-provision bootstrap exception is the only hand-edit window (decidable fact: whether `.godotengine/Godot_v4.8-stable_linux.x86_64` exists at edit time).
- R-12 (preservation): The plugin submodule SHALL remain at its recorded pointer with a clean working tree throughout and after the setup — clean in the tracked-content sense: untracked entries are limited to the sanctioned `.issues/` issue-store mount and Godot 4.8's engine-generated `.uid` script artifacts (the engine writes `.uid` files for every scanned `.gd`; the parent project's scans land them in the mounted plugin tree — they are engine artifacts, not plugin content, and are never committed, ignored, or deleted by this work), and no tracked file or pointer debt is dirty (this work touches parent surfaces only). [Amended 2026-12-29, mid-implementation re-evaluation: the original "clean working tree" wording predated the submodule `.issues/` store's existence (initialized 2026-12-28/29 by the deck's issue-store workspace maintenance), which makes the absolute-empty `git status --porcelain` instrument unsatisfiable; the track-vs-untracked distinction preserves the requirement's own intent — no plugin content touched. Second amendment same date: the parent project's headless import/editor runs generate `.uid` artifacts inside the submodule tree (observed 2026-12-29: seven `.uid` files under `dev/addons/glulxe_gd/addons/glulxe_gd/` and one under `test/harness/`); Godot 4.8 does this for any scanned script tree and offers no parent-side suppression short of hiding the plugin from the project entirely.]
- R-13 (SHALL NOT): No success-criterion instrument in this work SHALL byte-verify compiler output (magic bytes, checksums, or content equality of story-build artifacts); verification SHALL observe the documented pipeline's own outcomes (exit codes, existence, runtime-reported facts).

## Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | The provisioner completes and all three tooling artifacts report their pinned versions | behavioral | run `scripts/provision-godot.sh`; then run each artifact's own version probe (engine `--version` = 4.8.stable; `gdmcp --version` = 1.0.8; plugin `plugin.cfg` version 1.0.8) and compare to the pins |
| SC-2 | `dev/project.godot` `editor_plugins` contains `res://addons/glulxe_gd/plugin.cfg` | structural | read-back of the `enabled` line |
| SC-3 | Headless import of the dev project succeeds with the addon mounted | behavioral | run `scripts/godot.sh --headless --import`; exit code 0 and no error lines |
| SC-4 | Headless run prints `addon classes loaded (GlulxeVM, GlkShim)` | behavioral | run the dev project headless; capture stdout (the controller mirrors its transcript there per R-3); assert the exact line |
| SC-5 | The documented story-build command works in this folder | behavioral | run `scripts/build_story.sh "dev/test/games/disenchantment-bay/Disenchantment Bay.i7" disenchantment-bay`; assert exit 0 and `dev/builds/disenchantment-bay.ulx` exists |
| SC-6 | Smoke run prints `story file present: res://builds/disenchantment-bay.ulx (N bytes)` with N > 0 | behavioral | headless run; capture stdout (mirrored per R-3); match the line and parse N |
| SC-7 | Reference oracle builds and is executable | behavioral | run `scripts/build_reference.sh`; `test -x .tools/ref-terp/bin/glulxe` |
| SC-8 | The verified editor does not outlive the smoke (R-7's lifecycle clause holds) | behavioral | after the reachability check: on the stop branch, stop the verified instance and assert `pgrep -f -- '--path <project-dir>'` is empty; on the handoff branch (another active session owns the adopted instance), assert the run report records the handoff |
| SC-15 | The MCP service is reachable at :9080 | behavioral | run `./launch.sh --editor-only` in the background; capture its output. Fresh-launch path: assert the `MCP service reachable` line appears. Adoption path (the `adopting, not duplicating` line): run the launcher's own probe directly (`curl -s -o /dev/null --max-time 1 http://127.0.0.1:9080`) and assert it succeeds |
| SC-9 | Harness entry executes the M0 stub path | behavioral | run `scripts/run_tests.sh`; capture the deliberate `quit(2)` exit and stub message |
| SC-10 | No provisioned-artifact path appears in parent `git status` | structural | run `git status --porcelain`; assert no entry begins with `.godotengine/`, `.tools/`, `.godot-home/`, `dev/builds/`, or `dev/addons/godot_mcp/` |
| SC-11 | Tri-point pin surfaces agree | structural | read the three surfaces (engine binary version probe, `config/features`, docs pin record) and assert all state 4.8 / 4.8-stable |
| SC-12 | Submodule stays at recorded pointer, tree clean (tracked content) | structural | `git submodule status` = recorded pointer; `git -C dev/addons/glulxe_gd status --porcelain` shows no entry outside the sanctioned `.issues/` mount and Godot-4.8-generated `.uid` artifacts (the `?? .issues/` and `?? … .uid` lines are expected and allowed) |
| SC-13 | Every Godot-file edit in this work carries a provenance note naming the provisioned-state fact and the route used; if no edit was needed, the record states none-made | structural | read the work's edit record (commit/provenance note) and verify each entry names fact + route |
| SC-14 | No instrument in this spec's SC set byte-verifies compiler output | structural | read-back of the SC set; assert no instrument checks story-build artifact bytes (magic, checksums, or content equality) |

## Dependencies

| Reference | Relationship | Status |
|---|---|---|
| `dev/addons/glulxe_gd` submodule (inform7-godot) mounted, full tree, at pointer `890b319` | story-source provenance (sample content now parent-side), plugin classes for the wiring | satisfied (verified 2026-12-29; parent-side pointer-bump commit for `890b319` still pending — recorded in the re-evaluation report) |
| inform7-godot-dev#13 (plugin-path/mount defect → converted to governing spec 2026-12-29) | blocker-resolver: its SC-3/4/5 unblock this spec's SC-3/4/6; it lands first (owns the mount convention + docs), this branch then rebases and resumes the boot-chain criteria; pointer SHA `890b319` and its tag carry over | pending — spec awaiting developer approval |
| docker (`/usr/bin/docker`) | story-build fallback (no `inform7` CLI on this machine) | satisfied (verified 2026-12-28) |
| inform7-godot-dev#10 (adopted-sample route) | supersedes this spec's original R-4 story-source provision (the removed submodule cloak sample); delivers the corrected documented build command and landing record | satisfied — landed 2026-12-29 (commit `dd1fd0a`, PR #12) |
| inform7-godot-dev#8 (`.gitignore` entries) | lands before R-1's provisioning so the provisioned engine tree is ignored from first provisioning | satisfied — landed 2026-12-29 (commit `00bafcd`) |
| inform7-godot-dev#6 (recursive-form fix) | shared-surface sibling (README/repo-setup); no ordering constraint | satisfied — landed 2026-12-29 (commit `e396e72`, PR #9) |
| inform7-godot-dev#7 (stale-path fix) | shares the story-build command surface with R-4; also touched `dev/scripts/dev_player.gd` (story-path line) while this spec's R-3 mirror touches `_print` — landing resolved both; no ordering constraint | satisfied — landed 2026-12-29 (commit `2426e12`, PR #11) |
| Network reachability (engine/CLI/plugin downloads, docker image pull) | provisioning and story build fetch artifacts | pending (runtime fact, checked at execution) |
| godot skill (deck) | headless run/import command shapes | satisfied (loaded 2026-12-28) |

## Traceability

| Requirement | Verified by |
|---|---|
| R-1 | SC-1 |
| R-2 | SC-2, SC-3 |
| R-3 | SC-4 |
| R-4 | SC-5 |
| R-5 | SC-6 |
| R-6 | SC-7 |
| R-7 | SC-8, SC-15 |
| R-8 | SC-9 |
| R-9 | SC-10 |
| R-10 | SC-11 |
| R-11 | SC-13 |
| R-12 | SC-12 |
| R-13 | SC-14 |

## Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Roadmap M0 bullet 1 (parent dev project, scene wiring, addon enabled) | doc | `dev/addons/glulxe_gd/docs/roadmap/README.md` | read 2026-12-28 |
| Parent AGENTS.md (provisioner-first, gdmcp-primary, harness entries, session-resource, boundaries) | doc | `AGENTS.md` | read 2026-12-28 |
| Setup sequence steps 3–6 + failure map | doc | `docs/repo-setup.md` | read 2026-12-28 |
| Smoke transcript strings ("addon classes loaded", "story file present") | code | `dev/scripts/dev_player.gd` | read 2026-12-28 |
| Editor plugins + engine feature pin | config | `dev/project.godot` | read 2026-12-28 |
| Provisioner/CLI/plugin pins and atomic mechanics | code | `scripts/provision-godot.sh` | read 2026-12-28 |
| Headless wrapper shape | code | `scripts/godot.sh` | read 2026-12-28 |
| Story build script (docker fallback) | code | `scripts/build_story.sh` | read 2026-12-28 |
| Reference build script | code | `scripts/build_reference.sh` | read 2026-12-28 |
| Harness entry (M0 `quit(2)` stub) | code | `scripts/run_tests.sh` | read 2026-12-28 |
| MCP reachable string, adoption path, curl probe + editor lifecycle | code | `launch.sh` (lines 48–53 adoption, 74–82 probe loop + reachable line) | read 2026-12-28 |
| Tri-point rule + lifecycle SOP | doc | `docs/godotengine-directory.md` | read 2026-12-28 |

## Cost Frame

- SC-1: one ~140 MB download + plugin clone (minutes, one-time); skipping leaves every other criterion unexecutable.
- SC-2: read-back, near-zero; skipping leaves the enabled-state unpinned against any project.godot edit the setup makes.
- SC-3/SC-4/SC-6: headless runs cost seconds each; skipping leaves the M0 chain unverified — the folder's fitness is asserted, not demonstrated.
- SC-5: docker image pull on first run (network); skipping leaves the smoke chain incomplete.
- SC-7: one upstream clone + make (network, minutes, one-time); skipping leaves the acceptance oracle missing — every roadmap gate depends on it.
- SC-8: the stop (or handoff record) is a kill + pgrep, near-zero; skipping it leaves an idle editor — the lifecycle SOP the repo mandates.
- SC-15: one editor boot (~30–45 s, fresh path; the adoption path substitutes a direct curl probe); skipping it leaves the mandated authoring route unverified ahead of the first real gdmcp edit.
- SC-9: seconds; skipping leaves the harness entry unproven.
- SC-10/SC-11/SC-12: read-only checks, near-zero; skipping leaves boundary and pin regressions undetected.
- SC-13: record read-back, near-zero; skipping leaves authoring-mandate compliance unverifiable.
- SC-14: read-back, near-zero; skipping leaves the developer's byte-verification prohibition unguarded in the instrument set.

## Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| Provisioner re-run after success | no-change path prints "present at …" (idempotent) | none needed — idempotency is the design |
| Engine/CLI/plugin present but wrong version | provisioner restores the pinned version (atomic replace) | none needed |
| Provision download fails (network/sha256) | script exits nonzero naming the URL and the manual step; sha256 mismatch refuses install | report-with-evidence; re-run when network restored (never override the sha256) |
| Docker image pull fails or docker absent | `build_story.sh` exits with the install-`inform7` hint | per `docs/repo-setup.md` failure map: install the inform7 CLI |
| Editor not reachable on :9080 within ~45 s | launcher prints the not-reachable warning | failure map: editor still importing — wait/recheck; never leave the instance idle |
| `launch.sh` finds an already-running editor | adopts it (idempotent); the reachable-line assertion is replaced by a direct curl probe of :9080 (the launcher's own check, `launch.sh` line 78) | stop the adopted editor after verification — unless another active session owns it, then record the handoff in the run report |
| Submodule working tree dirty during setup | parent-side runs unaffected; plugin changes commit inside the submodule first | never edit plugin content from the parent side |
| `dev/builds/` missing at build time | script `mkdir -p` creates it | none needed |
| Godot-file wiring correction turns out to be needed post-provision | the edit routes through launch → gdmcp (R-11) | none — the mandate decides the route |

## Completion gate

Every success criterion SC-1 … SC-15 passes before this deliverable is complete; partial setup is not permitted.

🤖 Co-authored with AI: build/plan agent (deepseek-v4-pro)
