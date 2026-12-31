# Plan — inform7-godot-dev#19: Evergreen consumer wiki for the parent rig

## 1. Goal

Deliver spec inform7-godot-dev#19 (amended SC-7, 2026-12-31): a GitHub project wiki
for the parent repo as an evergreen, agent-managed, direct-commit consumer surface
derived from the in-tree sources, plus the evergreen-wiki duty encoded in the parent
root `AGENTS.md`. Two artifact surfaces: the wiki (`inform7-godot-dev.wiki.git`,
direct-push, spec R-4) and the parent repo's `AGENTS.md` (SC-7's deliverable change),
the latter filed through the parent's feature-branch/PR flow under the developer's
`approved for pr` authorization. Seven items — one per spec SC — in two chains
(wiki W1–W5; parent A1–A2), integrated at a fresh-context verify against the full SC
set before the PR.

## 2. Execution surface

- Repository: `michael-conrad/inform7-godot-dev` (session root). Branch for the
  parent chain: `feature/19-parent-wiki`, created from the verified trunk tip
  (`git-workflow-branch` discipline; A1's commit is A2's RED precondition).
- Wiki: `inform7-godot-dev.wiki.git` cloned to the workspace's gitignored
  `.tools/wikis/inform7-godot-dev.wiki/` (the convention the sibling duty already
  established: a foreign clone, never a submodule). W1–W4 direct-commit locally in
  that clone; W5 delivers by pushing the single default branch (mechanics per the
  wiki-operations card: sync-before-edit, verify-before-push, no force-push).
- Verified workspace state at planning time (live checks, 2026-12-31):
  - `gh api repos/michael-conrad/inform7-godot-dev --jq .has_wiki` → `true`
    (the wiki setting is enabled; amended at W1's execution 2026-12-31: the wiki
    remote carries one developer-authored placeholder — commit `baeb71f`
    "Initial Home page", the UI's welcome stub — and no navigation or derived
    pages; the delivered chain integrates it by fast-forward, never a discard).
  - Parent recorded submodule pointer `2993395` vs submodule checkout HEAD `8229f5b`
    (`git submodule status` `+` row) — the workspace state SC-7's amended criterion
    and item A2 account for.
  - `gh pr view 32 --repo michael-conrad/inform7-godot --json state,mergedAt,mergeCommit`
    → `state: MERGED`, `mergedAt: 2026-12-31T22:02:30Z`, merge commit `8229f5b` —
    the sibling wiki duty (glulxe_gd#31) is delivered, and the workspace checkout's
    HEAD is its merge commit (the capture's lineage fact).
- Source documents (read-only inputs): `docs/godotengine-directory.md`,
  `docs/repo-setup.md`, submodule `docs/roadmap/` (roadmap.yaml, README.md).
- No build toolchain involvement: documentation deliverable; no tests authored.
- Boundary exclusions (each with a ground):
  - In-tree source-of-truth docs stay unmodified — spec R-7/SC-7 guard the derivation
    authority; the wiki derives from them, it never rewrites them.
  - Submodule (`dev/addons/glulxe_gd`) content receives no edits — the submodule wiki
    is the sibling spec `glulxe_gd#31`'s scope, already delivered there (submodule
    PR #32 — state MERGED, verified in the §2 checks).
  - The submodule checkout is not moved or touched — no update, checkout, or content
    change from the parent side; the workspace's existing HEAD is only *recorded*,
    by A2's capture per the amended SC-7 (the deck's dirty-pointer disposition gate).
  - No CI or automation is added — spec Not-Included; freshness is the AGENTS.md
    duty's standing obligation.

## 3. Items

**W1 (SC-1) — Wiki provisioned locally: Home + navigation.**
- **Deliverable:** in the workspace clone: `Home.md` overview page (what the rig is,
  where setup and status live) and `_Sidebar.md` navigation linking Home. The
  derived pages' links are authored by W4, not here.
- **RED:** the wiki checkout does not exist (`inform7-godot-dev.wiki.git` not cloned;
  no `Home` page, no `_Sidebar` file).
- **GREEN:** clone the wiki checkout; author `Home.md` + `_Sidebar.md` (Home link
  only); direct-commit to the single default branch (local; the delivery push is
  W5's). Wiki-setting provision is not needed (verified enabled — §2); should the
  check return false at execution, enable via
  `gh api -X PATCH repos/michael-conrad/inform7-godot-dev -F has_wiki=true` before
  any clone.
- **Tier marks:** no authored tests — structural fact check.
- **Instrument:** the workspace clone contains `Home` and `_Sidebar` pages;
  `_Sidebar` links Home.
- **Guard:** the GitHub wiki's remote state is untouched at this item (nothing
  pushed); guard is the R-4 discipline (single default branch only) and W5's
  delivery.

**W2 (SC-2) — Sourced pages: structure and attribution.**
- **Deliverable:** three derived pages created in the workspace clone:
  `Engine-Pins.md` (`docs/godotengine-directory.md`), `Setup.md`
  (`docs/repo-setup.md`), `Roadmap-Status.md` (submodule `docs/roadmap/`), plus
  agent-determined consumer-facing additions where used (each carrying its stated
  basis, per spec R-2). Bounding: this item's authoring delivers structure — each
  page's top heading, a line naming its in-tree source, its section headings, and
  any source-independent consumer-facing additions — and no derived value content:
  the pins table, the setup steps, and the milestone status list are W3's
  deliverable. The `_Sidebar` is not modified by this item.
- **RED:** the workspace clone holds none of the three pages.
- **GREEN:** author the three pages with the bounded content above (each source read
  bounded at authoring time), each carrying its named source; direct-commit (local).
- **Tier marks:** no authored tests — structural fact check.
- **Instrument:** read the workspace clone: a pins page names
  `docs/godotengine-directory.md`, a setup page names `docs/repo-setup.md`, a status
  page names the submodule `docs/roadmap/`.
- **Guard:** the parent repo's working tree stays untouched by this item (wiki-only
  local edit); guard is A2's diff instrument at cycle end.

