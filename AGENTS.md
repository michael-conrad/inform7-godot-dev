# AGENTS.md — inform7-godot-dev (parent dev-repo for the inform7-godot plugin)

Purpose: actual development of the pure-GDScript Glulx runtime plugin (`addons/glulxe_gd`, the
`inform7-godot` **submodule**) inside a vendored Godot 4.8-stable environment. The game-tooling
layer is **adapted from mukunum-akisuwok-mayuk** (the numbers game) — provenance decisions in
NOTICE.md, mechanics in docs/godotengine-directory.md.

## Session floor

1. Read this file at every session start.
2. The **`.opencode/` deck checkout** is a non-tracked sub-repo of the shared agent deck
   (`github.com/michael-conrad/.opencode`, branch `main`) — **read-only for this repo's work**:
   floor-level function (skills incl. the shared `godot` card, hooks, session-init/tooling)
   lives there; deck changes go through the deck's own governance, never from here. Start from
   `.opencode/AGENTS.md` for the floor.
3. Roadmap work follows the submodule's `docs/roadmap/` — a phase is done only when its
   **acceptance gate passes** (transcript/resource diff against the reference interpreter),
   mirroring the numbers game's gate-check discipline.
4. Engine tooling: see the **Engine tooling** section below; `docs/godotengine-directory.md`
   is the authoritative record for pins, downloads, and procedures.

## Engine tooling (adapted, numbers-game lineage)

- `bash scripts/provision-godot.sh` — idempotent: vendored **Godot 4.8-stable** editor binary
  (`.godotengine/`, sha256-verified), **gdmcp CLI 1.0.8** (`.tools/gdmcp/bin/`), and the
  **godot_mcp editor plugin 1.0.8** (`dev/addons/godot_mcp/`). All gitignored artifacts.
- `./launch.sh` — engine launcher: co-processes the editor + MCP service (loopback **:9080**),
  session-fenced, Xvfb-default, idempotent (adopts a running editor). `--editor-only` /
  `--no-opencode` / `LAUNCH_DISPLAY=live` semantics identical to the numbers game.
- **gdmcp-primary rule**: the gdmcp CLI is the primary agent interaction path with the editor.
  **Authoring mandate**: Godot file/scene/project-config edits go through the gdmcp route
  (launch → MCP), never around it. Exception: the committed bootstrap trio
  (`dev/project.godot`, `dev/scenes/dev_main.tscn`, `dev/scripts/dev_player.gd`) was
  hand-authored pre-provision, provenance-noted; further edits route through MCP.
- Headless work: `scripts/godot.sh` (isolated editor home, XDG-scoped — session-resource hygiene
  from the numbers game: an editor instance is never an idle fixture; stop it or hand it off).
- Headless **audio**: when M5 sound tests land, headless runs use an explicit real audio
  route (never the dummy driver) — numbers game SOP, adopted.
- Tri-point pinning: binary filename ↔ `dev/project.godot` features ↔ docs/godotengine-directory.md.
  Bump all three; re-test launcher + harness after any engine bump.

## Repo layout

- `dev/` — the Godot project (parent-owned): `project.godot`, `scenes/`, `scripts/`, `builds/` (gitignored).
- `dev/addons/glulxe_gd/` — **the plugin submodule**. All plugin work happens in the submodule's
  repo, committed there, not in the parent.
- `dev/addons/godot_mcp/` — provisioned plugin (gitignored, pinned v1.0.8).
- `scripts/` — tooling. `test/builds/` artifact rule: story builds land in `dev/builds/` (gitignored).
- `.godotengine/`, `.tools/`, `.godot-home/` — provisioned/never-committed.

## Boundaries

- `.opencode/` — **non-tracked sub-repo** (deck checkout; gitignored). Its content is governance-owned by
  the deck repo; never commit, never hand-edit — deck updates arrive by its own maintenance (`git -C .opencode pull`).
- Never commit provisioned binaries, story build artifacts, or editor caches.
