# Spec — repo-setup.md: add the Inform toolchain requirement to the ordered setup sequence and failure map

## 1. Intent and Executive Summary

**Problem Statement.** The parent repository's authoritative setup document — `docs/repo-setup.md`, which the parent AGENTS.md names as "the ordered setup sequence and failure map" — lists no Inform-compiler requirement. Following its sequence from a fresh checkout, the M0 glulxercise step reaches a missing-toolchain wall; the failure map's only compiler entry covers "no inform7 CLI and no docker" (the story-build path), never the suite-build compiler. The developer's complaint names this defect: the needed infrastructure install is not part of the roadmap or listed as a project requirement.

**Root Cause / Motivation.** repo-setup.md was authored around the Godot/submodule provisioning sequence; the Inform toolchain requirement lived in the submodule's roadmap and spec without being reflected in the parent's setup sequence and failure map. Motivation: the developer attempted to follow the documented chain and hit the wall; the parent's setup doc must carry the project's toolchain requirement to be followable.

**Approach Chosen.** Add to `docs/repo-setup.md`: (1) a toolchain step in the ordered setup table naming the target source — latest Inform 7 stable (v10.1.2, `ganelson/inform`) source build producing the inform7 CLI and the bundled inform6 — and the apt fallback (`sudo apt install inform6-compiler`, 6.42), stating that apt carries no inform7 package; (2) a corresponding failure-map row for the missing-suite-compiler case carrying both routes' remedies; (3) correct the story-build route wording so the community docker image is not presented as the current-Inform route (it carries legacy 6M62, last pushed 2023-01-14). The wording keeps consistent with the sibling spec's toolchain statements.

**Alternatives Considered & Why Discarded.**
- *Leave repo-setup.md alone and put everything in the roadmap* — discarded: the developer's complaint names the project-requirement listing as the defect; the parent doc is the authoritative setup surface.
- *Full toolchain guide in repo-setup.md* — discarded: the submodule's `docs/spec/glulxercise.md` owns toolchain detail; the parent doc carries the requirement and points at it.
- *Re-pin `scripts/build_story.sh` away from the stale docker image in this change* — discarded: a script-behavior change is a separate concern and its own cycle; this spec corrects documentation only.

**Key Design Decisions.**
1. Requirement-level wording: one setup row, one failure-map row, one story-build wording correction; detail points at the submodule spec. Tradeoff: the parent doc stays a map, not a guide — accepted, matching its stated role.
2. Consistency with the sibling spec's toolchain wording (same versions, same routes) — SC-3 gates it. Tradeoff: a cross-repo agreement to maintain — accepted, one toolchain policy.

**User Intent / Original Prompt.** Developer statements, quoted verbatim and dated (filing session, 2026-12-30):
- "so your roadmap is defective as I can't follow it then nor can you as the needed infrastructure install is not a part of the roadmap or listed as a project requirement"
- "this is non-sensical to me. fix the roadmap. provide the info on what is needed from apt."
- "it is preferred that everything be inform7 latest"
- "where possible"
- "as that is our target source"

Observed failure (2026-12-30): `docs/repo-setup.md` carries no Inform-toolchain requirement in its ordered sequence or failure map, and its story-build row presents the community docker image as the current-Inform route while the image carries legacy 6M62 (fetched Dockerfile evidence).

## 2. Not Included

- `scripts/build_story.sh` re-pinning (stale docker fallback) — recorded observation; its own change.
- AGENTS.md toolchain wording — recorded observation; unchanged.
- Toolchain installation on any machine.
- The submodule roadmap/spec fixes — sibling spec `michael-conrad/inform7-godot#13` (filed first).

## 3. Requirements

