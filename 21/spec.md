# Spec — Godot deck-alignment remediation (root repo)

## 1. Intent and Executive Summary

**Problem Statement:** The root repository's Godot-facing guidance predates the agent deck's Godot 4.8+ revision. Verified defects, current as of 2027-01-02: (1) `AGENTS.md` and `docs/godotengine-directory.md` restate the gdmcp rule without the operational ground that justifies it locally, and `AGENTS.md` carries no specialist-routing line; (2) `AGENTS.md` and `docs/repo-setup.md` carry a superseded local-path submodule passage (`.gitmodules` now records the hosted URL); (3) `AGENTS.md` cites the deck checkout path as the instruction floor; (4) `.gitignore` line 8 excludes `*.import` with no recorded basis while `dev/test/games/disenchantment-bay/Cover.png.import` exists on disk beside the tracked `Cover.png`; (5) the two docs state different bootstrap-exception sets (a pair versus a trio); (6) `docs/engine-reference/VERSION.md` keys agent re-verification to a "4.5+" threshold that predates the 4.8-stable pin; (7) `docs/repo-setup.md`'s boundaries section restates the injected "no project files by design" rationale.

**Root Cause / Motivation:** The deck's Godot surfaces (specialist-agent routing, tooling edit doctrine, VCS doctrine, version-currency discipline) were revised upstream after this repo's guidance was authored; the repo's guidance drifted, and one ignore entry rests on no recorded grounds. The repo follows the deck's mandates where they exist, keeps its per-root facts, and records its operational grounds where it deliberately diverges.

**Approach Chosen:** Revise the five named files in place: keep the blanket gdmcp-primary rule and record its operational ground (the gdmcp edit path provides immediate compile feedback; hand-edits leave the co-resident editor operating on stale buffers); add the specialist-routing line; drop the superseded local-path passages; scrub deck checkout path citations to name-based references; remove the `*.import` ignore entry and commit the sidecar with its source; make the bootstrap-exception sets identical; reframe the re-verification threshold to the 4.8-stable pin; restate the plugin-side boundary in consumer-safety terms. Deck surfaces are named, never linked, never path-cited.

**Alternatives Considered & Why Discarded:** (a) Narrow the gdmcp rule to match the deck's script-file carve-out — discarded: the developer's observed failure (2027-01-02) shows the blanket rule is the correct local behavior; the divergence is recorded and the deck clarification is requested upstream (Dependencies). (b) Convert the repo's Godot docs to pointer-only — discarded: the deck's own pointing convention mandates per-root Godot facts live in the consuming repo's own files. (c) Keep the `*.import` exclusion with recorded grounds — discarded: the developer confirmed no grounds exist and the official exclusion list does not name it.

**Key Design Decisions:** (1) blanket gdmcp-primary retained with its operational ground recorded in the same passage; (2) the specialist agent is named, deck doctrine never restated; (3) no deck links or deck path citations appear anywhere in the repo's documentation — the setup runbook is the sole carve-out (separate spec); (4) the upstream deck clarification is referenced by qualified issue number only, in this store artifact.

**User Intent / Original Prompt** (verbatim developer statements, 2027-01-02, session record):
- "the repo needs to be reviewed for older material that now needs to be revised or removed"
- "follow the deck mandates" / "deck takes precedence"
- "the submodule must *NOT* be kept in a state that breaks other consumers of the submodule"
- "especially when the project is recloned elsewhere and the submodule is reimported"
- "at no point should you link to the deck directly in any documentation - this adds a dependency on a non-tracked sub-repo"
- "all other changes to the project must not inject false dependencies on the .opencode deck"
- "the agent invariable munges .gd; .bdshader, and .cs texts as they aren't properly checked via the agent after authoring, the editor also starts prompting about needing to reload files in its buffers and starts operating with stale state, but the gdmcp tooling provides immediate compile feedback"
- "is that in the excludes list? (official set)" — answered: the official exclusion list is `.godot/` and `*.translation` only
- "the design intent the agent injected is false" / "why in the fuck do you keep insisiting on references this fictional top level files magically appear in submodule narrative?" — the injected "no project files by design" rationale and any appearance claim are expunged

## 2. Not Included

- Plugin-repo files (`dev/addons/glulxe_gd/**`) — separate spec `michael-conrad/inform7-godot#44` (sibling).
- The setup runbook and its AGENTS.md pointer — separate spec `inform7-godot-dev#22` (sibling).
- Deck revisions themselves — filed upstream as follow-up specs `michael-conrad/.opencode#2940` and `michael-conrad/.opencode#2941`.
- The uncommitted `dev/project.godot` working-tree rewrite — pre-existing state, surfaced to the developer only, not remediated here.
- Provisioning scripts and provisioned artifacts — untouched.
- `docs/repo-setup.md` step 2b's deck-checkout content — owned by the runbook spec's pointer collapse, not by this spec.

## 3. Requirements

