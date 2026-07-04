# TAC / WRS Edge Dock Customization (Linux · GNOME · Wayland)

Reproducible setup that makes Microsoft Edge PWAs and per-company browser
windows show the **correct icons** and behave as **separate dock entries** on
Ubuntu GNOME/Wayland — where Edge otherwise groups everything under one generic
Edge icon.

This repo is the **source of truth**. If an Edge update breaks the icons/stacks,
or you set up a new machine, run one script to restore everything.

---

## What this configures

Six launchers across two companies (**TAC** = True Alliance Consulting,
**WRS** = White River Systems):

| App | Launcher file | Icon | Type |
|-----|---------------|------|------|
| TAC Teams | `msedge-_ompifgpmddkgmclendfeacglnodjjndh-Default.desktop` | `TacTeams` | PWA (Default profile) |
| WRS Teams | `msedge-_ompifgpmddkgmclendfeacglnodjjndh-Profile_1.desktop` | `WrsTeams` | PWA (Profile 1) |
| TAC Outlook | `msedge-_pkooggnaalmfkidjmlhoelhdllpphaga-Default.desktop` | `TacOutlook` | PWA (Default profile) |
| WRS Outlook | `msedge-_pkooggnaalmfkidjmlhoelhdllpphaga-Profile_1.desktop` | `WrsOutlook` | PWA (Profile 1) |
| TAC Edge | `TacEdge.desktop` | `TacEdge` (teal) | Browser (own data-dir) |
| WRS Edge | `WrsEdge.desktop` | `WrsEdge` (orange) | Browser (own data-dir) |

Each icon ships in 5 sizes (32, 48, 128, 256, 512) under
[`icons/hicolor`](icons/hicolor).

---

## Quick start

```bash
cd ~/repos/tac-ron-linux
./scripts/install.sh      # apply everything (icons + launchers + cache refresh)
./scripts/verify.sh       # confirm the live system matches the repo
```

Then **fully close Edge** and reopen the apps. If a dock icon is still stale,
**log out and back in** (GNOME on Wayland caches icons in Shell memory and
cannot hot-reload them — see [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md)).

---

## Scripts

| Script | Purpose |
|--------|---------|
| [`scripts/install.sh`](scripts/install.sh) | Install icons + launchers from the repo onto this machine, rewrite the home path, refresh caches. Idempotent — also the **repair-after-Edge-update** command. |
| [`scripts/backup.sh`](scripts/backup.sh) | Copy the current live launchers + icons back into the repo (make the repo match hand edits). |
| [`scripts/verify.sh`](scripts/verify.sh) | Health check: launchers present, `StartupWMClass == filename`, icons resolve, no Edge-reverted files. |
| [`scripts/uninstall.sh`](scripts/uninstall.sh) | Remove the launchers + icons. **Does not touch your Edge profiles/data.** |

---

## After an Edge update (the common breakage)

Edge periodically **regenerates the PWA `.desktop` files without the leading
underscore**, which re-breaks icon matching and re-groups the windows. To fix:

```bash
./scripts/install.sh
./scripts/verify.sh
```

`verify.sh` explicitly warns if it finds `msedge-*.desktop` files missing the
underscore.

---

## How it works (short version)

On Wayland, GNOME matches an app window to a `.desktop` file by comparing the
window's **`app_id`** to the `.desktop` **filename** (falling back to
`StartupWMClass`). Edge's defaults don't line up, so windows land on the generic
Edge icon. The fix makes **filename == app_id == `StartupWMClass`** for every
launcher, and gives the two browser profiles **separate `--user-data-dir`s** so
they are distinct processes (and therefore distinct dock stacks).

Full explanation, including the underlying Chromium bug, is in
[docs/BACKGROUND.md](docs/BACKGROUND.md).

---

## Environment this was built/verified on

- **OS:** Ubuntu 24.04.4 LTS (Noble)
- **Desktop:** GNOME Shell 46.0, `ubuntu:GNOME`
- **Session:** Wayland
- **Browser:** Microsoft Edge 150.0.4078.48 (`/opt/microsoft/msedge/microsoft-edge`)
