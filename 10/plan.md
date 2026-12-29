# Plan — Adopt a known-good sample story and land the build route (inform7-godot-dev#10)

## Goal

Implement spec #10: adopt the officially distributed sample story **Disenchantment Bay** (upstream: `ganelson/inform` `resources/Sample Projects/`, the Inform compiler's own distribution — verified compiling exit 0 under the community image's 6M62 build and verified playable to its win state under the repo's reference interpreter on 2026-12-29), land it in `dev/test/games/disenchantment-bay/` with its landing-record README, extend `scripts/build_story.sh` staging minimally so the documented command builds the adopted sample (cover-art materials staging), update `docs/repo-setup.md` and `AGENTS.md`'s harness statement to the landed route, capture the submodule pointer at the merged sibling removal commit (`inform7-godot` `f3f872e`, sibling #1/PR #2 merged), and pass SC-1..SC-5. Artifact surfaces: `dev/test/games/disenchantment-bay/`, `scripts/build_story.sh`, `docs/repo-setup.md`, `AGENTS.md`, the submodule pointer (+ landing-record README).

## Execution surface

- Repo: parent `inform7-godot-dev`; branch `feature/10-adopt-known-good-sample` (base/verified trunk tip `3908b07`; pointer-capture commit `76dde78`; hash-permanence tag `inform7-godot-dev/10-glulxe_gd` already pushed and verified — items below reuse it; no pointer-only commit reaches the review surface, the PR squashes capture + route into one commit).
- Environment facts the instruments depend on: docker image `alanbchristie/inform-compiler:latest` (present locally; `ni` self-reports 6M62); reference interpreter at `.tools/ref-terp/bin/glulxe` (provisioned 2026-12-29, verified runs a produced `.ulx`); no local `inform7` CLI (docker fallback route governs).
- Spec ordering: sibling #1's removal commit is already merged — R-5's precondition holds, so the route commit in item I-1 carries the pointer bump riding real parent changes.
- Boundary exclusions: no submodule content change (ground: spec R-2/SC-3 route-commit scope); no new build entry point outside `scripts/build_story.sh` (ground: spec R-2); no vintage/pinned toolchain anywhere (ground: spec R-2); no changes to `run_tests.sh`'s turn-diff machinery or roadmap phases (ground: out of spec scope); no fix to `scripts/build_reference.sh` itself (ground: spec Not-Included — provisioning "unaffected"; the defect is reported as evidence, its remediation routes elsewhere); `.issues/` stores and `.opencode/` deck never receive route changes (ground: R-4 sweep population excludes them).

## Items

**I-1 (SC-1) — Adopted sample tree + build route**
- **Deliverable:** verbatim upstream files at `dev/test/games/disenchantment-bay/` (`Disenchantment Bay.i7`, `Cover.png` — fetched from the upstream raw URLs, no edits); minimal extension of `scripts/build_story.sh` so a `Cover.png` sibling of the source stages as `/story.materials` in the docker fallback (upstream `Release along with cover art.` line kept verbatim — removing it would hand-modify the source); the submodule pointer at `f3f872e` riding this commit (already captured at branch level; squashed here).
- **RED:** `scripts/build_story.sh dev/test/games/disenchantment-bay/Disenchantment Bay.i7 disenchantment-bay` fails before the change — the sample does not exist in the tree; after adoption but without the materials staging, the compile fails on the cover-art release line (verified 2026-12-29: build fails without `Cover.png` staged).
- **GREEN:** files land; `build_story.sh` stages an optional materials dir next to `Source/story.ni` when `Cover.png` exists beside the source (docker path: second `-v` mount `/story.materials`); local-CLI path passes the materials through the project layout the upstream CLI expects.
- **Tier marks:** no authored tests; instrument class = executed build run (recorded output).
- **Instrument:** run the documented command; assert exit 0 and `dev/builds/disenchantment-bay.ulx` exists (SC-1).
- **Guard:** the existing cloak-path build invocation must not regress — but no other caller exists post-removal; guard = the same command still works for any plain story without a `Cover.png` sibling (run one regression build of the adopted sample variant without cover staging by verifying the script's no-materials branch compiles a materials-free story — use the research's verified `Onyx.i7` as a disposable fixture outside the repo, then delete the fixture; recorded preservation exclusion: Onyx is documentation-only, never committed).

