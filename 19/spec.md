# Spec — Evergreen consumer wiki for the inform7-godot-dev parent rig (AGENTS.md duty)

## 1. Intent and Executive Summary

**Problem Statement:** The `inform7-godot-dev` parent repo has no consumer-facing
surface for developers who want to build, provision, and test the plugin. The
authoritative setup and pin facts live in `docs/godotengine-directory.md` (engine pins,
sha256, download URLs, procedures) and `docs/repo-setup.md` (ordered setup sequence +
failure map), and milestone status lives in the submodule's `docs/roadmap/`. None of
this is surfaced as an evergreen, agent-and-human-readable reference, and no standing
mechanism keeps any such surface current as the rig and pins evolve.

**Root Cause / Motivation:** The parent's consumer guidance is scattered across in-tree
docs that are authoritative but not consumer-surfaced, with no owner or trigger for a
public, current view. This matters now because the rig is actively evolving (engine pins
are tri-point-pinned and bump together; the Inform provisioning route landed with
`inform7-godot-dev#17`), so a stale consumer surface misleads anyone following it.

**Approach Chosen:** A GitHub project wiki (`inform7-godot-dev.wiki.git`) as an
evergreen, agent-managed, direct-commit, derived view. Content is derived from the
in-tree docs (`docs/godotengine-directory.md`, `docs/repo-setup.md`, and the roadmap
status the submodule carries), plus agent-determined consumer-facing additions. The
parent's root `AGENTS.md` gains the evergreen duty: the agent owns freshness and
refreshes derived wiki pages by direct commit whenever in-tree source changes. No
in-tree source-of-truth file is modified by this work.

**Alternatives Considered & Why Discarded:**
- *Expand in-tree README/docs instead of a wiki.* Discarded: the developer chose
  "wikis" as the consumer surface for both repos; in-tree docs remain the source of
  truth, not the consumer view.
- *Dev-managed wiki.* Discarded: the developer ruled the wikis agent-managed.
- *Wiki as the source of truth for pins/setup.* Discarded: it is a derived view; the
  in-tree docs stay authoritative and the wiki never forks from them.

**Key Design Decisions:**
- Derived view of in-tree source of truth, never a second authority.
- Direct-commit, no branches, no merge workflow; agent-managed.
- Stable structure for both agent and human readers.
- AGENTS.md carries the standing evergreen duty.

**User Intent / Original Prompt (2026-12-31):**
- "we need to have evergreen wikis kept up-to-date for all work done for consumers of
  the two repos."
- "I presume this includes needed changes to each repo's root AGENTS.md files."
- "agent intelligence is needed for what goes into each wiki and when it gets updated.
  the wikis need to be both for agent consumption as well as human reference."
- "the wikis don't use branches and are direct commit only so this needs to be taken
  into consideration, and they are agent managed, not directly managed by devs (as a
  general rule of thumb)"
- "derived with extra add info for consumers as needed. agent determined."
- "agent determined generally, the devs if they see adjustments are needed will
  generally inform the agent"
- "there is no merge workflow" / "wikis do not have merge workflows, you can't file
  branches for wikis"
- "agent determination for the wikis and they must be kept up-to-date. EVERGREEN."

## 2. Not Included

- The `inform7-godot` submodule wiki (opcode reference) — that is its own spec
  (sibling: `michael-conrad/inform7-godot#31`).
- Any modification of the in-tree source-of-truth docs (`docs/godotengine-directory.md`,
  `docs/repo-setup.md`) — the wiki derives from them; it never rewrites them.
- Any engine/toolchain/provisioning change — this is a documentation deliverable.
- CI or automation that regenerates the wiki — there is no CI; freshness is the agent's
  standing duty.
- Converting the wiki to a submodule or altering its hosting.

## 3. Requirements

- **R-1.** The `inform7-godot-dev` GitHub project wiki SHALL exist with a `Home` page
  and navigation (a `_Sidebar` or equivalent), populated as a consumer-facing surface.
- **R-2.** The wiki SHALL contain consumer-facing pages derived from the in-tree
  sources — engine pins from `docs/godotengine-directory.md`, setup sequence from
  `docs/repo-setup.md`, and milestone status from the submodule `docs/roadmap/` — plus
  agent-determined consumer additions. Each derived page SHALL name its in-tree source.
- **R-3.** Derived content SHALL be current at delivery: pin values, setup steps, and
  milestone status on the wiki SHALL match the in-tree sources. The wiki SHALL NOT be
  an independently-edited second source of truth for pins, setup, or status.
- **R-4.** The wiki SHALL be direct-commit with a single branch and no merge workflow;
  the wiki SHALL NOT use branches or pull requests.
- **R-5.** The wiki structure SHALL be stable for both agent and human consumption:
  stable page names and stable headings.
- **R-6.** The parent root `AGENTS.md` SHALL encode the evergreen-wiki duty: the agent's
  ownership of wiki freshness, the derivation rule, the refresh-on-source-change
  obligation, and the direct-commit / agent-managed rule.
