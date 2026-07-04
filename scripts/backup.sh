#!/usr/bin/env bash
#
# backup.sh — Snapshot the CURRENT live customization back into this repo.
#
# Run this after you tweak an icon or a .desktop file by hand and want the repo
# to become the new source of truth. It copies the 6 launchers and their custom
# icons from your live system into the repo, then shows you the git diff to review.
#
# Usage:
#   ./scripts/backup.sh
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

APPS_DIR="$HOME/.local/share/applications"
ICONS_DIR="$HOME/.local/share/icons/hicolor"

# The launcher basenames this project manages.
DESKTOP_FILES=(
    "msedge-_ompifgpmddkgmclendfeacglnodjjndh-Default.desktop"
    "msedge-_ompifgpmddkgmclendfeacglnodjjndh-Profile_1.desktop"
    "msedge-_pkooggnaalmfkidjmlhoelhdllpphaga-Default.desktop"
    "msedge-_pkooggnaalmfkidjmlhoelhdllpphaga-Profile_1.desktop"
    "TacEdge.desktop"
    "WrsEdge.desktop"
)

# The custom icon basenames (without size/extension).
ICON_NAMES=(TacTeams WrsTeams TacOutlook WrsOutlook TacEdge WrsEdge)
ICON_SIZES=(32x32 48x48 128x128 256x256 512x512)

# Normalize the current user's home back to the authored home so the committed
# files stay stable regardless of which machine ran backup.
AUTHORED_HOME="/home/ron"

echo "==> Backing up .desktop files"
for base in "${DESKTOP_FILES[@]}"; do
    src="$APPS_DIR/$base"
    if [ -f "$src" ]; then
        sed "s#${HOME}#${AUTHORED_HOME}#g" "$src" > "$REPO_DIR/desktop-files/$base"
        echo "    saved $base"
    else
        echo "    WARNING: missing $src (skipped)"
    fi
done

echo "==> Backing up custom icons"
for size in "${ICON_SIZES[@]}"; do
    for name in "${ICON_NAMES[@]}"; do
        src="$ICONS_DIR/$size/apps/$name.png"
        if [ -f "$src" ]; then
            dest="$REPO_DIR/icons/hicolor/$size/apps/$name.png"
            mkdir -p "$(dirname "$dest")"
            cp -f "$src" "$dest"
        fi
    done
done

echo
echo "Done. Review the changes with:  git -C \"$REPO_DIR\" status && git -C \"$REPO_DIR\" diff"
