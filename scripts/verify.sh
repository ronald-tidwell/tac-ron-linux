#!/usr/bin/env bash
#
# verify.sh — Check that the live system matches what this repo expects.
#
# Confirms each launcher is installed, that filename == StartupWMClass (the key
# to correct Wayland icon matching), and that every referenced Icon= resolves to
# real files. Exits non-zero if anything is off.
#
# Usage:
#   ./scripts/verify.sh
#
set -uo pipefail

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

fail=0
pass() { echo "  [ OK ] $*"; }
warn() { echo "  [WARN] $*"; fail=1; }

echo "==> Checking launchers in $APPS_DIR"
for base in "${DESKTOP_FILES[@]}"; do
    f="$APPS_DIR/$base"
    if [ ! -f "$f" ]; then
        warn "$base is MISSING"
        continue
    fi

    name_noext="${base%.desktop}"
    swc="$(grep -m1 '^StartupWMClass=' "$f" | cut -d= -f2-)"
    icon="$(grep -m1 '^Icon=' "$f" | cut -d= -f2-)"

    # For the PWA + Edge launchers, filename base must equal StartupWMClass so
    # GNOME on Wayland matches the window (app_id) to this .desktop reliably.
    if [ "$swc" = "$name_noext" ]; then
        pass "$base  (StartupWMClass matches filename)"
    else
        warn "$base  StartupWMClass='$swc' != filename base '$name_noext'"
    fi

    # Verify the Icon= resolves to at least one installed PNG.
    if find "$ICONS_DIR" -iname "$icon.*" 2>/dev/null | grep -q .; then
        pass "  icon '$icon' resolves"
    else
        warn "  icon '$icon' NOT found under $ICONS_DIR"
    fi
done

echo
echo "==> Checking for Edge-reverted PWA launchers (missing underscore)"
if ls "$APPS_DIR"/msedge-[!_]*.desktop >/dev/null 2>&1; then
    warn "Found msedge-*.desktop WITHOUT the leading underscore — Edge may have"
    warn "regenerated them. Re-run ./scripts/install.sh to restore the fix."
else
    pass "No un-underscored msedge launchers present"
fi

echo
if [ "$fail" -eq 0 ]; then
    echo "All checks passed."
else
    echo "Some checks failed — see [WARN] lines above."
fi
exit "$fail"
