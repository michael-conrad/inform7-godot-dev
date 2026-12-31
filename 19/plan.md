# Plan — inform7-godot-dev#19: Evergreen consumer wiki for the parent rig

## 1. Goal

Deliver spec inform7-godot-dev#19: a GitHub project wiki for the parent repo as an
evergreen, agent-managed, direct-commit consumer surface derived from the in-tree
sources, plus the evergreen-wiki duty encoded in the parent root `AGENTS.md`. Two
artifact surfaces: the wiki (`inform7-godot-dev.wiki.git`, direct-push, spec R-4) and
the parent repo's `AGENTS.md` (SC-7's deliverable change), the latter filed through
the parent's feature-branch/PR flow under the developer's `approved for pr`
authorization. Seven items — one per spec SC — in two independent surfaces (wiki
chain W1–W5; parent chain A1–A2), integrated at a fresh-context verify against the
full SC set before the PR.

## 2. Execution surface

- Repository: `michael-conrad/inform7-godot-dev` (session root). Branch for the
  `AGENTS.md` item: `feature/19-parent-wiki` created from the verified trunk tip
  (`git-workflow-branch` discipline; the branch's commit is A2's RED precondition).
- Wiki: `inform7-godot-dev.wiki.git` cloned to the workspace's gitignored
  `.tools/wikis/inform7-godot-dev.wiki/` (the convention the sibling duty already
  established: a foreign clone, never a submodule); direct commit + push to its
  default branch (single branch, no merge workflow — spec R-4; provisioning and push
  mechanics per the wiki-operations card).
- Source documents (read-only inputs): `docs/godotengine-directory.md`,
  `docs/repo-setup.md`, submodule `docs/roadmap/` (roadmap.yaml, README.md).
- No build toolchain involvement: documentation deliverable; no tests authored.
- Boundary exclusions (each with a ground):
  - In-tree source-of-truth docs stay unmodified — spec R-7/SC-7 guard the derivation
    authority; the wiki derives from them, it never rewrites them.
  - Submodule (`dev/addons/glulxe_gd`) content receives no edits — the submodule wiki
    is the sibling spec `glulxe_gd#31`'s scope, already delivered there (submodule
    PR #32 merged).
  - The submodule checkout is not moved or touched: the plan performs no submodule
    update, checkout, or content change; the workspace's existing checkout state is
    only ever *recorded* at PR time by the dirty-pointer disposition gate
    (git-workflow-pr 2(d)) — that record is the PR machinery's act, not a plan item's.
  - No CI or automation is added — spec Not-Included; freshness is the AGENTS.md
    duty's standing obligation.

## 3. Items

**W1 (SC-1) — Wiki provisioned: Home + navigation.**
- **Deliverable:** the parent wiki exists as a rendered consumer surface: `Home.md`
  overview page (what the rig is, where setup and status live) and `_Sidebar.md`
  carrying the navigation set for all five pages (Home, Engine Pins, Setup, Roadmap
  Status, and the sidebar itself); pages it links may be absent until W2/W3 land —
  the sidebar's full link set is authored here, its resolution is closed by W4.
- **RED:** a checkout of `inform7-godot-dev.wiki.git` contains no `Home` page and no
  `_Sidebar` file (the wiki is enabled but unpopulated).
- **GREEN:** provision the wiki checkout; author `Home.md` + `_Sidebar.md` per the
  page set fixed below; direct-commit and push.
- **Tier marks:** no authored tests — structural fact check at delivery.
- **Instrument:** `gh api repos/michael-conrad/inform7-godot-dev --jq .has_wiki`
  returns `true`; the wiki checkout contains `Home` and `_Sidebar` pages.
- **Guard:** nothing existing is at risk — the wiki is unpopulated at RED; the guard
  is the R-4 discipline itself (single branch, direct commits only, asserted again by
  W5) and the exclusions in §2.

**W2 (SC-2) — Sourced pages: structure and attribution.**
- **Deliverable:** three derived pages created in the wiki page set: `Engine-Pins.md`
  (`docs/godotengine-directory.md`), `Setup.md` (`docs/repo-setup.md`),
  `Roadmap-Status.md` (submodule `docs/roadmap/`), plus agent-determined
  consumer-facing additions where used (each carrying its stated basis, per spec R-2).
  Bounding: this item's authoring delivers structure — each page's H1 (identical to
  the page title, the W4 scheme), a line naming its in-tree source, its section
  headings, and any source-independent consumer-facing additions — and no derived
  value content: the pins table, the setup steps, and the milestone status list are
  W3's deliverable.
