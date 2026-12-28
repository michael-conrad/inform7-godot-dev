# Spec — Submodule origin: repoint inform7-godot from local path to GitHub

Source: developer directives 2026-12-27 ("setup the remote repos", later restated); executes the repoint step `docs/repo-setup.md` already prescribed ("when the parent gains a remote, repoint it once").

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

## Verification evidence (executed 2026-12-27)

- SC-1: executed read-back — `url = git@github.com:michael-conrad/inform7-godot.git` (post-`git submodule set-url`).
- SC-2: executed read-back — origin fetch/push both the GitHub SSH URL.
- R-3: `git submodule status` unchanged — `c0883ff` (verified during the same pass).
- Delivered as parent commit `33f2da5` on `feature/remote-setup` — the branch's original `7a34415` was rebased content-preserving (patch-id identical) onto the fetched trunk tip `b8be300` after PR #3 merged, then pushed with `--force-with-lease`; the rebased commit is the delivery identity at the PR create command. Merged to `main` via PR #4 (merge commit `bc9b4fc`, 2026-12-28).
- SC-3 (executed post-merge 2026-12-28): clean-room clone of hosted `git@github.com:michael-conrad/inform7-godot-dev.git` → `.gitmodules` records the GitHub SSH URL; per-path `git submodule update --init dev/addons/glulxe_gd` (non-recursive) resolved the plugin from GitHub, checked out `c0883ff` (tag `inform7-godot-dev/agents-md-glulxe_gd` displayed in status); `dev/addons/glulxe_gd/addons/glulxe_gd/plugin.cfg` present. No local-disk dependency. All SCs executed green.

## Approach

`git submodule set-url dev/addons/glulxe_gd git@github.com:michael-conrad/inform7-godot.git`, committed alone on a setup branch cut from `main` (change is repo-infrastructure, not AGENTS.md work). Hash-permanence tag for the recorded pointer already created and pushed in the plugin repo (`inform7-godot-dev/agents-md-glulxe_gd` → `c0883ff`, verified on the remote via `git ls-remote --tags`).

## Out of scope

- Plugin repo branch publication / default-branch state (trunk-protection-gated; developer-side seed).
- Plugin-local issue store bootstrap (`local-issues init --adopt`) — gated on plugin `main` existing remotely.
- Remote `main` seeding itself — the developer's gating act (deck trunk-protection: agent never pushes a trunk branch; hook BLOCKED output recorded this session).
