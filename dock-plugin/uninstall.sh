#!/usr/bin/env bash
# Désinstalle le plugin d'horloge Luma du dock.
set -euo pipefail

DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
DEST="$DATA_HOME/dde-shell/org.coati.luma.dock"
DESKTOP="$DATA_HOME/applications/coati-luma-dock.desktop"

echo "→ Suppression de $DEST"
rm -rf "$DEST"

UNIT_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user/dde-shell@DDE.service.d"
rm -f "$UNIT_DIR/luma-dock.conf"
rmdir "$UNIT_DIR" 2>/dev/null || true
systemctl --user daemon-reload 2>/dev/null || true

if [ -f "$DESKTOP" ]; then
    echo "→ Suppression de $DESKTOP"
    rm -f "$DESKTOP"
    command -v update-desktop-database >/dev/null && update-desktop-database "$DATA_HOME/applications" || true
fi

cat <<'EOF'
→ Terminé. Reconnectez-vous pour retirer le widget du dock.
  Pour retrouver l'horloge d'origine :
  dde-dconfig set -a org.deepin.ds.dock -r org.deepin.ds.dock.tray \
    -k dockHiddenSurfaceIds -v '[]'
EOF