**I-2 (SC-2) — Landing record + transcript sanity**
- **Deliverable:** `dev/test/games/disenchantment-bay/README.md` stating (a) upstream source URL and provenance, (b) the Inform generation it compiles with (6M62 class, docker image), (c) the acceptance move script the transcript instrument uses, (d) the game's terminal shape (win text `Success is yours!` + `*** The End ***`; maximum score 5; scoring via `Use scoring; The maximum score is 5` — loss shape stated per the game's own conditions as verified at implementation). The move script is derived empirically at implementation (reference walkthrough from the game's distribution, verified against the real build before being written into the record) — game text itself is never edited.
- **RED:** no landing record exists — the pattern-sweep/doc state cannot bind SC-2's instrument to a move script (absence check).
- **GREEN:** README lands with all four provisions stated; the stated script reproduces the win terminal on the built `.ulx` under `.tools/ref-terp/bin/glulxe` with no interpreter errors.
- **Tier marks:** no authored tests; instrument class = executed transcript run (recorded output).
- **Instrument:** execute the recorded move script against `.tools/ref-terp/bin/glulxe` on `dev/builds/disenchantment-bay.ulx`; assert the recorded terminal shape and zero interpreter errors (SC-2).
- **Guard:** the compiled `.ulx` never changes between I-1 and I-2 (assert by rebuild hash or reuse the I-1 build product — reuse, recorded).

**I-3 (SC-3) — Route-commit boundary read**
- **Deliverable:** the route commit (I-1's commit) scoped to exactly: submodule pointer bump + `dev/test/games/disenchantment-bay/` + `scripts/build_story.sh`.
- **RED:** no route commit exists before I-1's commit (absence).
- **GREEN:** nothing changes in code — this item is the boundary read confirming the spec's scope discipline on the committed state; the pointer resolves to `f3f872e` via `git submodule status` and the submodule's `test/games/cloak_of_darkness/` is absent post-removal-merge.
- **Tier marks:** no authored tests; instrument class = fact check.
- **Instrument:** `git submodule status dev/addons/glulxe_gd` (resolves `f3f872e`-state, `+`/`-` absent); `test "!" -d dev/addons/glulxe_gd/test/games/cloak_of_darkness`; `git show --stat <route-commit>` lists only the enumerated surfaces; docker route in the script remains the unpinned `alanbchristie/inform-compiler` tag (SC-3).
- **Guard:** no parent file outside the enumerated surfaces is touched — verified by the same `git show --stat`.

**I-4 (SC-4) — Docs + pattern sweep**
- **Deliverable:** `docs/repo-setup.md` and `AGENTS.md`'s harness section state the current-compiler route and the adopted sample's canonical command; the R-4 sweep population (`README.md`, `AGENTS.md`, `docs/**`, guidance text of `scripts/*.sh`, `dev/` bootstrap sources) carries zero occurrences of `{cloak_of_darkness, byte-verbatim, verbatim source, 6G60}`.
- **RED:** current docs name the cloak-of-darkness path (sweep finds ≥1 occurrence pre-change — verified: AGENTS.md harness section and docs name cloak paths).
- **GREEN:** doc edits as stated; sweep passes.
- **Tier marks:** no authored tests; instrument class = fact check (bounded sweep).
- **Instrument:** grep the enumerated population for the four patterns (case-sensitive literal), assert zero; read-back the two docs naming route + command (SC-4).
- **Guard:** the sweep population excludes `.issues/` and `.opencode/` (spec R-4) — the exclusion is asserted by the instrument's path list.

**I-5 (SC-5) — Landing-record read-back**
- **Deliverable:** none in code — the read-back instrument over I-2's README (runs after I-4 to also see the docs state).
- **RED:** covered by I-2's absence RED.
- **GREEN:** the README states provenance, Inform generation, move script, terminal shape; the stated source is an upstream-maintained current-Inform-compatible source (the Inform distribution itself).
- **Tier marks:** no authored tests; instrument class = fact check.
- **Instrument:** read-back of the README's four provisions against this item's list; the stated upstream URL resolves (fetch or the recorded 2026-12-29 verification) (SC-5).
- **Guard:** the README's stated move script is the same one I-2 executed — identity asserted by re-reading the record against the recorded transcript.

## Dependency order

I-1 → I-2 → I-3 → I-4 → I-5. I-1 lands the adoption and route (its commit is every later read's precondition); I-2 needs the built `.ulx` and adds the landing record its instruments anchor; I-3 reads the committed state I-1 produced; I-4's sweep must run after every surface that mentions the game is final (README from I-2, docs edits in I-4 itself); I-5 reads back the record final in I-2 plus the doc state I-4 set. No cycles.

## Deferrals

- `scripts/build_reference.sh` repair: deferred outside this plan — spec Not-Included marks provisioning "unaffected"; the 2026-12-29 evidenced failure routes to a future developer-directed ticket (the reference interpreter was provisioned manually to the script's documented install target, so no instrument here depends on the broken script).
- No other deferred decisions: the adopted sample, layout, staging approach, and doc content are the spec's design decisions, settled by the spec and the 2026-12-29 upstream verification.

## Traceability

| Item | SC(s) |
|---|---|
| I-1 | SC-1, SC-3 (pointer bump rides route commit) |
| I-2 | SC-2, SC-5 (produces the record I-5 reads back) |
| I-3 | SC-3 |
| I-4 | SC-4 |
| I-5 | SC-5 |

## Verification summary

All verification is instrument-executed at cycle time (recorded outputs, no authored tests — structural SCs are fact checks, behavioral SCs are executed build/transcript runs). Tiers: none beyond the two behavioral instruments (SC-1 build run; SC-2 transcript run) — no heavy-tier machinery exists in this change's population; both run at cycle time, not PR-check time (no CI exists in this repo). Unobserved failure modes and their routes: (1) upstream files silently diverging from upstream — caught by the I-5 provenance read-back and reviewer judgment at the verify dispatch; (2) move-script fragility against interpreter version drift — caught by SC-2's executed run at cycle time and at any future acceptance run; (3) docs drift between route and docs — caught by I-4's read-back plus the verify dispatch's fresh-context judgment; (4) build_story.sh's no-materials branch regressing plain-story builds — caught by I-1's guard run.
