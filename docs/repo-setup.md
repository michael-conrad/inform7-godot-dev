# Repo setup & submodule-import spec — inform7-godot-dev

The ordered sequence for standing this parent dev-repo up and importing the
`inform7-godot` plugin submodule. Each step carries its **verification evidence**; do not
skip a verification.

## Sequence

| # | Step | Command | Verification |
|---|------|---------|--------------|
| 1 | **Clone parent** | `git clone <parent-url> informat7-godot-dev && cd inform7-godot-dev` | `git submodule status` shows `dev/addons/glulxe_gd` at a commit |
| 2 | **Import submodule** (first time) | `git submodule add <inform7-godot-url> dev/addons/glulxe_gd` | `.gitmodules` has the entry; `git submodule status` shows plugin main |
| 2a | Clone-mode import (later machines) | `git submodule update --init dev/addons/glulxe_gd` | submodule files exist: `dev/addons/glulxe_gd/glk/GlkShim.gd` (the submodule's repo root **is** the plugin directory — post-#6 layout — so `res://addons/glulxe_gd/...` resolves directly through the mount) |
| 2b | **Deck checkout** (non-tracked sub-repo, recommended) | `git clone https://github.com/michael-conrad/.opencode.git .opencode` | `git -C .opencode status -sb` clean on `main`; `skills/godot/SKILL.md` present; parent ignores it (`git status --porcelain \| grep -c opencode` = 0). Deck updates: `git -C .opencode pull` |
| 3 | **Provision engine tooling** | `scripts/provision-godot.sh` | prints `godot: provisioned`, `gdmcp: provisioned`, `godot_mcp: provisioned`; `.godotengine/Godot_v4.8-stable_linux.x86_64 --version` → `4.8.stable…` |
| 3a | **Provision Inform toolchain** (offline compiler) | `scripts/provision-inform.sh` | `.tools/inform/bin/inform7 -version` → `inform7 version 10.1.2`; `.tools/inform/bin/inform6`, `.tools/inform/bin/inblorb` present. Toolchain: latest Inform 7 stable (v10.1.2), provisioned by the parent's `scripts/provision-inform.sh` into the gitignored `.tools/inform/bin/` — the target-source route. Fallback: `sudo apt install inform6-compiler` (apt carries no inform7 package) |
| 4 | **Story build** (offline compiler) | `scripts/build_story.sh "dev/test/games/disenchantment-bay/Disenchantment Bay.i7" disenchantment-bay` | `dev/builds/disenchantment-bay.ulx` exists and is ~550 KB of Glulx bytecode (current-Inform route: the provisioned `.tools/inform/bin/inform7` from step 3a; the community docker image is legacy 6M62 (2023), not the current route; the adopted sample is the Inform distribution's own `Disenchantment Bay` — provenance and terminal shape in `dev/test/games/disenchantment-bay/README.md`) |
| 5 | **Headless harness** (M1+) | `scripts/run_tests.sh` | turn-diff oracle runs; M0 = deliberate `quit(2)` stub |
| 6 | **Editor/MCP session** (authoring mandate) | `./launch.sh --editor-only` | `MCP service reachable at http://127.0.0.1:9080`; gdmcp CLI can route editor work |

## First-time-add note (this machine)

The initial add was done with a **local absolute path** before any remote existed:

```
git submodule add /home/muksihs/git/inform7-godot dev/addons/glulxe_gd
```

Recorded in `.gitmodules` as `url = /home/muksihs/git/inform7-godot`. When the parent gains
a remote, repoint it once:

```sh
git submodule set-url dev/addons/glulxe_gd <real-inform7-godot-url>
```

## Failure map

| Symptom | Cause / fix |
|---|---|
| `godot: present but not 4.8-stable — restoring` | stale/mismatched binary; script restores atomically; nothing to do |
| `sha256 mismatch … refusing to install` | upstream asset changed or corrupted download — do not override; re-verify against docs/godotengine-directory.md record first |
| `godot_mcp: cloning failed` | use `PLUGIN_LOCAL_SOURCE=<dir-with-plugin.cfg>` vendored copy (e.g. the numbers game's `…/mukunum-akisuwok-mayuk/addons/godot_mcp`), or manual clone into `dev/addons/godot_mcp` |
| MCP not reachable after `launch.sh` 45 s | editor still booting (slow import) or plugin disabled — check Godot editor plugin panel; gdmcp calls fail until `:9080` answers |
| `no inform7 CLI and no docker` | provision the toolchain — primary: `scripts/provision-inform.sh` (pins latest Inform 7 stable, v10.1.2, into the gitignored `.tools/inform/bin/`); fallback: `sudo apt install inform6-compiler` (apt carries no inform7 package). The compiler is an **offline build step only**, never shipped |
| Submodule dirty after plugin dev | commit inside the submodule repo, then commit the parent's gitlink bump |

## Boundaries (already enforced by `.gitignore` + AGENTS.md)

- No Godot project files from the plugin side: the plugin repo carries none; parent owns `dev/project.godot`.
- Never commit: `.godotengine/`, `.tools/`, `.godot-home/`, `dev/builds/`, `dev/addons/godot_mcp/` (provisioned, pinned v1.0.8).
