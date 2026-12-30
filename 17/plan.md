# Plan — scripts/provision-inform.sh + repo-setup.md toolchain rows (issue inform7-godot-dev#17)

## 1. Goal

Implement the validated spec `inform7-godot-dev#17`: a new idempotent provisioning
script `scripts/provision-inform.sh` that pins the official Inform toolchain
(`inform7` 10.1.2 Krypton with its bundled `inform6` 6.41 and `inblorb`) into the
gitignored `.tools/inform/` — primary source the Flathub flatpak
`com.inform7.IDE` (newest official build), fallback the sha256-pinned v10.1.2
release `.deb` — plus the `docs/repo-setup.md` edits: a setup-sequence toolchain
row, a failure-map missing-compiler row, and the docker-legacy wording
correction in the story-build row. Artifact surfaces: `scripts/provision-inform.sh`
(new file) and three passages of `docs/repo-setup.md`. Nothing else changes.

## 2. Execution surface

- Repository: the parent repo (`inform7-godot-dev`); work lands on a feature
  branch created per the `git-workflow-branch` card before item 1's first edit,
  based on the trunk tip verified fresh at branch time. Submodule content is
  not touched by any item.
- Environment facts the behavioral instruments depend on (verified 2026-12-30,
  spec §5 Dependencies): the Flathub app `com.inform7.IDE` (stable, app 2.0.3)
  is already installed user-scope on this box with the compiler binaries under
  its `files/libexec/inform7-ide/`; `flatpak`, `dpkg-deb`, `curl` are present.
  The fallback `.deb` and its pinned sha256
  (`2a238e3d2da7b583334cc2cfa4fd88eda6d44b83d8ba8117c0664e0740b6ac40`) are the
  spec's R-1 constants.
