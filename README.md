# inform7-godot-dev — parent development repo

Development environment for the **inform7-godot** plugin (pure-GDScript Glulx runtime:
Inform 7 story files with text, **graphics**, and **sound** in Godot 4). The plugin is the
**submodule** mounted at `dev/addons/glulxe_gd/`; this repo owns the Godot project, the
vendored engine, and the tooling.

## Quickstart

```sh
git submodule update --init dev/addons/glulxe_gd       # mount the plugin (dev/addons/glulxe_gd)
scripts/provision-godot.sh                    # vendored Godot 4.8-stable + gdmcp CLI + godot_mcp plugin
scripts/build_story.sh "dev/test/games/disenchantment-bay/Disenchantment Bay.i7" disenchantment-bay
./launch.sh --editor-only                     # editor + MCP service (loopback :9080)
# or headless:
scripts/run_tests.sh                          # turn-diff harness entry (M1+)
```

## What lives here (and what doesn't)

| Path | Role |
|---|---|
| `dev/` | parent-owned Godot project (scenes, `project.godot`, `builds/`) |
| `dev/addons/glulxe_gd/` | **the plugin** (submodule → `inform7-godot`) — plugin work happens in that repo |
| `dev/addons/godot_mcp/` | provisioned editor plugin (v1.0.8, gitignored) |
| `.godotengine/`, `.tools/gdmcp/` | vendored engine + CLI (gitignored, pinned) |
| `scripts/` | provision / launch / build-story / build-reference / run-tests |
| `docs/godotengine-directory.md` | authoritative pins + tri-point version rule + lifecycle SOP |
| `docs/engine-reference/` | version-verified engine reference cards (add as touched) |

Engine/tooling layer adapted from **mukunum-akisuwok-mayuk** — see NOTICE.md for the
adoption ledger (what was inherited verbatim, what was rewired for this repo).

## Version pins

- Godot **4.8-stable** (upstream latest stable, 2026-12-10; sha256-verified at provision)
- gdmcp / godot_mcp **1.0.8** (Godot-MCP-Native)
- Plugin roadmap + example test game: `inform7-godot` submodule docs.