- **RED:** the wiki checkout holds none of the three pages.
- **GREEN:** author the three pages with the bounded content above (each source read
  bounded at authoring time), each carrying its named source; direct-commit and push.
- **Tier marks:** no authored tests — structural fact check at delivery.
- **Instrument:** read the wiki checkout: a pins page names
  `docs/godotengine-directory.md`, a setup page names `docs/repo-setup.md`, a status
  page names the submodule `docs/roadmap/`.
- **Guard:** the parent repo's working tree stays untouched by this item (wiki-only
  edit); guard is A2's diff instrument at cycle end.

**W3 (SC-3) — Derived values current at delivery.**
- **Deliverable:** the derived-value content of the three pages, filled from the
  sources and compared against them: the pins table (`Engine-Pins.md`), the ordered
  setup steps and failure-map summary (`Setup.md`), the milestone status list
  (`Roadmap-Status.md`) — values taken from the sources in the same session, no
  independently-edited second authority.
- **RED:** at W3's position the three pages exist (W2) but carry no derived values —
  the instruments of SC-2's source-naming read would succeed while the pages' value
  sections are empty.
- **GREEN:** fill the value content from the current sources; direct-commit and push.
- **Tier marks:** no authored tests — comparison-based fact check.
- **Instrument:** compare the wiki's pins page against `docs/godotengine-directory.md`,
  the setup page against `docs/repo-setup.md`, and the status page against the
  submodule `docs/roadmap/` — zero value/step/status mismatches at delivery.