- `.tools/` is gitignored and parent-owned; every file the script writes is
  untracked by design (the script's own prohibition, R-3).
- Boundary exclusions, each with its ground:
  - `scripts/build_story.sh`, `scripts/provision-godot.sh`,
    `scripts/build_reference.sh` — untouched (R-8; spec §2 Not Included).
  - `docs/repo-setup.md` beyond the three named passages — untouched (R-8).
  - Submodule `dev/addons/glulxe_gd` docs (roadmap, spec files) — sibling spec
    `michael-conrad/inform7-godot#13`'s surface; SC-6 reads the sibling's spec
    artifact for comparison only, it never edits it.
  - AGENTS.md — unchanged (spec §2 Not Included; its "local inform7 CLI or
    docker" wording stays true under provisioning).
  - glulxercise vendoring/baselining and any `.tools/inform/` content in git —
    M0's own remaining work / R-3.

## 3. Items

### Item 1 — the provisioning script's state machine

- **Deliverable**: `scripts/provision-inform.sh` — one idempotent script carrying
  R-2's whole state machine: health check with three branches — healthy pinned
  build (`.tools/inform/bin/inform7` reports "10.1.2") → no-op exit 0;
  already-provisioned wrong build → re-provision to the pin, exit 0; everything
  else → provision. Provisioning body: primary source = Flathub flatpak
  `com.inform7.IDE` — user-scoped `flatpak install --user --no-deps` when absent,
  then copy `libexec/inform7-ide/` binaries (`inform7`, `inform6`, `inblorb`)
  and the share material (Inter kits) into `.tools/inform/`; fallback source =
  the pinned `.deb`, sha256 verified before extraction, used when the flatpak
  route fails or is unavailable. Install mechanics per the
  `scripts/provision-godot.sh` precedent: staging + atomic move, and an
  install-time version check on the staged copy that exits nonzero *before* the
  install finalizes (a wrong-toolchain artifact is never installed); nonzero
  exit on download or sha256 failure; no `git add`/`commit`/`push` anywhere.
- **RED**: written against the current tree, `scripts/provision-inform.sh` does
  not exist — `bash scripts/provision-inform.sh` fails, `.tools/inform/bin/inform7`
  is absent, and every SC-3 element check fails; with a non-10.1.2 executable
  planted at `.tools/inform/bin/inform7`, nothing restores it. All five
  branches' assertions fail against the absent file (SC-1's fresh run, SC-2's
  no-op, SC-3's element read, SC-9's restore).
- **GREEN**: author the complete script in one atomic unit — the branches share
  one mechanism (the health check gates the same provisioning body the fresh
  path runs), so they are not independently committable changes.
- **Tier marks**: no authored test files; the instruments are recorded bounded
  runs of the real script plus a structural read (ephemeral class — evidence
  lands in the issue's validation record and the PR body's Evidence section,
  never in test files).
- **Instrument**: each run carries a stated kill bound (bounded-launch rule).
  (a) Fresh run from repo root: exit 0; `.tools/inform/bin/{inform7,inform6,inblorb}`
  present and executable; `.tools/inform/bin/inform7 -version` prints "10.1.2";
  share material present (Inter kit directories non-empty) — SC-1. (b) Second
  run with artifacts present: the no-op path observable in output, exit 0 —
  SC-2. (c) Restore: plant a dummy non-10.1.2 executable at
  `.tools/inform/bin/inform7`, run again: re-provision output, exit 0, and the
  version prints "10.1.2" after — SC-9. (d) Read the script: each SC-3 element
  verified — primary source and its user-scoped `--no-deps` install, fallback
  `.deb` with the R-1 sha256 verified before extraction, the 10.1.2 pin, the
  staged-copy failure branch exiting nonzero pre-finalize, script artifact
  writes only under `.tools/inform/` (the flatpak runtime store under
  `~/.local/share/flatpak` is the package mechanism's own location, not the
  script's destination), share material included, staging + atomic move, nonzero
  exit on download/verify failure, no git operations — SC-3.
- **Guard**: nothing prior exists at this surface (new file) — the guard is the
  boundary itself: the script's writes stay under `.tools/inform/` (SC-3's
  containment element, observed in instrument (d)) and the git tree stays clean
  after every run (`git status --porcelain` shows no tracked content — R-3's
  refusal, observed after each run).

### Item 2 — setup-sequence toolchain row + sibling wording consistency

- **Deliverable**: `docs/repo-setup.md`'s Sequence table gains an Inform
  toolchain row — inserted into the non-renumbering letter-suffixed slot **`3a`**
  (the table's own pattern, rows `2a`/`2b` exist), positioned between the
  "Provision engine tooling" (3) and "Story build" (4) rows, so no other row's
  cells change — carrying: the provision-script primary route
  (`scripts/provision-inform.sh`, pinned v10.1.2 into `.tools/inform/bin/`) and
  the apt fallback with its install command (`sudo apt install inform6-compiler`),
  and stating apt carries no inform7 package. Wording uses the sibling spec's
  mandated elements so the statements match.
- **RED**: read the Sequence table — no Inform-toolchain row exists; the table
  jumps from "Provision engine tooling" (row 3) straight to "Story build"
  (row 4). Fails SC-4 now.
- **GREEN**: add the row with the command and verification cells naming the
  provisioned binaries and the 10.1.2 version.
- **Tier marks**: no authored test files; instrument = fact-check read.
- **Instrument**: read `docs/repo-setup.md`'s Sequence — verify the row's
  presence and each named element (provision-script route, v10.1.2,
  `.tools/inform/bin/`, the apt command, the no-inform7 statement) — SC-4; then
  read the sibling's `dev/addons/glulxe_gd/.issues/13/spec.md` and compare its
  R-2/SC-1/SC-2/SC-4 mandated elements against the row's statements — SC-6.
- **Guard**: every other row's cells — including all subsequent rows' `#` cells
  (the `3a` slot renumbers nothing) and the story-build row's route wording
  until item 4 — are unchanged: observed by the same read.

### Item 3 — failure-map missing-compiler row

- **Deliverable**: `docs/repo-setup.md`'s Failure map gains a row for the
  missing-compiler case, carrying both routes' remedies: provision via
  `scripts/provision-inform.sh` (primary) and `sudo apt install inform6-compiler`
  (fallback), with the no-inform7-in-apt note as in the sequence row.
- **RED**: read the Failure map — its only compiler entry is the story-build
  `no inform7 CLI and no docker` row, which names neither remedy. Fails SC-5 now.
- **GREEN**: add the row.
- **Tier marks**: no authored test files; instrument = fact-check read.
- **Instrument**: read the Failure map — verify the new row and both remedies —
  SC-5.
- **Guard**: every pre-existing failure-map row is unchanged — observed by the
  same read (the old story-build row itself is corrected, not deleted, in
  item 4).

### Item 4 — story-build docker-legacy correction + scoped-diff sweep

- **Deliverable**: the Sequence's Story-build row corrected: the current-Inform
  route names the provisioned compiler (`.tools/inform/bin/inform7`); the
  community docker image, where named, carries the "legacy 6M62 (2023)" mark —
  it is not presented as the current-Inform route. This item's instrument then
  sweeps the whole branch diff for scope.
- **RED**: read the Story-build row — it reads "current-Inform route: local
  `inform7` CLI or the community docker image" with no provisioned route and no
  legacy mark. Fails SC-7 now.
- **GREEN**: correct the route wording (provisioned CLI as the current-Inform
  route; docker marked legacy 6M62 (2023)).
- **Tier marks**: no authored test files; instrument = fact-check read + diff
  read.
- **Instrument**: read the corrected row — verify the provisioned route and the
  legacy mark — SC-7; then read the branch's full diff (`git diff <base>…`) at
  hunk level: verify every hunk lies in `scripts/provision-inform.sh` or in one
  of the three repo-setup.md passages — the `3a` sequence-row hunk (item 2's
  sole repo-setup.md change; no other row's cells move), the failure-map row
  (item 3), and the story-build row wording (item 4). A hunk outside
  the named surfaces is a failure to remediate by correcting the offending
  item, never an accepted outcome.
- **Guard**: the Story-build row's command, artifact path, and verification
  cells are unchanged (only the route description wording moves) — observed by
  the same read; the diff sweep itself guards items 1–3's surfaces.

## 4. Dependency order

Item 1 → Item 2 → Item 3 → Item 4.

- Item 1 first: items 2–3's doc rows name the script's route and verification
  evidence, so the script's delivered, run-verified behavior is the rows'
  evidence source.
- Items 2–4 are mutually independent edits to different passages of one file;
  they run in sequence to keep each item's diff read unambiguous.
- Item 4 last: its second instrument observes the whole branch's hunks, which
  requires items 1–3 committed.
- No cycles: every item's RED is satisfiable against the committed state its
  predecessors produce (a read of an uncorrected passage).

## 5. Deferrals

No deferred decisions. The spec fixes the pin version (10.1.2), both sources
and their precedence, the install mechanics (provision-godot.sh precedent,
staging + atomic move), the wording source (the sibling spec's mandated
elements), and the exact doc passages (R-4–R-7). The sibling's implementation
landing is not awaited — SC-6's comparison source is the sibling's spec
artifact, already filed and validated.

## 6. Traceability

| Item | SC(s) | Requirement(s) |
|---|---|---|
| 1 | SC-1, SC-2, SC-3, SC-9 | R-1, R-2, R-3 |
| 2 | SC-4, SC-6 | R-4, R-6 |
| 3 | SC-5 | R-5 |
| 4 | SC-7, SC-8 | R-7, R-8 |

Coverage is closed: SC-1 through SC-9 each carry at least one item; each item
traces to its SCs and no orphan items exist.

## 7. Verification summary

- All instruments run at cycle time; there is no authored test file anywhere in
  this change, so nothing distinguishes PR-check-time runs — behavioral
  evidence is recorded execution captured in the issue's validation record and
  the PR body's Evidence section.
- Failure modes the instrument set does not observe, with their routes:
  1. The `.deb` fallback's download/sha256-failure branch and the staged-copy
     wrong-version refusal branch (R-2(c)/(d)) are structurally verified (SC-3)
     but not behaviorally executed — both branches refuse *before* any install
     finalizes, so their only reachable failure shape is a wrong exit code;
     catch: the fresh-context reviewer's judgment at plan validation reading
     SC-3's enumeration, and the fail-loud exit surfaces themselves if a real
     fallback run ever exercises them.
  2. Upstream flatpak toolchain drift past 10.1.2 — observed at run time by the
     script's own version check; the SC-1 run exercises the current store
     state, and the script's fail-loud branch covers the drift (pin
     re-evaluation is the spec's stated response, not a plan item).
  3. The Flathub app one day disappearing from the store (the primary source
     vanishing) — observed by no instrument; the `.deb` fallback exists by
     spec-approved design for exactly that state. Recorded preservation
     exclusion, not a plan item.
- Structural SCs (SC-3 through SC-8) verify through fact-check reads of the
  file, the doc passages, and the final diff — file-fact criteria verified by
  file facts, behavioral criteria by runtime runs, matching each criterion's
  class.

## 8. Status boundary

The plan body carries no status content; implementation state lives in the
pipeline and the issue's validation record
(`.issues/17/audit/validation.yaml`).
