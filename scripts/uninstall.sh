#!/usr/bin/env bash
#
# uninstall.sh — Remove the launchers and custom icons this project installed.
#
# Does NOT touch your Edge profiles or user-data-dirs (your data is safe).
# It only removes the 6 .desktop launchers and the 6 custom icon sets, then
# refreshes the caches.
#
# Usage:
#   ./scripts/uninstall.sh
#
set -euo pipefail

APPS_DIR="$HOME/.local/share/applications"
ICONS_DIR="$HOME/.local/share/icons/hicolor"

DESKTOP_FILES=(
    "msedge-_ompifgpmddkgmclendfeacglnodjjndh-Default.desktop"
    "msedge-_ompifgpmddkgmclendfeacglnodjjndh-Profile_1.desktop"
    "msedge-_pkooggnaalmfkidjmlhoelhdllpphaga-Default.desktop"
    "msedge-_pkooggnaalmfkidjmlhoelhdllpphaga-Profile_1.desktop"
    "TacEdge.desktop"
    "WrsEdge.desktop"
)
ICON_NAMES=(TacTeams WrsTeams TacOutlook WrsOutlook TacEdge WrsEdge)
ICON_SIZES=(32x32 48x48 128x128 256x256 512x512)

echo "==> Removing launchers"
for base in "${DESKTOP_FILES[@]}"; do
    rm -fv "$APPS_DIR/$base"
done

echo "==> Removing custom icons"
for size in "${ICON_SIZES[@]}"; do
    for name in "${ICON_NAMES[@]}"; do
        rm -f "$ICONS_DIR/$size/apps/$name.png"
    done
done

echo "==> Refreshing caches"
gtk-update-icon-cache -f "$ICONS_DIR" 2>/dev/null || true
update-desktop-database "$APPS_DIR" 2>/dev/null || true

echo "Done. Your Edge profiles and data-dirs were left untouched."
