# NOTICE — upstream licenses, vendored artifacts, and the adoption ledger

## Upstream licenses

- **Godot Engine 4.8-stable** — MIT, © Godot Engine contributors. Vendored unmodified binary
  (`.godotengine/`), never redistributed in-repo (gitignored; re-download pinned).
- **Godot-MCP-Native** (gdmcp CLI + godot_mcp plugin, v1.0.8) — MIT, © yurineko73.
  https://github.com/yurineko73/Godot-MCP-Native
- **glulxe / Glulx / cheapglk** (MIT, Andrew Plotkin) — carried by the `inform7-godot`
  submodule (see its NOTICE.md).
- **Inform 7 compiler** (Artistic-2.0) — invoked offline for test-story builds only, never shipped.
- **Disenchantment Bay** sample test data (`dev/test/games/disenchantment-bay/`) — verbatim
  upstream from the Inform distribution's own sample projects (`ganelson/inform`;
  Artistic-2.0 repo); provenance, route, and terminal shape in that folder's `README.md`.

## Tooling adoption ledger (numbers game → this repo; the anti-cargo-cult record)

Source: `mukunum-akisuwok-mayuk` (latest work, Godot rig) — mechanics inherited in whole or
adapted piecewise:

- **Adopted as-is (mechanics)**: provision script structure (idempotent, health-check,
  atomic install, manual fallback), tri-point pinning rule, engine-instance lifecycle SOP
  (session resource, never idle fixture), gdmcp-primary rule + authoring mandate, Xvfb-default
  launcher with session fence + editor adoption, isolated editor homes for headless runs,
  headless real-audio rule (applies from M5), per-version verification dating (`docs/engine-reference`).
- **Adapted**: project path (`mukunum-akisuwok-mayuk/` → `dev/`), plugin-vs-game tooling split
  (gdUnit4 runner → our turn-diff transcript oracle; the audio-capture rig is deferred to M5),
  added sha256 **enforcement** at provision time (theirs records it in docs; ours checks), added
  the godot_mcp **plugin delivery phase** (upstream clone at pinned tag, health-checked) — theirs
  commits the plugin vendored; ours treats it as a re-downloadable pinned artifact.
- **Omitted deliberately**: OpenCode-bundled client launch flow beyond the fence semantics
  (kept: fence + flags), gdUnit4, project-specific check scripts, studio agent decks.
