## Problem

`.gitmodules` recorded the plugin submodule's origin as a local absolute path (`/home/muksihs/git/inform7-godot`) — a first-add artifact from one workstation (documented in `docs/repo-setup.md`'s first-time-add note). Fresh clones could not resolve the plugin; the workspace carried a single-disk dependency. Hazard class filed upstream as michael-conrad/.opencode#2887 (HD cross-links forbidden absent special developer instruction).

## Scope

Parent-repo `.gitmodules` url and the submodule checkout's effective origin. No gitlink movement.

## Requirements

- R-1: Tracked `.gitmodules` SHALL record `git@github.com:michael-conrad/inform7-godot.git` for `dev/addons/glulxe_gd`.
- R-2: The submodule checkout's effective origin SHALL equal R-1's URL.
- R-3 (unchanged-behavior): the recorded gitlink SHALL stay `c0883ff` — no pointer move rides this change.
- R-4 (must-not): no local-filesystem cross-link SHALL remain in tracked config.

## Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | `.gitmodules` url == the GitHub SSH URL | structural | config read-back (`cat .gitmodules`) |
| SC-2 | Submodule checkout origin == the GitHub SSH URL | structural | `git -C dev/addons/glulxe_gd remote -v` |
| SC-3 | Fresh parent clone + `git submodule update --init` resolves the plugin from GitHub | behavioral | clean-room clone test against the hosted trunk — PENDING (requires developer-seeded remote `main` and plugin branch publication; recorded open, not waivable) |

## Out of scope

- Plugin repo branch publication / default-branch state (trunk-protection-gated; developer-side seed).
- Plugin-local issue store bootstrap (`local-issues init --adopt`) — gated on plugin `main` existing remotely.
- Remote `main` seeding itself — the developer's gating act (deck trunk-protection: agent never pushes a trunk branch; hook BLOCKED output recorded this session).

## Approach

`git submodule set-url dev/addons/glulxe_gd git@github.com:michael-conrad/inform7-godot.git`, committed alone on a setup branch cut from `main` (change is repo-infrastructure, not AGENTS.md work). Hash-permanence tag for the recorded pointer already created and pushed in the plugin repo (`inform7-godot-dev/agents-md-glulxe_gd` → `c0883ff`, verified on the remote via `git ls-remote --tags`).

> Full spec and plan artifacts: https://github.com/michael-conrad/inform7-godot-dev/tree/issues-data/2/
> Artifacts pointer (AI-facing, branch-relative): `2/` on the `issues-data` branch.