**W3 (SC-3) — Derived values current at delivery.**
- **Deliverable:** the derived-value content of the three pages, filled from the
  sources and compared against them: the pins table (`Engine-Pins.md`), the ordered
  setup steps and failure-map summary (`Setup.md`), the milestone status list
  (`Roadmap-Status.md`) — values taken from the sources in the same session, no
  independently-edited second authority.
- **RED:** at W3's position the three pages exist (W2) but carry no derived values —
  SC-2's source-naming read would succeed while the pages' value sections are empty.
- **GREEN:** fill the value content from the current sources; direct-commit (local).
- **Tier marks:** no authored tests — comparison-based fact check.
- **Instrument:** compare the pins page against `docs/godotengine-directory.md`, the
  setup page against `docs/repo-setup.md`, and the status page against the submodule
  `docs/roadmap/` — zero value/step/status mismatches at this item's completion, and
  the same comparison re-run at cycle end over the delivered state.
- **Guard:** the in-tree docs are read-only inputs; guard is A2's diff instrument at
  cycle end (the docs' own tracked state unmodified).

**W4 (SC-5) — Stable structure: navigation completed, headings normalized.**
- **Deliverable:** `_Sidebar` extended with the three derived pages' links (the page
  set: four content pages — Home, Engine Pins, Setup, Roadmap Status; `_Sidebar` is
  the navigation file and carries no page-title H1), and every content page's
  headings normalized to the fixed scheme: exactly one H1 identical to the page
  title.
- **RED:** at W4's position `_Sidebar` links only Home (W1–W3 leave it unmodified)
  and the content pages' headings are as W2/W3 authored them — the scheme's one-H1
  conformity is unverified and unresolved links stand in the derived-page set.
- **GREEN:** edit `_Sidebar` to carry all four links; adjust each content page's
  headings to the scheme; direct-commit (local).
- **Tier marks:** no authored tests — structural fact check.
- **Instrument:** read the workspace clone: every `_Sidebar` link resolves to an
  existing page; each of the four content pages carries exactly one H1 identical to
  its page title.
- **Guard:** no existing behavior at risk beyond W1–W3's content; guard is the R-4
  single-branch discipline (W5's delivery asserts it over the pushed branch).

**W5 (SC-4) — Delivery push: single default branch.**
- **Deliverable:** the wiki's delivery: the W1–W4 local commits pushed to the
  wiki's default branch — one branch, direct commits, no merge workflow, no
  force-push; the GitHub wiki renders the delivered page set after this item.
- **RED:** at W5's position the wiki's remote delivery state is absent: the W1–W4
  commits exist only in the workspace clone, and the GitHub wiki (verified enabled,
  verified pageless — §2) remains unpopulated.
- **GREEN:** push the workspace clone's default branch to the wiki remote (the only
  branch ever pushed); no other branch is created at any point of the chain.
- **Tier marks:** no authored tests — git fact checks.
- **Instrument:** `git -C <wiki-checkout> branch -a` lists only the default branch;
  `git ls-remote <wiki-remote>` shows the default branch at the local tip (the push
  delivered); the wiki's rendered page set is reachable at its base URL.
- **Guard:** the wiki's default branch is never rewritten and no second branch is
  pushed; guard is `git push` without force flags and this instrument itself.

**A1 (SC-6) — AGENTS.md evergreen duty.**
- **Deliverable:** a "consumer wiki (evergreen duty)" section in the parent root
  `AGENTS.md` stating the four elements: (1) agent ownership of wiki freshness,
  (2) the derivation rule (the wiki is a derived view of the in-tree sources, never a
  second authority), (3) the refresh-on-source-change obligation (direct-commit
  refresh whenever in-tree pins/setup/status change), (4) the direct-commit /
  agent-managed / no-merge-workflow rule (single default branch; no feature branches,
  no PRs, no force-push; sync-before-edit, verify-before-push per the wiki-operations
  card).
- **RED:** the parent root `AGENTS.md` contains no such duty.
- **GREEN:** the branch `feature/19-parent-wiki` (created from the verified trunk tip)
  carries one atomic commit adding the section; nothing else staged.
- **Tier marks:** no authored tests — structural fact check.
- **Instrument:** read the parent root `AGENTS.md`: the duty section is present and
  states all four elements.