- **R-1** `AGENTS.md` SHALL keep the blanket gdmcp-primary rule — every Godot file edit routes through `launch.sh` → gdmcp, including script files — and SHALL record the rule's operational ground in the same passage: the gdmcp edit path provides immediate compile feedback, and hand-edits leave the co-resident editor operating on stale buffers.
- **R-2** `AGENTS.md` SHALL NOT narrow the gdmcp rule to permit script hand-edits, and SHALL NOT add any deck link or deck path citation while recording the ground.
- **R-3** `AGENTS.md` SHALL name the godot-specialist agent as the dispatcher for Godot work, without restating deck doctrine.
- **R-4** The superseded local-path submodule passage SHALL be removed from `AGENTS.md`; the recorded submodule URL is the hosted one, and the "repoint once" instruction is obsolete.
- **R-5** Every deck checkout path citation in `AGENTS.md` SHALL be replaced by a name-based reference: the deck-passage sentences (its non-tracked, read-only, pull-updated nature), the instruction-floor sentence, the OpenCode-config sentence, and the boundaries line. The operational deck-update mechanics SHALL live only in the setup runbook (sibling spec `inform7-godot-dev#22`); no deck checkout path SHALL remain in `AGENTS.md`.
- **R-6** The root `.gitignore` SHALL NOT contain a `*.import` entry; the engine-generated sidecar `dev/test/games/disenchantment-bay/Cover.png.import` SHALL be committed alongside its source `Cover.png` in the same commit. Every other `.gitignore` entry SHALL remain unchanged, and the `.import` sidecars inside the already-gitignored `dev/addons/godot_mcp/` tree SHALL remain ignored via that directory's own entry, not via the removed line.
- **R-7** `docs/godotengine-directory.md` SHALL state the same bootstrap-exception set `AGENTS.md` states (the hand-authored bootstrap files), and SHALL keep the blanket gdmcp rule with the operational ground recorded.
- **R-8** `docs/repo-setup.md` SHALL drop the first-time-add local-path note as superseded, and SHALL restate the plugin-side boundary in consumer-safety terms: the submodule's tree must remain in a state that never breaks its other consumers when the parent project is re-cloned and the submodule re-imported. It SHALL NOT carry the injected "no project files by design" rationale or any file-appearance claim.
- **R-9** `docs/engine-reference/VERSION.md` SHALL reframe the agent re-verification threshold to the 4.8-stable pin — re-verify when engine evidence names a version newer than 4.8 — and SHALL NOT carry the "4.5+" marker.
- **R-10** (preservation) The non-remediated content of the five named files SHALL remain unchanged: the tri-point pin values (4.8-stable across binary filename, `dev/project.godot` `config/features`, and `docs/godotengine-directory.md`), the launch/provision/harness sections, and `docs/repo-setup.md`'s steps other than the named passages.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | `AGENTS.md` and `docs/godotengine-directory.md` each carry the blanket gdmcp rule with the operational-ground sentence | structural | `grep` finds the rule passage and the ground phrases (compile feedback; stale buffers) in both files |
| SC-2 | `AGENTS.md` names godot-specialist as the Godot-work dispatcher | structural | `grep` finds a godot-specialist routing line in `AGENTS.md` |
| SC-3 | No script-carve-out wording appears in `AGENTS.md` | structural | `grep` finds no "agent-editable" / carve-out phrasing in `AGENTS.md` |
| SC-4 | The local-path passage is absent from `AGENTS.md` and `docs/repo-setup.md` | structural | `grep '/home/muksihs/git/inform7-godot'` returns zero matches in both files |
| SC-5 | No deck checkout path citation or deck link remains in `AGENTS.md`, `docs/godotengine-directory.md`, and `docs/engine-reference/VERSION.md` | structural | `grep '\.opencode'` (the bare token — it matches every citation form: the checkout path, the pull-command form, the config path, and the hosted URL) returns zero matches across those three files; `docs/repo-setup.md`'s step 2b is owned by the runbook spec's pointer collapse, and the root `.gitignore`'s `/.opencode/` line is the sanctioned ignore entry, not a citation — neither is in this instrument's scope |
| SC-6 | The `.gitignore` carries no `*.import` entry and no other entry changed | structural | `grep -n '\.import'` returns zero matches in `.gitignore`; `git diff` over `.gitignore` shows only the `*.import` line removed |
| SC-7 | `Cover.png.import` is tracked with its source; the godot_mcp sidecars stay ignored by the plugin-directory rule | structural | `git ls-files dev/test/games/disenchantment-bay/` lists both `Cover.png` and `Cover.png.import`; `git check-ignore -v dev/addons/godot_mcp/icon.svg.import` names the `dev/addons/godot_mcp/` entry, not the removed line |
| SC-8 | Both docs state the same bootstrap-exception set | structural | `grep` over `AGENTS.md` and `docs/godotengine-directory.md` shows the same file names in both exception statements |
| SC-9 | `docs/repo-setup.md`'s boundaries section states consumer-safety, not the injected rationale | structural | `grep 'No Godot project files'` returns zero matches in `docs/repo-setup.md`; `grep` finds the consumer-safety phrasing (re-clone / re-import / consumers) in the boundaries section |
| SC-10 | `VERSION.md` carries the 4.8-keyed re-verification wording and no "4.5+" marker | structural | `grep` finds the 4.8-keyed wording; `grep '4\.5'` returns zero matches |
| SC-11 | The tri-point pin values are unchanged (4.8-stable everywhere) | structural | `grep '4\.8'` across the binary-name doc, `dev/project.godot` `config/features`, and `docs/godotengine-directory.md` shows 4.8 consistent |
| SC-12 | No file-appearance claim appears in the remediated docs | structural | `grep -i 'generat.*project\|writes.*project\|appear'` returns zero matches across `AGENTS.md`, `docs/godotengine-directory.md`, and `docs/repo-setup.md` |
| SC-13 | The five files' diffs are limited to the named passages | structural | `git diff` across `AGENTS.md` (gdmcp-rule passage, routing line, the four deck-citation passages — deck passage, instruction-floor sentence, OpenCode-config sentence, boundaries line — and the local-path passage), `.gitignore` (the `*.import` line only), `docs/godotengine-directory.md` (gdmcp-rule and bootstrap passages), `docs/repo-setup.md` (first-time-add note, boundaries line), `VERSION.md` (the threshold sentence) shows hunks only inside those passages |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| `michael-conrad/.opencode#2941` (edit-doctrine clarification) | The recorded divergence cites this filing; the repo-side wording proceeds regardless | pending |
| `inform7-godot-dev#22` (setup runbook spec) | Both specs edit `AGENTS.md`; hunks are coordinated at plan time | pending |
| `michael-conrad/inform7-godot#44` (plugin remediation spec) | Sibling remediation; no shared files | pending |

