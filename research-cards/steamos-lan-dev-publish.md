# Publishing a dev build to a LAN Steam Machine so it shows in the Steam menus

Captured: 2026-12-28 (all sources fetched and read this date)
Confidence: high — primary Valve docs

## Question

Best way to publish directly to a LAN-connected Steam Machine for testing app
development so it shows up properly in the Steam Machine's menus.

## Answer

**Recommended: the SteamOS Devkit Client** (Valve's official tool, Steam
appid 943760, run on the dev PC):

```yaml
(steamos-devkit-client-load-run)
```

Flow:
1. Dev PC: install SteamOS Devkit Client from Steam (`steam://install/943760`).
2. Device: Settings > System > **Enable Developer Mode**; Settings >
   Developer > **Pair new host**.
3. Pair over LAN (mDNS discovery; "Add by IP" fallback); approve pairing.
4. Devkit Client **Title Upload** tab: pick local build folder (rsync-over-SSH,
   incremental — fast for repeated pushes), set start command (binary +
   args); check **Steam Play** for Windows builds, leave unchecked for Linux.
5. Build appears on the device in game-mode library as a **real card**:
   `Devkit Game: <name>` — with Steam Input/overlay support, not a hack.
6. Optional CEF console via Devkits tab for Steam client console debugging.

Registration sets up an SSH key on the device, so SSH/scripted rsync rides on
the same path. Valve recommends running one Steam Play title once on the
device so Proton is provisioned. Applies identically to Steam Deck; retail
Steam Machines work as dev targets (dedicated Steam Machine dev-kit hardware
units "not currently available" per Valve doc, checked 2026-12-28).
Include `steam_appid.txt` beside the executable when using the Steamworks
API outside a depoted launch.

## Alternatives

- **Non-Steam game shortcut** (`Add a Non-Steam game` in desktop mode): shows
  under the non-steam library tab; manual file transfer, no incremental push;
  fine for one-off tests, weak for iteration.
- **SteamPipe Local Content Server** (SDK mongoose `ContentServer`, app_build
  vdf with `"local"` key, client `steam_dev.cfg` →
  `@LocalContentServer host:port`, "local" beta branch): serves depot content
  on a real AppID; realistic download path, higher friction. Note: since
  Sept 2026 the "local" branch must be created manually and be
  password-protected (unlocked via Properties > Game Versions & Betas). Only
  serves depots, not other game config.
- **Manual SSH/rsync**: default user ships with no password (by design);
  `passwd` first. Copied binaries alone do NOT appear in game-mode menus —
  still need a launcher/registration. Duplicates what devkit client does.
- **Flatpak side-loading / non-Steam registration**: works for tooling;
  awkward for unsigned builds.
- **Steam Remote Play**: streams from the host — nothing is installed or
  registered on the device; not a publishing mechanism.
- **steamcmd / LAN Game Transfers**: transfer existing depot data between
  clients; not a dev-iteration path.

## SteamOS 3.x gotchas

- /usr is read-only; avoid `sudo steamos-readonly disable` unless required;
  pacman changes may be wiped on OS updates.
- Devkit-managed upload space sits outside the system image — survives updates.
- mDNS multicast must be allowed on the LAN for discovery; IP entry as fallback.
- LCS gotcha: password-protected "local" branch required since Sept 2026.

## Sources (fetched 2026-12-28)

- https://partner.steamgames.com/doc/steamhardware/loadgames — "How to load and run games on Steam Deck and Steam Machine" (primary; high)
- https://partner.steamgames.com/doc/sdk/uploading/local_content_server — SteamPipe LCS (primary; high)
- https://partner.steamgames.com/doc/steamhardware/steammachine — Steam Machine doc (primary; high)
- https://help.steampowered.com/en/faqs/view/671A-4453-E8D2-323C — Deck/Machine desktop FAQ (primary; high)
- https://gitlab.steamos.cloud/devkit/steamos-devkit — devkit client source (medium; raw README 403)

## Gaps

- Partner-only announcements (a possible newer Steam-Machine dev feature) unreachable unauthenticated; no "publish to connected device" Partner-site feature found — absence of evidence.
- Exact device-side layout of "Devkit Game" manifests not publicly documented.