- R-1 (SHALL): `docs/repo-setup.md`'s ordered setup sequence SHALL include the Inform toolchain requirement — target source (latest Inform 7 stable, v10.1.2, source build producing the inform7 CLI and the bundled inform6) and the apt fallback (`sudo apt install inform6-compiler`) — and SHALL state that apt carries no inform7 package. [developer: "not listed as a project requirement"; "provide the info on what is needed from apt."]
- R-2 (SHALL): repo-setup.md's failure map SHALL gain a row for the missing-suite-compiler case carrying both routes' remedies. [developer complaint: the failure map covers only the story-build path]
- R-3 (SHALL): the added wording SHALL agree with the submodule roadmap's toolchain statements (sibling spec `michael-conrad/inform7-godot#13`). [single toolchain policy]
- R-4 (SHALL NOT): repo-setup.md SHALL NOT present the community docker image as the current-Inform route; where the image is named, it SHALL be marked legacy 6M62 (2023). [observed failure: "current-Inform route … community docker image" vs the image's 6M62 content]
- R-5 (preservation, SHALL NOT): no other repo-setup.md content SHALL change beyond the edits R-1–R-4 require (the Godot provisioning sequence, submodule steps, and the rest stay as they are). [scope preservation]

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | repo-setup.md's setup sequence carries the toolchain row: the I7 target-source route (v10.1.2, source build), the apt fallback with its install command, and the no-inform7-in-apt statement | structural | read `docs/repo-setup.md`; verify the row and each named element |
| SC-2 | repo-setup.md's failure map carries the missing-compiler row with both routes' remedies | structural | read the failure map; verify the row and both remedies |
| SC-3 | repo-setup.md's toolchain wording matches the submodule roadmap's (routes, version, install command) | structural | read `docs/repo-setup.md` and the submodule's `docs/roadmap/README.md`; compare the statements |
| SC-4 | repo-setup.md no longer presents the docker image as current-Inform; it is marked legacy 6M62 where named | structural | read the file; verify the story-build wording |
| SC-5 | The scoped diff touches only `docs/repo-setup.md` and only the named passages | structural | read the diff hunks; verify each hunk lies in the named passages |

## 5. Dependencies

- **Reference:** sibling spec `michael-conrad/inform7-godot#13` (submodule roadmap/toolchain doc fix, filed first). **Relationship:** SC-3's wording-consistency source. **Status:** satisfied.
- **Reference:** latest-I7 toolchain research findings — dispatch `ses_d387b6d7cffeKJlfWodJcEl9kc`, fetched 2026-12-30. **Relationship:** source of the toolchain facts R-1/R-4 assert. **Status:** satisfied.

## 6. Traceability

| Requirement | Verified by |
|---|---|
| R-1 | SC-1 |
| R-2 | SC-2 |
| R-3 | SC-3 |
| R-4 | SC-4 |
| R-5 | SC-5 |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| `docs/repo-setup.md` | corpus | this repo | read in session 2026-12-30 |
| parent AGENTS.md (setup-doc naming) | corpus | this repo | read in session 2026-12-30 |
| `docs/roadmap/README.md` (submodule) | corpus | sibling repo | read in session 2026-12-30 |
| `apt-cache policy inform6-compiler`; `apt-cache search inform7` | log | local probe | bounded shell run 2026-12-30: 6.42 candidate not installed; no inform7 package |
| `https://api.github.com/repos/ganelson/inform/releases/latest` | online | GitHub API | fetched 2026-12-30: v10.1.2 (2022-08-31) |
| `https://raw.githubusercontent.com/ganelson/inform/master/README.md` | online | GitHub | fetched 2026-12-30: source build produces inform7 CLI + bundled inform6 |
| alanbchristie/inform-compiler Dockerfile + Docker Hub tags | online | Docker Hub | fetched 2026-12-30: 6M62, last pushed 2023-01-14 |

## 8. Cost Frame

- SC-1–SC-4: acting = bounded reads of one or two doc files (minutes, no risk). Skipping = the setup chain re-ships the wall the developer hit, and the false "current-Inform" docker wording stands.
- SC-5: acting = reading the diff hunks. Skipping = scope bleed into the provisioning sequence the change does not authorize.

## 9. Edge Cases

- **Docker image gains a 10.x tag upstream** — Condition: the image is updated before implementation. Expected: the implementer re-checks Docker Hub and words the doc to the then-current facts. Resolution: re-fetch the Hub tags, update wording.
- **Sibling spec's toolchain wording changes during approval** — Condition: the developer revises the submodule spec's routes or version. Expected: this spec's SC-3 re-syncs to it. Resolution: the revision flows through this record in the same workflow (targeted revision, re-validation).

## 10. Completion gate

Every success criterion SC-1–SC-5 passes before the deliverable is complete; partial implementation is not permitted.

🤖 Co-authored with AI: build (deepseek-v4-pro)
