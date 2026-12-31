# AGENTS.md — inform7-godot-dev (parent dev-repo for the inform7-godot plugin)

Purpose: development of the pure-GDScript Glulx runtime plugin (`addons/glulxe_gd`, the
`inform7-godot` **submodule**) inside a vendored Godot 4.8-stable environment. The engine
tooling layer is **adapted from mukunum-akisuwok-mayuk** (the numbers game) — adoption
ledger in NOTICE.md, mechanics below.

## Session floor

1. `.opencode/` is a **non-tracked sub-repo** — the shared agent deck (branch `main`), read-only
   for this repo: never commit to it or hand-edit it; updates arrive via `git -C .opencode pull`.
   The agent instruction floor is `.opencode/floor.md`.
2. Roadmap work follows `dev/addons/glulxe_gd/docs/roadmap/` (the plugin submodule) — a phase is
   done only when its **acceptance gate passes** (transcript/resource diff against the reference
   interpreter).
3. Parent-repo docs: `docs/godotengine-directory.md` is the authoritative record for engine pins,
   download URLs, sha256, and procedures, and `docs/repo-setup.md` carries the ordered setup
   sequence and failure map.

## Engine tooling — run the provisioner first

```sh
scripts/provision-godot.sh     # one-shot on a fresh checkout; idempotent (also restores mismatched pins)
```

- `./launch.sh` — co-processes the editor and the godot_mcp plugin, which serves the **gdmcp CLI**
  on loopback **:9080**. Idempotent (adopts an already-running editor). Flags: `--editor-only` /
  `--no-opencode`; `LAUNCH_DISPLAY=live` opts out of the Xvfb default. From inside an OpenCode
  session, the launcher never nests another client (session fence).
- **gdmcp-primary rule**: the gdmcp CLI is the agent's primary interaction path with the editor,
  and **all Godot file/scene/project-config edits route through launch → gdmcp, never hand-edits**.
  Only exception: the hand-authored bootstrap trio (`dev/project.godot`, `dev/scenes/dev_main.tscn`,
  `dev/scripts/dev_player.gd`), pre-provision and provenance-commented.
- The OpenCode config (`.opencode/opencode.jsonc`) defines no Godot MCP remote (checked
  2026-12-27) — the in-editor plugin is the only MCP transport for this project.
- Ad-hoc headless engine calls go through `scripts/godot.sh` (isolated editor home under
  `.godot-home/`, XDG-scoped) — not a bare `.godotengine/` binary invocation.
- An editor instance is a **session resource, never an idle fixture**: stop it or hand it off
  when work completes.
- Tri-point version pin: binary filename ↔ `dev/project.godot` `config/features` ↔
  `docs/godotengine-directory.md`. Bump all three together; re-test the launcher and harness
  after any engine bump.

## Harness & acceptance (state as of 2026-12-29)

```sh
scripts/build_story.sh "dev/test/games/disenchantment-bay/Disenchantment Bay.i7" disenchantment-bay  # → dev/builds/disenchantment-bay.ulx
scripts/build_reference.sh     # upstream glulxe+cheapglk → .tools/ref-terp/bin/glulxe (the acceptance oracle)
scripts/run_tests.sh           # turn-diff harness entry — deliberate quit(2) stub until roadmap M1
```

- Story builds need a local `inform7` CLI or docker (community compiler image); the Inform compiler
  is an offline build step only, never shipped.
- Acceptance is the transcript/resource diff against the reference interpreter — a local run does
  not green-light a roadmap phase. There is no CI (no `.github/`): all verification here is local.
- From roadmap M5 on, headless sound tests use an explicit real-audio route — never the dummy driver.

## Repo layout & submodule discipline

- `dev/` — parent-owned Godot project: `project.godot`, `scenes/`, `scripts/`, `builds/` (gitignored).
- `dev/addons/glulxe_gd/` — **the plugin submodule**: all plugin work is committed in that repo,
  then the parent commits the pointer bump — never edit plugin content from the parent side. The
  submodule's repo root **is** the plugin directory (post-#6 root layout), so `res://addons/glulxe_gd/...`
  resolves directly through the mount — no remount or path bridge.
- Story builds land in `dev/builds/` (gitignored). `.godotengine/`, `.tools/`, `.godot-home/`, and
  `dev/addons/godot_mcp/` are provisioned/pinned artifacts, never committed.
- The submodule's recorded URL is a **local path** (`/home/muksihs/git/inform7-godot` — a
  first-add artifact recorded in `.gitmodules`). Once the parent repo gains a real remote, repoint
  once (`git submodule set-url dev/addons/glulxe_gd <real-url>`); submodule fetches depend on it.

## Boundaries

- `.opencode/` — governance-owned deck checkout: never commit, never hand-edit.
- Never commit provisioned binaries, story build artifacts, or editor caches.

## Consumer wiki (evergreen duty — inform7-godot-dev#19)

The `inform7-godot-dev.wiki.git` project wiki is the consumer-facing, evergreen
surface for this repo, checkout at the workspace's gitignored
`.tools/wikis/inform7-godot-dev.wiki/` (a foreign clone, never a submodule). The
agent owns its freshness; the developer flags adjustments when seen.

Its content is a **derived view** of this repo's in-tree sources of truth
(`docs/godotengine-directory.md`, `docs/repo-setup.md`, and the submodule's
`docs/roadmap/`) plus agent-determined consumer-facing additions (each carrying a
cited basis) — it is never a second, independently-edited source of truth. Whenever
an in-tree source changes, the agent refreshes the derived wiki pages to match by
direct commit to the wiki's single default branch (no feature branches, no PRs, no
force-push; sync-before-edit, verify-before-push per the wiki-operations card) so the
wiki stays truly current with the tree.

🤖 Co-authored with AI: GLM-5.3-Flash (glm-5.3-flash)