- **Guard:** the in-tree docs are read-only inputs; guard is A2's diff instrument at
  cycle end (the docs' own tracked state unmodified).

**W4 (SC-5) — Stable structure asserted over the completed page set.**
- **Deliverable:** the resolution and heading assertion over the now-complete page
  set: every `_Sidebar` link resolves to an existing page; every page carries exactly
  one H1 identical to the page title (Home, Engine Pins, Setup, Roadmap Status).
- **RED:** the SC-5 state is not yet established — before W2, not all sidebar-linked
  pages existed, so the assertion "every link resolves and every page matches the
  heading scheme" fails against the checkout as it stands at this item's start.
- **GREEN:** the delivered page set satisfies both halves of the assertion; any
  structural fix-up needed to satisfy it is a direct-committed edit at this item.
- **Tier marks:** no authored tests — structural fact check.
- **Instrument:** read the wiki's `_Sidebar`: every link resolves to an existing
  page; read each page: exactly one H1 matching the scheme.
- **Guard:** no existing behavior at risk beyond W1/W2's content; guard is the R-4
  single-branch discipline (W5) and the page set's stability itself.

**W5 (SC-4) — Single-branch verification.**
- **Deliverable:** the branch-state assertion over the delivered wiki: the checkout
  uses only its default branch — no feature branches, no merge workflow anywhere in
  the wiki work.
- **RED:** the SC-4 state is not yet established — no delivered wiki checkout exists
  (the checkout is provisioned in W1), so "the delivered wiki's checkout lists only
  the default branch" fails against the pre-W1 state.
- **GREEN:** the delivery used direct commits on the wiki's default branch only; the
  assertion holds over the delivered checkout.
- **Tier marks:** no authored tests — git fact check.
- **Instrument:** `git -C <wiki-checkout> branch -a` lists only the default branch.
- **Guard:** the wiki's default branch is never rewritten; guard is this instrument
  plus the wiki-operations push discipline.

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

**A2 (SC-7) — Parent committed-set exclusivity.**
- **Deliverable:** the exclusivity assertion over the parent branch's committed
  change set: neither in-tree source doc (nor any unrelated tracked file) is changed.
- **RED:** the SC-7 state is not yet established — at this item's start the branch
  does not exist and no committed change set has been produced, so the exclusivity
  assertion cannot hold.
- **GREEN:** the branch's committed set satisfies the assertion: `AGENTS.md` plus at
  most the submodule gitlink whose capture the dirty-pointer disposition gate records
  at PR time (that capture is deck machinery — git-workflow-pr 2(d)/2(d-2)/2(g) — and
  is bounded, not evaluative: it can only be the workspace checkout's existing HEAD),
  and nothing else.
- **Tier marks:** no authored tests — git fact check.
- **Instrument:** `git diff --name-only <base>..<branch>` enumerates every committed
  change; the enumeration contains `AGENTS.md`, does not contain
  `docs/godotengine-directory.md` or `docs/repo-setup.md`, and any path beyond
  `AGENTS.md` is only the `dev/addons/glulxe_gd` gitlink whose recorded SHA carries a
  verified hash-permanence tag on the submodule's remote (`git ls-remote --tags`).
- **Guard:** the two in-tree docs' derivation authority is the guarded behavior;
  guard is this instrument itself, re-run at PR-prep against the final branch state.
  Note (recorded here, carried to the PR body): SC-7's criterion sentence reads "the
  only tracked change in the parent is the AGENTS.md edit"; the deck's pointer
  machinery (dirty-pointer gate include default, pointer-currency bitrot rule,
  deferral-composition rule) records the workspace's existing submodule pointer in
  the same PR — a capture of the submodule's delivered HEAD (inform7-godot PR #32),
  not a parent-side edit of in-tree docs. Where the verify reviewer reads the
  exclusivity against the gitlink, this note is the reconciliation of record.

## 4. Dependency order

1. W1 → W2 → W3 → W4 → W5 (daisy chain: each item's state is its successor's RED
   precondition): the checkout exists (W1) before the sourced pages (W2) and the
   page set must exist before value content (W3); the resolution/heading and
   single-branch assertions (W4, W5) run last, over the completed page set the
   earlier items establish — that late placement is the chain's design, which is why
   their REDs are written as the SC-state-absence assertion each fails against.
2. A1 → A2 (daisy chain): the branch and its one commit (A1) produce the committed
   set A2 asserts exclusivity over.
3. The two chains are independent surfaces — the wiki is direct-publish outside the
   parent's branch/PR flow; the plan runs the wiki chain first, then the parent
   chain, each chain's items independently completable and verifiable as delivered.
4. Verify (fresh-context reviewer against the full SC set + the recorded note in A2)
   runs after all items; PR prep and creation follow the verify PASS, per the
   git-workflow-pr checklist.

## 5. Deferrals

- Submodule wiki content and the submodule's own evergreen duty: owned by the sibling
  spec `glulxe_gd#31` (delivered — submodule PR #32 merged); never this plan's surface.
- Post-delivery wiki refresh cadence: owned by the AGENTS.md duty itself (spec R-6),
  not by an item.
- The dirty-pointer disposition's execution mechanics at PR time: owned by the
  git-workflow-pr card's 2(d) gate and its recorded dispositions, not decided here.
- No unowned decision remains: page names, the heading scheme, the AGENTS.md duty
  section's four elements, and the wiki checkout location are decided here.

## 6. Traceability

| Item | SC(s) |
|---|---|
| W1 | SC-1 |
| W2 | SC-2 |
| W3 | SC-3 |
| W4 | SC-5 |
| W5 | SC-4 |
| A1 | SC-6 |
| A2 | SC-7 |

Every SC covered once; no orphans in either direction.

## 7. Verification summary

- All items verify through fact checks and recorded executions (git facts, wiki
  checkout reads, gh API checks, source comparisons) — no authored tests exist; the
  deliverable contains no runtime behavior.
- Cycle time: the full SC instrument set (SC-1 through SC-7) re-runs at verify
  against the delivered state; PR-check time: the git-workflow-pr checklist's gates
  (test-suite disposition, dirty-pointer enumeration with dispositions, tag-pushed
  verification, pointer-currency, PR body contract).
- Failure modes the fact checks do not observe: derivational misjudgment (a wiki page
  states a "fact" its source does not) — caught by the fresh-context verify reviewer
  against R-3's authority rule; structural drift of AGENTS.md's remaining content or
  unexpected committed paths — caught by A2's enumeration instrument at verify and
  PR prep.

## 8. Status boundary

No status fields in this body; execution state lives in the pipeline and the issue's
validation record.
