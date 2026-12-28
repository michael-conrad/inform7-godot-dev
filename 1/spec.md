# Spec — AGENTS.md: compact verified agent-instruction rewrite

Source: developer directive 2026-12-27 ("Create or update AGENTS.md ... compact instruction file that helps future OpenCode sessions avoid mistakes and ramp up quickly"). Delivered under the work card's short path (scope statement = this spec's origin record).

## Problem

The parent repo's `AGENTS.md` carried content a future session could not use: an unresolvable `test/builds/` artifact rule (no such path; the verified target is `dev/builds/`), no command surface (provisioner, launcher flags, headless wrapper, story/reference/test entries), relational path phrasings that misbind (this session's own path check resolved `docs/roadmap` against the parent root — the real referent is `dev/addons/glulxe_gd/docs/roadmap/`), and missing high-signal facts: the harness's deliberate `quit(2)` stub until roadmap M1, the no-CI state, and the local-path submodule URL gotcha.

## Scope

Rewrite `/AGENTS.md` in place. One file, parent repo. Preserve verified guidance, add verified commands and facts, delete unverifiable claims.

## Requirements

- R-1: Every factual claim in the file SHALL trace to an executable repo source (scripts, project config, harness stub, live OpenCode config), never to prose-only docs where config contradicts.
- R-2: Verified predecessor guidance SHALL be preserved: `.opencode/` read-only/never-commit boundary; gdmcp authoring mandate with the bootstrap-exception trio; tri-point pin rule with re-test duty; editor-as-session-resource lifecycle; never-commit artifact set; plugin-work-committed-in-submodule.
- R-3: Referent-dependent paths SHALL be named explicitly (which repository each relative path resolves against).
- R-4: The file SHALL stay compact and high-signal (short sections, bullets; every line answers "would an agent likely miss this without help?").
- R-5 (must-not): no unverifiable, speculative, or generic-advice content SHALL remain.
- R-6 (unchanged-behavior): no file other than `AGENTS.md` changes in this work.

## Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | Every path referenced in the file exists in the working tree | structural | path-existence loop over all referenced paths (sweep: 15 paths) |
| SC-2 | Every command's shape matches the scripts' actual usage/flags | structural | read-back against `scripts/*.sh` + `launch.sh` |
| SC-3 | All factual claims verified against repo sources | behavioral | one fresh-context reviewer dispatch (verify card), zero findings |
| SC-4 | Compact high-signal form (short sections, bullets, no fluff) | structural | full-file read-back against the writing rules |

## Verification evidence (executed 2026-12-27)

- SC-1: executed loop — 14/15 referenced paths OK; the one MISS was the instrument's own referent error (checked `docs/roadmap` at parent root; record fixed to `dev/addons/glulxe_gd/docs/roadmap/`), re-verified OK.
- SC-2: executed read-back — command shapes confirmed against script sources.
- SC-3: fresh-context reviewer returned `verdict: PASS`, `findings: []` (all five named checks executed once; grounds cite file/source evidence). Reviewer observation recorded: `.godotengine/` lacks a `.gitignore` entry while sibling docs call it "gitignored" — pre-existing state outside this change's surface.
- SC-4: executed read-back — 5 sections, bullets/command blocks, 74 lines.

## Approach

In-place rewrite preserving the predecessor's structure where verified. Claim verification against executable sources before authoring (provisioner, launcher, wrappers, harness stub, roadmap, project.godot, .gitmodules, setup docs, OpenCode config). One fresh-context reviewer for the verify pass; findings empty. Delivered as parent commit `d9c4a79` on `feature/agents-md` (pushed to origin).

## Out of scope

- `docs/*.md` corrections (pre-existing label tension noted above is outside the file).
- Submodule content.
- AGENTS.md re-issues beyond the developer's stated focus.
