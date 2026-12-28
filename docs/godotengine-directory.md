# Vendored Godot environment — `.godotengine/` (editor binary), `.tools/gdmcp/` (CLI), `dev/addons/godot_mcp/` (plugin)

Provisioned by [`scripts/provision-godot.sh`](../scripts/provision-godot.sh) — idempotent: same-version, healthy artifacts present → no change; absent/mismatched → restored via temp-dir extract + atomic rename. All three artifact locations are gitignored; fresh clones provision with one command. Tooling adapted from **mukunum-akisuwok-mayuk** (the numbers game) — provenance in NOTICE.md.

## Vendored editor binary

| File | Size (approx) | Description |
|------|---------------|-------------|
| `.godotengine/Godot_v4.8-stable_linux.x86_64` | ~140 MB | Linux editor+engine binary |

Download source (pinned): `https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_linux.x86_64.zip` — verified live 2026-12-11 in mukunum-akisuwok-mayuk (sha256 `df6cc1aa1dab73ae61bfe9607a4cbcd8e9d8312f1c2792bc7234c2c3bb3b8893`, recompute-verified); provision-godot.sh **fails** on a sha256 mismatch rather than installing.

### Version pinning — tri-point rule

1. Binary filename encodes the version (`Godot_v4.8-stable_*`)
2. `dev/project.godot` declares `config/features = ["4.8"]`
3. This doc records the pin (update all three when it moves)

The provision script refuses artifacts that do not report `4.8.stable` via `--version`.

## gdmcp CLI (Godot MCP Native companion)

| File | Size | Description |
|------|------|-------------|
| `.tools/gdmcp/bin/gdmcp` | ~3 MB | CLI, pinned **v1.0.8** (matches the vendored plugin) |

Download: `https://github.com/yurineko73/Godot-MCP-Native/releases/download/v1.0.8/gdmcp-1.0.8-x86_64-unknown-linux-gnu.zip` — `gdmcp --version` must report `gdmcp 1.0.8`.

### gdmcp-primary rule (adopted)

The `gdmcp` CLI is the agent's **primary interaction path** with the editor and project (developer ruling in the numbers game, adopted here): drive project edits through `launch.sh`'s editor instance + gdmcp, never through hand-edits of scenes/assets. The `opencode.jsonc` carries **no godot `mcp` remote entry** — the in-editor plugin serves the CLI on loopback **:9080**; remote-URL transport raced engine start/stop and was ruled out upstream. **Bootstrap exception:** the initial `dev/scenes/dev_main.tscn` + `dev/project.godot` are hand-authored bootstrap files (provenance-commented) that must exist before any MCP session can run.

## godot_mcp editor plugin

| Location | Version | Delivery |
|---|---|---|
| `dev/addons/godot_mcp/` | **v1.0.8** | provisioned by clone of `github.com/yurineko73/Godot-MCP-Native` at tag `v1.0.8` (health check: `plugin.cfg` version); `PLUGIN_LOCAL_SOURCE=<dir>` env override copies a local vendored tree instead |

Gitignored (re-downloadable via pinned channel), like the binary and CLI.

## Engine-instance lifecycle (cleanup SOP, adopted)

An editor instance is a **session resource, never an idle fixture**: stop it when work completes or hand it explicitly to the next step — no idle editor (or its `xvfb-run` wrapper) survives a completion report. Launch flags: `./launch.sh --editor-only | --no-opencode`; `LAUNCH_DISPLAY=live` opts out of the Xvfb default; the session fence (`OPENCODE_SESSION_ID` / `OPENCODE=1`) never lets the launcher nest an OpenCode client inside an OpenCode session.

## Headless runs

Ad-hoc headless invocation goes through `scripts/godot.sh` (isolated editor home under `.godot-home/`, XDG-scoped). Harness entries: `scripts/run-tests.sh` → turn-diff oracle. When M5 sound tests land, headless runs use an **explicit real audio route** — never the dummy driver (numbers game SOP #168/#60).

## Failure paths

Downloads exit nonzero, name the URL, and print the manual placement step — never a half-extracted artifact.
