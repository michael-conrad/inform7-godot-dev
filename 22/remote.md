## 1. Intent and Executive Summary

**Problem Statement:** Fresh checkouts of this parent repo — and of the plugin submodule — lack the ignored, read-only `.opencode/` deck checkout, and no agent-facing surface tells the agent how to provision it. The root repo's `.gitignore` already ignores `/.opencode/`; the submodule's `.gitignore` gains the entry under the sibling plugin-repo spec. The human setup sequence (`docs/repo-setup.md` step 2b) currently carries deck-referencing content — the clone URL and a deck-path check — outside the single surface permitted to reference the deck.

**Root Cause / Motivation:** The deck checkout is a non-tracked sub-repo that a clone never carries; its provisioning instructions were never written for agents, and the existing setup content sits on a surface that must not reference the deck. The developer's ruling: the setup runbook is the special carve-out — the only surface allowed to reference the deck repository, and it does so by its hosted URL.

**Approach Chosen:** Add a dedicated runbook document in the root repo — `docs/agent-runbook.md` — carrying: the fence line ("OpenCode 2.x+ only"); per-repo and per-submodule provisioning steps (clone the deck repository into `.opencode/` by its hosted URL if absent, update by pull if present, never commit or hand-edit); the ignore-entry coverage facts (root line already present; submodule line delivered by the sibling spec); and a name-based pointer at the deck-consumption boundary without restating it. `AGENTS.md` gains a fenced pointer to the runbook; `docs/repo-setup.md` step 2b collapses to the same pointer.

**Alternatives Considered & Why Discarded:** (a) Fold the steps into `AGENTS.md` inline — discarded: the steps are one-shot provisioning mechanics, not standing rules, and the deck's own pointer philosophy keeps instruction floors lean. (b) Keep `docs/repo-setup.md` step 2b as the sole home — discarded: deck-referencing content must live only in the carve-out surface, and the fence would have nothing to fence. (c) Ignore the submodule's `.opencode/` via `.git/info/exclude` — discarded: the exclude file is machine-local and dies on re-clone, which is exactly the scenario the runbook services.

**Key Design Decisions:** (1) the fence text rides both the runbook and the `AGENTS.md` pointer, so non-OpenCode-2.x agents skip the instructions on sight; (2) the deck repository is referenced by its hosted URL only, and only inside the runbook; (3) deck doctrine is named, never restated — except the R-3-mandated operational never-commit / never-hand-edit instruction, which is setup mechanics the developer directed, not doctrine restatement; (4) the runbook serves humans too — the fence targets agent import, not human reading.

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
- **R-4** The runbook SHALL state the ignore-entry coverage — the root `.gitignore` line and the submodule `.gitignore` line — and SHALL NOT restate deck doctrine: the read-only/consumption rules are named (the deck-consumption boundary), never reproduced. The prohibition covers the boundary's normative text; the R-3-mandated operational never-commit / never-hand-edit instruction is a provisioning step, not a restatement.
- **R-5** `AGENTS.md` SHALL carry a fenced pointer to the runbook stating the OpenCode 2.x+ fence.
- **R-6** `docs/repo-setup.md` step 2b SHALL collapse to the fenced pointer: no deck clone URL and no deck-path check remain outside the runbook.
- **R-7** (negation) No other root-repo documentation SHALL reference the deck repository by URL or by checkout path; the runbook is the sole carve-out.
- **R-8** (preservation) `docs/repo-setup.md`'s steps other than 2b, and the runbook-irrelevant sections of `AGENTS.md`, SHALL remain unchanged.

## 8. Cost Frame

- SC-1..SC-7: grep checks plus one network clone into a throwaway directory (seconds to a minute). Skipping SC-2 leaves the runbook's commands unverified — the exact failure class the runbook exists to prevent on fresh machines.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | `docs/agent-runbook.md` exists and carries: the fence line opening the document, the hosted clone URL, the clone-if-absent / pull-if-present steps stated for the root repo and for each submodule, the never-commit / never-hand-edit statement, and the ignore-entry coverage statement (root line and submodule line) | structural | `grep` over the file finds the fence phrase, the URL, both step branches, a submodule-scoped step statement, the never-commit / never-hand-edit statement, and the coverage statement; the file's opening lines show the fence before any provisioning step text |
| SC-2 | The provisioning steps actually work on a clean tree | behavioral | in a throwaway directory: `git clone https://github.com/michael-conrad/.opencode.git .opencode` then `git -C .opencode status -sb` reports clean on `main` |
| SC-3 | The runbook does not restate the deck-consumption boundary's normative doctrine beyond the R-3-mandated provisioning instruction | structural | `grep -i 'no commits\|untracked artifacts\|no branches\|authored upstream\|never writes into'` returns zero matches in the runbook (the boundary's own normative wording, drawn from the deck floor's deck-governance section); `grep` finds the deck-consumption boundary referenced by name only |
| SC-4 | `AGENTS.md` carries the fenced pointer | structural | `grep` finds the pointer line with the OpenCode 2.x+ fence in `AGENTS.md` |
| SC-5 | `docs/repo-setup.md` step 2b carries only the pointer | structural | `grep` shows no clone URL and no deck-path check in `docs/repo-setup.md`; the pointer line is present |
| SC-6 | The deck URL and `.opencode` citations appear nowhere in root documentation except the runbook | structural | `grep '\.opencode'` (the bare token — matches every citation form including the hosted URL) over `docs/`, `AGENTS.md`, `README.md`, `NOTICE.md` returns matches only inside `docs/agent-runbook.md`; the root `.gitignore`'s `/.opencode/` line is the sanctioned ignore entry, not a citation — outside this instrument's scope |
| SC-7 | The untouched `docs/repo-setup.md` steps and `AGENTS.md` sections remain unchanged | structural | `git diff` across `docs/repo-setup.md` (step 2b only) and `AGENTS.md` (the pointer line only) shows hunks only inside those passages |

> Full spec and plan artifacts: https://github.com/michael-conrad/inform7-godot-dev/tree/issues-data/22/
> Artifacts pointer (AI-facing, branch-relative): `22/` on the `issues-data` branch.
