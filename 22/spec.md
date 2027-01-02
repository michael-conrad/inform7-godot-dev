# Spec — setup runbook: provisioning the ignored, read-only `.opencode/` deck checkout (OpenCode 2.x+ only)

## 1. Intent and Executive Summary

**Problem Statement:** Fresh checkouts of this parent repo — and of the plugin submodule — lack the ignored, read-only `.opencode/` deck checkout, and no agent-facing surface tells the agent how to provision it. The root repo's `.gitignore` already ignores `/.opencode/`; the submodule's `.gitignore` gains the entry under the sibling plugin-repo spec. The human setup sequence (`docs/repo-setup.md` step 2b) currently carries deck-referencing content — the clone URL and a deck-path check — outside the single surface permitted to reference the deck.

**Root Cause / Motivation:** The deck checkout is a non-tracked sub-repo that a clone never carries; its provisioning instructions were never written for agents, and the existing setup content sits on a surface that must not reference the deck. The developer's ruling: the setup runbook is the special carve-out — the only surface allowed to reference the deck repository, and it does so by its hosted URL.

**Approach Chosen:** Add a dedicated runbook document in the root repo — `docs/agent-runbook.md` — carrying: the fence line ("OpenCode 2.x+ only"); per-repo and per-submodule provisioning steps (clone the deck repository into `.opencode/` by its hosted URL if absent, update by pull if present, never commit or hand-edit); the ignore-entry coverage facts (root line already present; submodule line delivered by the sibling spec); and a name-based pointer at the deck-consumption boundary without restating it. `AGENTS.md` gains a fenced pointer to the runbook; `docs/repo-setup.md` step 2b collapses to the same pointer.

**Alternatives Considered & Why Discarded:** (a) Fold the steps into `AGENTS.md` inline — discarded: the steps are one-shot provisioning mechanics, not standing rules, and the deck's own pointer philosophy keeps instruction floors lean. (b) Keep `docs/repo-setup.md` step 2b as the sole home — discarded: deck-referencing content must live only in the carve-out surface, and the fence would have nothing to fence. (c) Ignore the submodule's `.opencode/` via `.git/info/exclude` — discarded: the exclude file is machine-local and dies on re-clone, which is exactly the scenario the runbook services.

**Key Design Decisions:** (1) the fence text rides both the runbook and the `AGENTS.md` pointer, so non-OpenCode-2.x agents skip the instructions on sight; (2) the deck repository is referenced by its hosted URL only, and only inside the runbook; (3) deck doctrine is named, never restated; (4) the runbook serves humans too — the fence targets agent import, not human reading.

**User Intent / Original Prompt** (verbatim developer statements, 2027-01-02, session record):
- "instructions need to be added to the root repo to add an agent runbook for setting up the ignored .opencode/ read-only folder in the root repo and in submodules should they not already be setup. Said instructions need to indicate they are for opencode 2.x+ only so other agents don't uselessly import them."
- "the runbook references the repo by URL; the runbook is special."
- "the setup runbook is a special carveout"
- "the submodule must *NOT* be kept in a state that breaks other consumers of the submodule"
- "especially when the project is recloned elsewhere and the submodule is reimported"

## 2. Not Included

- The plugin `.gitignore`'s `/.opencode/` entry itself — delivered by the sibling plugin-repo spec `michael-conrad/inform7-godot#44`; this spec verifies coverage only.
- The root `.gitignore` change — already correct (line `/.opencode/` present); no edit required.
- `AGENTS.md`'s deck-checkout passage replacement — the remediation spec removes the path citation; this spec adds the fenced pointer.
- Deck content or deck revisions — the deck repository is referenced, never edited.

## 3. Requirements

