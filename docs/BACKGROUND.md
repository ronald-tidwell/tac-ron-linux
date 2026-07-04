# Background: why Edge icons/stacks break on GNOME Wayland

This documents the root cause so future-you (or an AI assistant) can reason about
the fix instead of trial-and-error.

## The symptom

- Custom PWA icons (Teams/Outlook) appeared in **search** but the **dock** showed
  a generic Edge icon once the window opened.
- All Edge PWA/browser windows **grouped under one Edge dock icon** regardless of
  profile.
- Behavior looked **random** — sometimes an icon, sometimes not.

## How GNOME matches a window to a launcher (Wayland)

On Wayland, each application window advertises an **`app_id`**. GNOME Shell maps a
window to a `.desktop` launcher by, in order:

1. Looking for a `.desktop` whose **basename equals the `app_id`**.
2. Falling back to scanning `StartupWMClass=` values.

If neither matches cleanly, the window falls back to the app's generic icon and
gets grouped there. The fallback (step 2) is also what caused the *random*
behavior — it is timing/order sensitive.

## Why Edge breaks it

- **PWAs:** Edge launches each installed app with `--app-id=<APPID>`. On Wayland
  it sets the window's runtime `app_id` to `msedge-_<APPID>-<Profile>`
  (note the **`msedge-` + underscore**). But the `.desktop` file Edge generates is
  named `msedge-<APPID>-<Profile>.desktop` — **without** the underscore — and uses
  `StartupWMClass=crx__<APPID>`. Filename ≠ app_id ⇒ step 1 fails, and the shared
  `crx__` class across profiles makes step 2 ambiguous. This is Chromium bug
  **453958057 / 447533829** (unfixed as of this writing).

- **Regular browser:** Every browser window from a single Edge process (one
  `--user-data-dir`) shares the **same** `app_id` (`microsoft-edge`), no matter
  which `--profile-directory` opened it. A per-launch `--class` is **ignored** once
  an Edge process is already running (the "singleton" — the first window's identity
  wins for all later windows). So two profiles opened from one data-dir can never
  be two separate stacks.

Google Chrome does not have the PWA problem because it sets
`app_id = chrome-<appid>-<profile>`, which matches its generated `.desktop`
basename.

## The fix applied in this repo

1. **PWAs — rename to match the app_id.** Each PWA launcher is named
   `msedge-_<APPID>-<Profile>.desktop` (added underscore) and has
   `StartupWMClass=msedge-_<APPID>-<Profile>`. Now **filename == app_id ==
   StartupWMClass**, so step 1 matches every time: correct icon **and** a separate
   dock entry per app+profile, natively on Wayland, any launch order.

2. **Browser — separate `--user-data-dir` per company.** `TacEdge.desktop` and
   `WrsEdge.desktop` each point at their own data dir
   (`~/.config/microsoft-edge-tac` and `~/.config/microsoft-edge-wrs`) plus
   `--class=TacEdge` / `--class=WrsEdge`, and are **named** `TacEdge.desktop` /
   `WrsEdge.desktop` with matching `StartupWMClass`. Separate data-dir ⇒ separate
   Edge process ⇒ the `--class` is honored ⇒ two independent dock stacks. It also
   gives the strongest isolation between the two companies (no shared cookies,
   sessions, cache, or extensions).

3. **Custom icons live at user scope.** All icons are installed under
   `~/.local/share/icons/hicolor/<size>/apps/`, which **survives Edge updates**
   (unlike `/usr/share/icons/.../microsoft-edge.png` and
   `/opt/microsoft/msedge/product_logo_*.png`, which the package overwrites).

## Key gotchas

- **Edge regenerates PWA `.desktop` files without the underscore after updates or
  PWA reinstalls**, reverting fix #1. Re-run `scripts/install.sh`.
- **GNOME on Wayland caches icons in Shell memory.** After changing an icon you
  often must fully close the app and reopen it; sometimes a **logout/login** is
  required. You cannot restart GNOME Shell in place on Wayland.
- `--class` only changes the window's `app_id`/`res_class` for a **new** Edge
  process; it does nothing when attaching to an already-running one.