## 6. Traceability

| Requirement | Success criteria |
|---|---|
| R-1 | SC-1 |
| R-2 | SC-3, SC-5 |
| R-3 | SC-2 |
| R-4 | SC-4 |
| R-5 | SC-5 |
| R-6 | SC-6, SC-7 |
| R-7 | SC-1, SC-8 |
| R-8 | SC-4, SC-9, SC-12, SC-13 |
| R-9 | SC-10 |
| R-10 | SC-6, SC-11, SC-13 |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| `AGENTS.md` (root) | repo file | root | bounded read 2027-01-02 |
| `.gitignore` (root) | repo file | root | bounded read 2027-01-02 |
| `.gitmodules` | repo file | root | bounded read 2027-01-02 — records `url = git@github.com:michael-conrad/inform7-godot.git`, the hosted URL that supersedes the local-path passages |
| Game-directory and sidecar ignore state | repo state | root | bounded checks 2027-01-02 — `ls dev/test/games/disenchantment-bay/`, `git ls-files` (Cover.png tracked, Cover.png.import not), `git check-ignore -v` (Cover.png.import matched by line 8 `*.import`; the four `dev/addons/godot_mcp/` `.import` sidecars matched by the plugin-directory entry, not by line 8) |
| `docs/godotengine-directory.md` | repo file | root | bounded read 2027-01-02 |
| `docs/repo-setup.md` | repo file | root | bounded read 2027-01-02 |
| `docs/engine-reference/VERSION.md` | repo file | root | bounded read 2027-01-02 |
| Godot tooling guideline (deck, edit doctrine) | deck surface, named not linked | deck checkout | bounded read 2027-01-02 |
| godot-specialist agent card (deck, pointing convention) | deck surface, named not linked | deck checkout | bounded read 2027-01-02 |
| git-workflow-commit rule 6 (deck, official exclusion list) | deck surface, named not linked | deck checkout | bounded read 2027-01-02 |
| Developer statements (this spec's User Intent field) | session record | this session | verbatim, 2027-01-02 |

## 8. Cost Frame

- Acting on SC-1..SC-13: seconds of grep/diff/git-state checks per criterion; skipping any of them leaves drift or a mixed VCS state unnoticed — the failure mode this spec exists to end.

## 9. Edge Cases

- Condition: staging the `.import` commit — Expected: only `Cover.png.import` (plus the `.gitignore` hunk) rides the commit; no other currently-ignored file is swept in. Resolution: stage named files only.
- Condition: the `.gitignore` edit — Expected: every other entry remains intact, and the four `.import` sidecars under the already-ignored `dev/addons/godot_mcp/` tree stay ignored by that directory's entry. Resolution: `git check-ignore -v` on both sidecar locations before the commit; edit only the `*.import` line.
- Condition: the operational-ground sentence — Expected: it names the observed behavior (compile feedback, stale buffers) without linking or path-citing the deck. Resolution: wording review against SC-5.
- Condition: bootstrap-exception consistency — Expected: both docs name the identical set after the edit; a mismatch in either direction fails SC-8.

## 10. Completion gate

Every success criterion above passes before this deliverable is complete; partial implementation is not permitted.

🤖 Co-authored with AI: Build/Plan (deepseek-v4-pro)