- **R-1** A new root-repo document `docs/agent-runbook.md` SHALL exist and SHALL be the only root-repo surface that references the deck repository by its hosted URL (`https://github.com/michael-conrad/.opencode.git`).
- **R-2** The runbook SHALL open with the fence: its instructions apply to OpenCode 2.x+ agents only, so other agents skip them.
- **R-3** The runbook SHALL state the provisioning steps for this repo and for each submodule: if `.opencode/` is absent, clone the deck repository into it on branch `main`; if present, update it by pull; never commit into it and never hand-edit it.
- **R-4** The runbook SHALL state the ignore-entry coverage — the root `.gitignore` line and the submodule `.gitignore` line — and SHALL NOT restate deck doctrine: the read-only/consumption rules are named (the deck-consumption boundary), never reproduced.
- **R-5** `AGENTS.md` SHALL carry a fenced pointer to the runbook stating the OpenCode 2.x+ fence.
- **R-6** `docs/repo-setup.md` step 2b SHALL collapse to the fenced pointer: no deck clone URL and no deck-path check remain outside the runbook.
- **R-7** (negation) No other root-repo documentation SHALL reference the deck repository by URL or by checkout path; the runbook is the sole carve-out.
- **R-8** (preservation) `docs/repo-setup.md`'s steps other than 2b, and the runbook-irrelevant sections of `AGENTS.md`, SHALL remain unchanged.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | `docs/agent-runbook.md` exists and carries the fence line, the hosted clone URL, and the clone-if-absent / pull-if-present steps for root and submodule | structural | `grep` over the file finds the fence phrase, the URL, and both step branches |
| SC-2 | The provisioning steps actually work on a clean tree | behavioral | in a throwaway directory: `git clone https://github.com/michael-conrad/.opencode.git .opencode` then `git -C .opencode status -sb` reports clean on `main` |
| SC-3 | The runbook does not restate deck doctrine | structural | `grep` finds the boundary named only (no copied rule text) |
| SC-4 | `AGENTS.md` carries the fenced pointer | structural | `grep` finds the pointer line with the OpenCode 2.x+ fence in `AGENTS.md` |
| SC-5 | `docs/repo-setup.md` step 2b carries only the pointer | structural | `grep` shows no clone URL and no deck-path check in `docs/repo-setup.md`; the pointer line is present |
| SC-6 | The deck URL and `.opencode/` path citations appear nowhere in root documentation except the runbook | structural | `grep` over `docs/`, `AGENTS.md`, `README.md` for the URL and `\.opencode/` returns matches only inside `docs/agent-runbook.md` |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| `michael-conrad/inform7-godot#44` (plugin remediation spec) | The submodule's `/.opencode/` ignore line must land before the runbook's coverage claim is true | pending |
| `inform7-godot-dev#21` (root remediation spec) | Both specs edit `AGENTS.md`; hunks coordinated at plan time | pending |

## 6. Traceability

| Requirement | Success criteria |
|---|---|
| R-1 | SC-1, SC-6 |
| R-2 | SC-1 |
| R-3 | SC-1, SC-2 |
| R-4 | SC-3 |
| R-5 | SC-4 |
| R-6 | SC-5 |
| R-7 | SC-6 |
| R-8 | SC-5 (preserved steps), covered by the pointer-collapse diff |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| `docs/repo-setup.md` | repo file | root | bounded read 2027-01-02 |
| `.gitignore` (root) | repo file | root | bounded read 2027-01-02 (line 20 `/.opencode/`) |
| `AGENTS.md` (root) | repo file | root | in-context read 2027-01-02 |
| Deck checkout origin (the clone URL) | repo metadata | `.opencode/` git remote | verified 2027-01-02 (`git remote -v`) |
| Deck-consumption boundary (deck, named not linked) | deck surface | deck checkout | bounded read 2027-01-02 |
| Developer statements (this spec's User Intent field) | session record | this session | verbatim, 2027-01-02 |

## 8. Cost Frame

- SC-1..SC-6: grep checks plus one network clone into a throwaway directory (seconds to a minute). Skipping SC-2 leaves the runbook's commands unverified — the exact failure class the runbook exists to prevent on fresh machines.

## 9. Edge Cases

- Condition: `.opencode/` already present — Expected: the runbook's pull branch runs and the checkout updates; no re-clone. Resolution: conditional steps stated explicitly.
- Condition: a submodule without its ignore entry — Expected: the runbook points at the sibling spec's delivery rather than instructing a hand-edit. Resolution: coverage check only (R-4).
- Condition: a non-OpenCode agent reads `AGENTS.md` — Expected: the fence tells it to skip the runbook pointer. Resolution: the fence rides the pointer itself (SC-4).

## 10. Completion gate

Every success criterion above passes before this deliverable is complete; partial implementation is not permitted.

🤖 Co-authored with AI: Build/Plan (deepseek-v4-pro)