- **Guard:** the remaining AGENTS.md content is unchanged — the item adds one section
  without rewording the existing instructions; guard is A2's diff instrument.

**A2 (SC-7) — Pointer capture + committed-set exclusivity.**
- **Deliverable:** the amended SC-7's committed change set completed and asserted:
  the pointer capture recorded as the branch's second commit (the workspace
  checkout's existing HEAD, `8229f5b` — lineage established in §2; no submodule move,
  checkout, or content change), a hash-permanence tag verified on the submodule's
  remote for the recorded SHA, and the exclusivity assertion over the full set.
- **RED:** at A2's position the branch's committed set is exactly `AGENTS.md` (A1's
  single commit) and the dirty submodule pointer of §2 is unaccounted — the amended
  SC-7's deliverable set is not yet in force: the capture and its tag verification
  are absent, and the exclusivity enumeration cannot yet pass.
- **GREEN:** stage the `dev/addons/glulxe_gd` gitlink (the workspace checkout's
  existing HEAD, per the deck's dirty-pointer disposition gate include disposition),
  commit it as the branch's second commit; verify the recorded SHA's
  hash-permanence tag on the submodule's remote (creating and pushing the tag only
  if none exists there, per the `git-workflow-branch` rule 3 naming discipline).
- **Tier marks:** no authored tests — git fact checks.
- **Instrument:** `git diff --name-only <base>..<branch>` enumerates every committed
  change: `AGENTS.md` present; neither in-tree source doc present; any further path
  only the `dev/addons/glulxe_gd` gitlink — zero other paths; and
  `git ls-remote --tags <submodule-remote>` lists a tag whose commit or peel is the
  recorded SHA.
- **Guard:** the two in-tree docs' derivation authority and the submodule's checkout
  state are the guarded behaviors; guard is this instrument itself, re-run at PR-prep
  against the final branch state, where workspace drift after A2 re-opens the
  pointer-currency obligation (git-workflow-pr 2(g)) with re-verification.

## 4. Dependency order

1. W1 → W2 → W3 → W4 → W5 (daisy chain: each item's state is its successor's RED
   precondition): checkout and Home/navigation (W1) precede the sourced pages (W2);
   content precedes values (W3); the completed page set precedes the navigation and
   heading act (W4); and the completed, verified clone precedes the delivery push
   (W5) — the only item to touch the wiki's remote.
2. A1 → A2 (daisy chain): the branch and its AGENTS.md commit (A1) are A2's RED
   precondition — its start state is the set-without-capture, which is exactly what
   fails the amended SC-7 until A2 records the capture and verifies the tag.
3. The two chains are independent surfaces — the wiki is direct-publish outside the
   parent's branch/PR flow; the plan runs the wiki chain first, then the parent
   chain, each item independently completable and verifiable as delivered.
4. Verify (fresh-context reviewer against the full amended SC set) runs after all
   items; PR prep and creation follow the verify PASS, per the git-workflow-pr
   checklist.

## 5. Deferrals

- Submodule wiki content and the submodule's own evergreen duty: owned by the sibling
  spec `glulxe_gd#31` — delivered (submodule PR #32 state MERGED, verified live
  2026-12-31 per §2); never this plan's surface.
- Post-delivery wiki refresh cadence: owned by the AGENTS.md duty itself (spec R-6),
  not by an item.
- Workspace drift after A2 (submodule checkout movement before PR creation): governed
  by git-workflow-pr 2(g)'s pointer-currency obligation at PR time — mechanism
  decided, not deferred.
- No unowned decision remains: page names, the heading scheme, the AGENTS.md duty
  section's four elements, the wiki checkout location, and the capture commit's
  content (the existing HEAD only) are decided here.

## 6. Traceability

| Item | SC(s) |
|---|---|
| W1 | SC-1 |
| W2 | SC-2 |
| W3 | SC-3 |
| W4 | SC-5 |
| W5 | SC-4, SC-1 (delivery of the rendered surface) |
| A1 | SC-6 |
| A2 | SC-7 |

Every SC covered by at least one item; every item traces to an SC; the W5→SC-1
line records that the rendered-surface half of SC-1 completes at delivery. No
orphans in either direction.

## 7. Verification summary

- All items verify through fact checks and recorded executions (git facts, wiki
  checkout reads, gh API checks, source comparisons) — no authored tests exist; the
  deliverable contains no runtime behavior.
- Cycle time: the full SC instrument set (SC-1 through SC-7) re-runs at verify
  against the delivered, pushed state; PR-check time: the git-workflow-pr checklist's
  gates (test-suite disposition, dirty-pointer enumeration with dispositions,
  tag-pushed verification, pointer-currency, PR body contract).
- Failure modes the fact checks do not observe: derivational misjudgment (a wiki page
  states a "fact" its source does not) — caught by the fresh-context verify reviewer
  against R-3's authority rule; AGENTS.md rewording damage and unexpected committed
  paths — caught by A2's enumeration instrument at verify and PR prep.

## 8. Status boundary

No status fields in this body; execution state lives in the pipeline and the issue's
validation record.