- **R-7.** The in-tree source-of-truth docs (`docs/godotengine-directory.md`,
  `docs/repo-setup.md`) SHALL remain unmodified by this deliverable.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | The `inform7-godot-dev` GitHub wiki exists and renders a consumer-facing Home page with navigation. | structural | `gh api repos/michael-conrad/inform7-godot-dev --jq .has_wiki` returns `true`; a checkout of `inform7-godot-dev.wiki.git` contains a `Home.*` page and a `_Sidebar.*` navigation file. |
| SC-2 | The wiki carries derived consumer pages for engine pins, setup, and milestone status, each naming its in-tree source. | structural | Read the wiki checkout; a pins page names `docs/godotengine-directory.md`, a setup page names `docs/repo-setup.md`, and a status page names the submodule `docs/roadmap/`. |
| SC-3 | Derived content is current: pin values, setup steps, and milestone status on the wiki match the in-tree sources at delivery. | structural | Compare the wiki's pins page against `docs/godotengine-directory.md`, the setup page against `docs/repo-setup.md`, and the status page against `docs/roadmap/` — zero value/step/status mismatches at delivery. |
| SC-4 | The wiki checkout holds a single branch — direct-commit with no feature branches. | structural | `git -C <wiki-checkout> branch -a` lists only the default branch. |
| SC-5 | Stable structure: page names and headings are stable and the sidebar links the pages. | structural | Read the wiki's `_Sidebar.*`; navigation resolves and page names are stable. |
| SC-6 | The parent root `AGENTS.md` contains the evergreen-wiki duty text — agent ownership, derivation rule, refresh-on-source-change, direct-commit/agent-managed rule. | structural | Read the parent root `AGENTS.md`; the duty section is present and states those four elements. |
| SC-7 | The deliverable's tracked change set in the parent is exactly the `AGENTS.md` edit plus — when the workspace's submodule checkout HEAD differs from the base's recorded pointer (the `git submodule status` `+` row, enumerated at capture) — the pointer capture of that checkout HEAD, per the deck's dirty-pointer disposition gate (git-workflow-pr 2(d)), whose recorded SHA carries a hash-permanence tag verified on the submodule's remote; `docs/godotengine-directory.md` and `docs/repo-setup.md` are unchanged, and nothing else changes. | structural | `git diff --name-only <base>..<branch>` enumerates every committed change: `AGENTS.md` present; neither in-tree source doc present; any further path only the `dev/addons/glulxe_gd` gitlink, whose recorded SHA's hash-permanence tag is verified on the submodule's remote (`git ls-remote --tags` lists a tag whose commit or peel equals the recorded SHA); zero other paths. |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| `docs/godotengine-directory.md` | Engine-pin source for SC-2/SC-3 | satisfied |
| `docs/repo-setup.md` | Setup-sequence source for SC-2/SC-3 | satisfied |
| submodule `docs/roadmap/` | Milestone-status source for SC-2/SC-3 | satisfied |
| `michael-conrad/inform7-godot#31` (sibling spec) | The submodule-repo wiki spec; named for the cross-repo evergreen-wiki initiative | delivered (glulxe_gd#31 closed; submodule PR #32 state MERGED, merge commit `8229f5b`, 2026-12-31 — verified live) |

## 6. Traceability

| Requirement | Success criteria |
|---|---|
| R-1 | SC-1 |
| R-2 | SC-2 |
| R-3 | SC-3 |
| R-4 | SC-4 |
| R-5 | SC-5 |
| R-6 | SC-6 |
| R-7 | SC-7 |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| engine pins (URLs, sha256, procedures) | corpus | `docs/godotengine-directory.md` | Named as the pins source; read at implementation time (bounded read) |
| ordered setup sequence + failure map | corpus | `docs/repo-setup.md` | Named as the setup source; read at implementation time (bounded read) |
| milestone statuses | corpus | submodule `docs/roadmap/roadmap.yaml`, `README.md` | Read 2026-12-31 (bounded read) |
| parent conventions + boundaries | corpus | parent root `AGENTS.md` | Read 2026-12-31 (bounded read) |

## 8. Cost Frame

- SC-1–SC-6: acting costs one bounded read of the wiki checkout or a named in-tree
  source plus one comparison; skipping any ships a wiki that is missing, unsourced,
  stale, branched, unstructured, or whose evergreen duty is unencoded.
- SC-7: acting is one `git diff --name-only` enumeration, and where the pointer
  capture is recorded one `git ls-remote --tags` verification; skipping risks an
  unnoticed in-tree edit to the source-of-truth docs while "only adding
  documentation," or an unaccounted submodule pointer at the PR boundary.
- No numeric threshold is a pass condition.

## 9. Edge Cases

- **Condition:** An engine pin bumps in-tree (tri-point version pin) after delivery.
  **Expected behavior:** The wiki does not self-update; the AGENTS.md duty (R-6)
  obligates the agent to refresh the pins page by direct commit. **Resolution:**
  re-verify by re-running SC-3's comparison.
- **Condition:** A setup step or failure-map entry changes in-tree after delivery.
  **Expected behavior:** Same refresh obligation via the AGENTS.md duty.
- **Condition:** A consumer-side agent parses the setup/pins pages.
  **Expected behavior:** Stable headings (SC-5) survive re-render.

## 10. Completion gate

Every success criterion (SC-1 through SC-7) passes before this deliverable is complete;
partial implementation is not permitted.
