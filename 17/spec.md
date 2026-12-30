# Spec — scripts/provision-inform.sh + repo-setup.md toolchain requirement (M0 setup docs)

## 1. Intent and Executive Summary

**Problem Statement.** Two related defects. First, the parent repository has no sanctioned provisioning path for the Inform toolchain: the rig builds the reference interpreter via `scripts/build_reference.sh` into `.tools/ref-terp/bin/`, but the Inform compiler has no equivalent — the roadmap prescribes "build with apt `inform6-compiler`" with no install step, while the developer's toolchain policy (latest Inform 7 as the target source where possible) points at the v10.1.2 distribution, which apt does not carry at all. Second, the parent's authoritative setup document `docs/repo-setup.md` — which the parent AGENTS.md names as "the ordered setup sequence and failure map" — lists no Inform-compiler requirement; a fresh checkout following it reaches the M0 glulxercise step at a missing-toolchain wall, and its failure map's only compiler entry covers the story-build path ("no inform7 CLI and no docker"). The developer's complaint names this: the needed infrastructure install is not part of the roadmap or listed as a project requirement.

**Root Cause / Motivation.** The toolchain requirement lived implicitly in the submodule's roadmap and spec, never as a parent-repo deliverable; the parent rig provisions everything else (Godot, gdmcp, godot_mcp, ref-terp) through scripts but has no Inform counterpart. The developer directed the provisioned route (2026-12-30, "per your recommendation") and, on inspection, the newest-official-build route (the Flathub flatpak — "would not the flatpak version be more recent?", "the versioning clearly indicates the flatpak version is NEWER and more RECENT", "no fucking bitrot excuses"). Motivation: without the script, "everything inform7 latest" is a manual setup every developer must re-derive; with it, the route is one command and takes the newest official build.

**Approach Chosen.** Two deliverables, one change: (1) a new `scripts/provision-inform.sh` — idempotent, provisioning the pinned Inform toolchain from official precompiled binaries: primary source = the Flathub flatpak `com.inform7.IDE` (stable; newest official build — app 2.0.3 as of 2026-12-30, carrying `inform7` 10.1.2 'Krypton' and the bundled `inform6` 6.41), installed user-scope without runtime deps and copied into the gitignored `.tools/inform/`; fallback source = the GitHub v10.1.2 release `.deb` (`inform7-ide_2.0.0-1_amd64.deb`, sha256-pinned) extracted the same way; the script verifies the toolchain version (`inform7 -version` reports 10.1.2) and fails loudly rather than installing wrong or partial artifacts; (2) the `docs/repo-setup.md` additions — a setup-sequence toolchain row naming the provision script as the primary route and apt `inform6-compiler` as the fallback (stating apt carries no inform7 package), a failure-map row for the missing-compiler case with both remedies, and a correction of the story-build wording so the community docker image (legacy 6M62, last pushed 2023-01-14) is not presented as the current-Inform route. Wording keeps consistent with the sibling spec's toolchain statements.

