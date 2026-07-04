#!/usr/bin/env bash
#
# install.sh — Apply the TAC/WRS Edge dock customization on this machine.
#
# Idempotent: safe to run repeatedly and after an Edge update that reverted things.
# It installs custom icons, installs the 6 launcher .desktop files (rewriting the
# home path to the current user), and refreshes the icon + desktop databases.
#
# Usage:
#   ./scripts/install.sh
#
set -euo pipefail

# Resolve repo root (this script lives in <repo>/scripts/)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

APPS_DIR="$HOME/.local/share/applications"
ICONS_DIR="$HOME/.local/share/icons/hicolor"

# The repo was authored on this home dir; rewrite it to the current $HOME so the
# --user-data-dir=... paths in the browser launchers stay correct on any machine.
AUTHORED_HOME="/home/ron"

echo "==> Installing custom icons into $ICONS_DIR"
while IFS= read -r -d '' icon; do
    rel="${icon#"$REPO_DIR"/icons/hicolor/}"          # e.g. 256x256/apps/TacEdge.png
    dest="$ICONS_DIR/$rel"
    mkdir -p "$(dirname "$dest")"
    cp -f "$icon" "$dest"
done < <(find "$REPO_DIR/icons/hicolor" -name '*.png' -print0)

echo "==> Installing launcher .desktop files into $APPS_DIR"
mkdir -p "$APPS_DIR"
for f in "$REPO_DIR"/desktop-files/*.desktop; do
    base="$(basename "$f")"
    dest="$APPS_DIR/$base"
    # Rewrite the authored home path to the current user's home.
    sed "s#${AUTHORED_HOME}#${HOME}#g" "$f" > "$dest"
    chmod +x "$dest"
    echo "    installed $base"
done

echo "==> Refreshing icon cache and desktop database"
gtk-update-icon-cache -f "$ICONS_DIR" 2>/dev/null || true
update-desktop-database "$APPS_DIR" 2>/dev/null || true

echo
echo "Done. If a launcher still shows a stale/generic icon:"
echo "  - Fully close Edge, then reopen the app, OR"
echo "  - Log out and back in (Wayland caches icons in GNOME Shell memory)."
echo
echo "Run ./scripts/verify.sh to confirm everything matches."
