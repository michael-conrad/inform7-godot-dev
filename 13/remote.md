## Intent and Executive Summary

**Problem Statement:** The parent dev project (`dev/`) references the glulxe_gd plugin at `res://addons/glulxe_gd/...`, but the submodule mounts as a full repository whose plugin content is nested one level deeper: on disk the plugin lives at `dev/addons/glulxe_gd/addons/glulxe_gd/` (`plugin.cfg`, `vm/GlulxeVM.gd`, `glk/GlkShim.gd`). That nested layout is exactly what the parent's own setup doc verifies (`docs/repo-setup.md` step 2a checks `dev/addons/glulxe_gd/addons/glulxe_gd/glk/GlkShim.gd`), so the mount is correct and the parent path references are the defect.

**Root Cause / Motivation:** The bootstrap trio was hand-authored pre-provision with plugin paths written as if the submodule root were the plugin directory. Evidence (2026-12-29, headless import during #5's setup):

- `dev/project.godot` `editor_plugins/enabled` lists `res://addons/glulxe_gd/plugin.cfg` — no `plugin.cfg` exists at `dev/addons/glulxe_gd/plugin.cfg` (the submodule repo root carries no Godot plugin surface; its README states the plugin lives at its own `addons/glulxe_gd/`).
- `dev/scripts/dev_player.gd` preloads `res://addons/glulxe_gd/vm/GlulxeVM.gd` and `res://addons/glulxe_gd/glk/GlkShim.gd` — both fail: `SCRIPT ERROR: Parse Error: Preload file … does not exist` on headless import/run (import exit code still 0, so the failure hides behind a green exit).
- `ResourceLoader.exists("res://addons/glulxe_gd/vm/GlulxeVM.gd")` is false in the dev project.

Net effect: the glulxe_gd plugin is never actually loaded/enabled in the parent project, and the M0 wiring smoke cannot boot as shipped.

## Not Included

- Submodule content or pointer changes (this fixes parent surfaces only).
- Story-build pipeline changes (`dev/builds/` paths stay).
- The in-scope wiring correction already landed for #5 (`dev_player.gd` preload paths) is #5's anticipated edge case; this ticket owns the canonical-path decision and the config/doc alignment.

## Requirements

- R-1: The parent dev project SHALL load the glulxe_gd plugin through a resolve path that exists under the documented mount layout (verified by a headless run in which the plugin's scripts load without missing-file errors).
- R-2 (unchanged-behavior): The submodule content, its recorded pointer, and the story-build pipeline (builds under `dev/builds/`) SHALL NOT change as part of this fix.
- R-3 (must-not-happen): The parent SHALL NOT reference plugin files by a path that fails `ResourceLoader.exists`/disk existence under the documented mount layout.
- R-4: `docs/repo-setup.md` (and any sibling doc carrying the divergent claim) SHALL state one consistent mount/resolve convention after the fix.

## Impact

- Consumers: the parent dev project's addon enablement, the M0 wiring smoke (`dev_player.gd`), and every later roadmap phase that instantiates `GlulxeVM`/`GlkShim` from the parent project.
- Risk: low blast radius — parent project files and docs only; no plugin content changes.
- Discovered during: inform7-godot-dev#5 (M0 dev-folder setup), headless-import instrument run, 2026-12-29.

> Full spec and plan artifacts: https://github.com/michael-conrad/inform7-godot-dev/tree/issues-data/13/
> Artifacts pointer (AI-facing, branch-relative): `13/` on the `issues-data` branch.
