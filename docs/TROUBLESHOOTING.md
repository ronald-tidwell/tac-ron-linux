# Troubleshooting

## A dock icon is generic or wrong after I opened the app

1. Fully **close the app** (all its windows) and reopen from the launcher.
2. Refresh caches:
   ```bash
   gtk-update-icon-cache -f ~/.local/share/icons/hicolor
   update-desktop-database ~/.local/share/applications
   ```
3. If still wrong, **log out and back in.** GNOME on Wayland keeps icon
   associations in Shell memory and cannot hot-reload them (there is no in-place
   Shell restart on Wayland). A reboot also works but is not required — a
   logout/login is enough.

## After an Edge update everything grouped again / icons went generic

Edge regenerated the PWA `.desktop` files **without the leading underscore**.
Restore:
```bash
cd ~/repos/tac-ron-linux
./scripts/install.sh
./scripts/verify.sh
```
`verify.sh` warns specifically when it detects `msedge-*.desktop` files missing
the underscore.

## The two browser profiles still share one dock stack

They must each use a **separate `--user-data-dir`** (this repo already sets that).
Check:
```bash
grep -H '^Exec=' ~/.local/share/applications/TacEdge.desktop ~/.local/share/applications/WrsEdge.desktop
```
Each `Exec=` must contain a **different** `--user-data-dir=...`. If they instead
use `--profile-directory=` against the same data dir, they will group — because
one Edge process can only give all its windows a single `app_id`. Re-run
`./scripts/install.sh` to restore the correct launchers.

Also make sure **no other Edge process is already running** when you launch them;
a running Edge singleton can capture the new window. Close all Edge windows first.

## `verify.sh` reports StartupWMClass != filename

The matching rule is **filename base must equal `StartupWMClass`** (and, for PWAs,
equal the runtime `app_id`). If they drifted (e.g. a hand edit), re-run
`./scripts/install.sh` to reinstall the known-good files from the repo.

## I hand-edited an icon or launcher and want to keep it

Pull your live changes back into the repo, then commit:
```bash
./scripts/backup.sh
git -C ~/repos/tac-ron-linux status
git -C ~/repos/tac-ron-linux diff
```

## Where the default Edge icons live (reference)

- System theme (what `Icon=microsoft-edge` resolves to):
  `/usr/share/icons/hicolor/<size>/apps/microsoft-edge.png`
- Source PNGs shipped with Edge:
  `/opt/microsoft/msedge/product_logo_<size>.png`

Both are owned by the `microsoft-edge` package and are **overwritten on every
update** — never edit them in place. This project uses user-scope icons under
`~/.local/share/icons/hicolor/` instead, which persist across updates.

## Finding a PWA's app-id (if you add a new one)

App IDs currently in use:

- Teams: `ompifgpmddkgmclendfeacglnodjjndh`
- Outlook: `pkooggnaalmfkidjmlhoelhdllpphaga`

For a newly installed PWA, look at the file Edge generated in
`~/.local/share/applications/` (the `--app-id=` value in its `Exec=` line), then
apply the same underscore-rename + matching `StartupWMClass` pattern.