**Alternatives Considered & Why Discarded.**
- *Leave provisioning out; document a manual setup* — discarded: the developer directed the provisioned route ("per your recommendation"); every other tool in the rig is script-provisioned.
- *Provision from apt inside the script* — discarded: apt carries no inform7 package at all, so the target-source route cannot come from apt; its I6 compiler (6.42) remains the documented fallback. (The provisioned bundled inform6 is 6.41 — one toolchain serves both needs; apt's 6.42 is newer than the bundled 6.41 but offers no inform7.)
- *Provision from the GitHub release .deb only* — discarded as primary: the Flathub flatpak is the newer, more recent official build (app 2.0.3 vs 2.0.0; newer compiler rebuilds per BuildID comparison), and the developer directed the newest build; the .deb stays the deterministic fallback because its sha256 is pinnable.
- *Source-build the v10.1.2 tag* — discarded: official precompiled binaries exist and are verified running (the .deb's and the flatpak's CLIs both execute on this box); a source build costs tens of minutes for the same toolchain version.
- *Fold the glulxercise vendoring/baselining into this change* — discarded: M0's own remaining work item; this spec provisions tooling and fixes docs only.

**Key Design Decisions.**
1. Primary source = the Flathub flatpak `com.inform7.IDE` (stable) — the newest official build. The pin is a toolchain-version pin: the script's health check is `inform7 -version` reporting 10.1.2 (Flathub app-wrapper updates that keep the 10.1.2 toolchain are accepted; a wrapper carrying a newer toolchain fails the check loudly and triggers a pin re-evaluation). Tradeoff: the flatpak artifact is not sha-pinnable the way the .deb is — accepted for primary, covered by the .deb fallback.
2. Fallback source = the v10.1.2 release `.deb`, sha256 `2a238e3d2da7b583334cc2cfa4fd88eda6d44b83d8ba8117c0664e0740b6ac40`, used when flatpak is unavailable or the primary fails. Tradeoff: an older official build (2.0.0) — accepted as the deterministic backstop.
3. Idempotency and fail-loud mechanics follow the `scripts/provision-godot.sh` precedent with one stated divergence: health check on a healthy pinned build → no-op; on an already-provisioned wrong build → restore by re-provisioning (exit 0 — the precedent's mismatch-restore path); the install-time version check on the staged copy → nonzero exit before the install finalizes (a wrong-toolchain artifact is never installed — R-2's refusal mandate); staging + atomic move; sha256 refusal on the .deb path. Tradeoff: none for the stated problem.
4. Artifacts stay gitignored and never shipped — the compiler is an offline fixture-producer only (AGENTS.md rule; `.gitignore` line 2). Tradeoff: fresh checkouts pay the provisioning once — accepted, matching ref-terp.
5. Requirement-level wording in repo-setup.md (row + failure-map entry), detail pointing at the submodule spec. Tradeoff: the parent doc stays a map, not a guide — matching its stated role.

**User Intent / Original Prompt.** Developer statements, quoted verbatim and dated (filing session, 2026-12-30):
- "so your roadmap is defective as I can't follow it then nor can you as the needed infrastructure install is not a part of the roadmap or listed as a project requirement"
- "this is non-sensical to me. fix the roadmap. provide the info on what is needed from apt."
- "it is preferred that everything be inform7 latest"
- "where possible"
- "as that is our target source"
- "can the needed tooling be provisioned in the repo ignored .tools/ setup?"
- "per your recommendation"
- "is it not possible to retrieve the needed deb packages or other official builds and use the precompiled binaries?"
- "would not the flatpak version be more recent?"
- "the versioning clearly indicates the flatpak version is NEWER and more RECENT"
- "no fucking bitrot excuses"

Observed failures (2026-12-30): `docs/repo-setup.md` carries no Inform-toolchain requirement in its ordered sequence or failure map; its story-build row presents the community docker image as the current-Inform route while the image carries legacy 6M62 (fetched Dockerfile evidence); `scripts/build_story.sh` prefers a PATH `inform7` CLI and falls back to that same stale image (read in session 2026-12-30).

## 2. Not Included

- `scripts/build_story.sh` re-wiring to the provisioned CLI — recorded observation, its own change (the script checks PATH `inform7`; `.tools/inform/bin/` is not on PATH).
- AGENTS.md toolchain wording — recorded observation, unchanged (its "local inform7 CLI or docker" line stays true under provisioning; the docker staleness is recorded here).
- Toolchain installation on any machine outside the script (the flatpak install the script performs is user-scoped and only copies files into `.tools/inform/`).
- The submodule roadmap/spec fixes — sibling spec `michael-conrad/inform7-godot#13` (filed first).
- glulxercise vendoring/baselining — M0's own remaining work item.
- The provision-godot.sh / build_reference.sh scripts — untouched (precedent only).

## 3. Requirements

- R-1 (SHALL): `scripts/provision-inform.sh` SHALL exist in the parent repo and SHALL provision the pinned Inform toolchain from official precompiled binaries: primary source = the Flathub flatpak `com.inform7.IDE` (stable), installed user-scope without runtime deps (`flatpak install --user --no-deps`), its compiler binaries (`libexec/inform7-ide/inform7`, `inform6`, `inblorb`) and share material copied into the gitignored `.tools/inform/`; fallback source = the v10.1.2 release `.deb` (sha256 `2a238e3d2da7b583334cc2cfa4fd88eda6d44b83d8ba8117c0664e0740b6ac40`), extracted and copied the same way. [developer: "per your recommendation"; "the versioning clearly indicates the flatpak version is NEWER and more RECENT"]
- R-2 (SHALL): the script SHALL implement the health-check state machine explicitly, with every branch named here: (a) healthy pinned build present (`.tools/inform/bin/inform7` reports "10.1.2") → no-op; (b) already-provisioned wrong build present → restore by re-provisioning to the pinned version, exit 0; (c) the install-time version check on the staged copy fails → nonzero exit before the install finalizes (a wrong-toolchain artifact is never installed); (d) download or sha256 verify fails (the .deb path SHALL verify the asset sha256 before extracting) → nonzero exit, no install; and all installs use a staging + atomic-move per the `scripts/provision-godot.sh` precedent. [repo precedent: provision-godot.sh health-check/mismatch-restore/atomic-install mechanics]
- R-3 (SHALL NOT): the script SHALL NOT commit, push, or ship compiler artifacts — nothing under `.tools/` enters git (`.gitignore` line 2), and the compiler remains an offline fixture-producer only. [AGENTS.md: "offline build step only, never shipped"]
- R-4 (SHALL): `docs/repo-setup.md`'s ordered setup sequence SHALL include the Inform toolchain requirement — primary route: provision via `scripts/provision-inform.sh` (pinned v10.1.2 into `.tools/inform/bin/`); fallback: `sudo apt install inform6-compiler` — and SHALL state that apt carries no inform7 package. [developer: "not listed as a project requirement"; "provide the info on what is needed from apt."]
- R-5 (SHALL): repo-setup.md's failure map SHALL gain a row for the missing-compiler case carrying both routes' remedies. [developer complaint: the failure map covers only the story-build path]
- R-6 (SHALL): the added wording SHALL agree with the submodule roadmap's toolchain statements (sibling spec `michael-conrad/inform7-godot#13`). [single toolchain policy]
- R-7 (SHALL NOT): repo-setup.md SHALL NOT present the community docker image as the current-Inform route; where the image is named, it SHALL be marked legacy 6M62 (2023). [observed failure: "current-Inform route … community docker image" vs the image's 6M62 content]
- R-8 (preservation, SHALL NOT): no other repo-setup.md content SHALL change beyond the edits R-4–R-7 require, and no other script SHALL change (`build_story.sh`, `provision-godot.sh`, `build_reference.sh` untouched). [scope preservation]

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | `scripts/provision-inform.sh` runs to completion on this box and the provisioned toolchain is present: exit 0, `.tools/inform/bin/inform7`, `.tools/inform/bin/inform6`, `.tools/inform/bin/inblorb` present and executable, `.tools/inform/bin/inform7 -version` prints "10.1.2", and the copied share material is present under `.tools/inform/` (the Inter kits directories non-empty) | behavioral | run `scripts/provision-inform.sh` from the repo root; observe exit code, the three files' presence and exec bit, the version output, and the share-material tree |
| SC-2 | The script is idempotent: a second run with the healthy artifacts present exits 0 without re-provisioning (its no-op path observable in the output) | behavioral | run the script again; observe the no-op output and exit 0 |
| SC-3 | The script's content: primary source = Flathub flatpak `com.inform7.IDE` via user-scoped `--no-deps` install; fallback = the pinned .deb with the R-1 sha256 verified before extraction; the version check pins 10.1.2 and its failure branch runs on the staged copy with a nonzero exit before the install finalizes (a wrong-toolchain artifact is never installed); the script's own artifact writes land only under `.tools/inform/` (the flatpak package-manager store under `~/.local/share/flatpak` is the flatpak mechanism's own user-scoped location, not the script's artifact destination), and the copy includes the share material; the staging + atomic-move install per the provision-godot.sh precedent; nonzero exit on download/verify failure; no git add/commit/push anywhere | structural | read `scripts/provision-inform.sh`; verify each named element |
| SC-4 | repo-setup.md's setup sequence carries the toolchain row: the provision-script primary route (v10.1.2, `.tools/inform/bin/`), the apt fallback with its install command, and the no-inform7-in-apt statement | structural | read `docs/repo-setup.md`; verify the row and each named element |
| SC-5 | repo-setup.md's failure map carries the missing-compiler row with both routes' remedies | structural | read the failure map; verify the row and both remedies |
| SC-6 | repo-setup.md's toolchain wording matches the sibling spec's mandated wording — `michael-conrad/inform7-godot#13`'s R-2/SC-1/SC-2/SC-4 elements (provision-script route, v10.1.2, install commands) | structural | read `docs/repo-setup.md` and the sibling's `dev/addons/glulxe_gd/.issues/13/spec.md`; compare the statements |
| SC-7 | repo-setup.md no longer presents the docker image as current-Inform; it is marked legacy 6M62 where named | structural | read the file; verify the story-build wording |
| SC-8 | The scoped diff touches only `scripts/provision-inform.sh` and `docs/repo-setup.md`'s named passages; `build_story.sh`, `provision-godot.sh`, `build_reference.sh`, and the rest of repo-setup.md are unchanged | structural | read the diff hunks; verify each hunk lies in the named surfaces |
| SC-9 | The restore branch (R-2(b)): with a wrong-version build present in `.tools/inform/`, the script re-provisions it to the pinned version and exits 0 | behavioral | place a wrong-version `inform7` in `.tools/inform/bin/` (a dummy executable that is not the pinned build), run the script, observe the re-provisioning output, exit 0, and `.tools/inform/bin/inform7 -version` printing "10.1.2" after the run |

## 5. Dependencies

- **Reference:** sibling spec `michael-conrad/inform7-godot#13` (submodule roadmap/toolchain doc fix, filed first). **Relationship:** SC-6's wording-consistency source — the comparison source is the sibling's spec artifact (filed and validated); the sibling's implementation landing is not a precondition for this check. The sibling's docs name this spec's script as the provisioning route. **Status:** satisfied.
- **Reference:** latest-I7 toolchain research findings — dispatch `ses_d387b6d7cffeKJlfWodJcEl9kc`, fetched 2026-12-30. **Relationship:** source of the toolchain facts R-1/R-4 assert. **Status:** satisfied.
- **Reference:** local inspection of both official binary packages (`.deb` extracted; flatpak installed user-scope and inspected) — 2026-12-30. **Relationship:** the R-1 source-mechanics facts. **Status:** satisfied.
- **Reference:** `scripts/provision-godot.sh` (idempotency/pinning precedent). **Relationship:** the mechanics R-2 names; read in session 2026-12-30. **Status:** satisfied.
- **Reference:** prerequisites on this box: flatpak (/usr/bin/flatpak), dpkg-deb, curl, gcc 15.2.0, make, git — present (verified 2026-12-30). **Relationship:** the provisioning mechanics' prerequisites. **Status:** satisfied.

## 6. Traceability

| Requirement | Verified by |
|---|---|
| R-1 | SC-1, SC-3 |
| R-2 | SC-2, SC-3, SC-9 |
| R-3 | SC-3 |
| R-4 | SC-4 |
| R-5 | SC-5 |
| R-6 | SC-6 |
| R-7 | SC-7 |
| R-8 | SC-8 |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| `docs/repo-setup.md` | corpus | this repo | read in session 2026-12-30 |
| parent AGENTS.md (setup-doc naming; never-shipped rule) | corpus | this repo | read in session 2026-12-30 |
| `scripts/provision-godot.sh` | corpus | this repo | read in full in session 2026-12-30 (pins, health checks, staging + atomic move, fail-loud exits) |
| `scripts/build_story.sh` | corpus | this repo | read in full in session 2026-12-30 (PATH inform7 preference; docker fallback to the stale image) |
| `docs/roadmap/README.md` (submodule) | corpus | sibling repo | read in session 2026-12-30 |
| `apt-cache policy inform6-compiler inform6-library cheapglk glulxe`; `apt-cache search inform7|inform6|glulx|cheapglk` | log | local probe | bounded shell run 2026-12-30: inform6-compiler candidate 6.42-1build1 not installed; inform6-library 6.12.6; no inform7 package; cheapglk unpackaged (policy and search empty); glulxe candidate 0.6.1-1build1 |
| `https://api.github.com/repos/ganelson/inform/releases/latest` + asset list for v10.1.2 | online | GitHub API | fetched 2026-12-30: v10.1.2 (2022-08-31); `.deb` 12,022,004 bytes; `.flatpakref` pointing at Flathub `com.inform7.IDE` |
| `https://raw.githubusercontent.com/ganelson/inform/master/README.md` | online | GitHub | fetched 2026-12-30: source build produces inform7 CLI + bundled inform6 (the source route, not used — official binaries preferred) |
| official v10.1.2 `.deb` (`inform7-ide_2.0.0-1_amd64.deb`) | online + log | GitHub release asset + local inspection | downloaded 2026-12-30; sha256 `2a238e3d2da7b583334cc2cfa4fd88eda6d44b83d8ba8117c0664e0740b6ac40`; `dpkg-deb -x` → CLIs at `usr/lib/x86_64-linux-gnu/inform7-ide/`: `inform7` "version 10.1.2 'Krypton' (29 August 2022)", `inform6` "Inform 6.41 for Linux (22nd July 2022)", `inblorb`; all ELF x86-64, run on this box |
| Flathub `com.inform7.IDE` (stable) | online + log | Flathub API + local install inspection | appstream queried 2026-12-30: app version 2.0.3, newest official build; release notes app-level fixes; the 2.0.0 note states "corresponding to Inform 10.1.2". `flatpak install --user --no-deps` 2026-12-30: binaries at `files/libexec/inform7-ide/` report the same toolchain versions (inform7 10.1.2 'Krypton', inform6 6.41) with different BuildIDs from the .deb's (newer rebuilds); Inter kits byte-identical to the .deb's; styles differ (app cosmetics) |
| alanbchristie/inform-compiler Dockerfile + Docker Hub tags | online | Docker Hub | fetched 2026-12-30: 6M62, last pushed 2023-01-14 |

## 8. Cost Frame

- SC-1: acting = one ~14 MB flatpak app download (user-scoped, no runtime) + file copy, seconds-to-minutes once. Skipping = unverified provisioning; the roadmap's primary route would name a script nobody has run.
- SC-2: acting = a seconds-long second run. Skipping = the no-op path unverified; a non-idempotent script re-provisions on every invocation.
- SC-3–SC-8: acting = bounded reads of two files. Skipping = an unpinned or git-mutating script, or setup docs that re-ship the wall the developer hit.
- SC-9: acting = one restore run after planting a dummy wrong-version binary (minutes). Skipping = the restore branch unverified; a script that fails to re-provision a wrong build passes the rest of the set.

## 9. Edge Cases

- **No network** — Condition: the flatpak app download (or the .deb download on the fallback path) fails. Expected: nonzero exit naming the failed download; no partial install. Resolution: staging + atomic-move (no artifact lands unless verification succeeded).
- **sha256 mismatch (.deb fallback)** — Condition: the downloaded .deb's hash differs from the pin. Expected: the script refuses to install and exits nonzero. Resolution: the provision-godot.sh refusal precedent.
- **Flathub serves a newer wrapper carrying the same toolchain** — Condition: a 2.0.4-style update keeps `inform7` 10.1.2. Expected: the version check passes; the script no-ops or re-provisions identically. Resolution: accepted by the version pin (KDD 1).
- **Flathub serves a wrapper carrying a newer toolchain** — Condition: the installed `inform7` reports something other than 10.1.2. Expected: the health check fails loudly and the pin is re-evaluated before implementation proceeds (newer stable = re-pin, docs follow). Resolution: revise R-1's pin in place, recorded in the validation record and re-validated, before implementation; SC-1/SC-2 then run against the revised pin.
- **flatpak CLI absent** — Condition: `command -v flatpak` fails. Expected: the script falls back to the .deb route. Resolution: the R-1 fallback ladder.
- **Already provisioned, wrong version** — Condition: `.tools/inform/bin/` holds a different build. Expected: the health check detects the mismatch and re-provisions (the provision-godot.sh mismatch-restore path), verified by SC-9. Resolution: health check compares the pin.
- **apt fallback drift** — Condition: apt package versions differ from the pinned figures at implementation time. Expected: the pins are re-verified against live apt facts before implementation begins. Resolution: revise the affected passages in place with the re-verified facts — the Documentation Sources apt row and any R-4/SC-4 wording that names apt versions — recorded in the validation record and re-validated; implementation then follows the revised criteria.
- **Docker image gains a 10.x tag upstream** — Condition: the image is updated before implementation. Expected: the story-build wording's facts are re-verified before implementation begins. Resolution: revise the affected criterion elements in place with the re-verified facts, recorded in the validation record and re-validated; implementation then follows the revised criteria.
- **Sibling wording drift** — Condition: the submodule spec's toolchain wording changes during approval. Expected: SC-6 re-syncs to it. Resolution: the revision flows through this record in the same workflow.

## 10. Completion gate

Every success criterion SC-1–SC-9 passes before the deliverable is complete; partial implementation is not permitted.

🤖 Co-authored with AI: build (deepseek-v4-pro)
