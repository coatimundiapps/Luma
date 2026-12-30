#!/usr/bin/env bash
# Installe le plugin d'horloge Luma dans le dock de Deepin 25 (dde-shell).
#   ./install.sh            copie les fichiers
#   ./install.sh --restart  copie les fichiers puis relance dde-shell
set -euo pipefail

PLUGIN_ID="org.coati.luma.dock"
SRC="$(cd "$(dirname "$0")" && pwd)/package"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
DEST="$DATA_HOME/dde-shell/$PLUGIN_ID"
APPS="$DATA_HOME/applications"
DESKTOP="$APPS/coati-luma-dock.desktop"

if [ ! -f "$SRC/metadata.json" ]; then
    echo "Fichiers du plugin introuvables : $SRC" >&2
    exit 1
fi

echo "→ Installation du plugin : $DEST"
mkdir -p "$DEST"
cp -f "$SRC/metadata.json" "$SRC/main.qml" "$SRC/lumaEvents.js" "$DEST/"

# Qt ne lit un fichier en QML que par un nom relatif au dossier du plugin :
# on y place des liens vers les données de Luma.
echo "→ Liens vers les données de Luma"
ln -sfn "$HOME/.config/luma/events_cache.json" "$DEST/events_cache.json"
if [ -f "$HOME/.config/luma/dock_reminder.json" ]; then
    ln -sfn "$HOME/.config/luma/dock_reminder.json" "$DEST/dock_reminder.json"
fi
if [ -f "$HOME/.config/luma/dock.json" ]; then
    ln -sfn "$HOME/.config/luma/dock.json" "$DEST/dock.json"
fi
# La langue du widget suit celle de Luma.
if [ -f "$HOME/.config/luma/config.json" ]; then
    ln -sfn "$HOME/.config/luma/config.json" "$DEST/luma-config.json"
fi

# ... et seulement si le processus dde-shell autorise la lecture des fichiers.
echo "→ Autorisation de lecture pour dde-shell"
UNIT_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user/dde-shell@DDE.service.d"
mkdir -p "$UNIT_DIR"
cat > "$UNIT_DIR/luma-dock.conf" <<'EOF'
[Service]
# Luma : autorise le widget du dock à lire ses fichiers de données
Environment=QML_XHR_ALLOW_FILE_READ=1
EOF
systemctl --user daemon-reload 2>/dev/null || true

# Lanceur du schéma luma:// : le plugin ouvre Luma par Qt.openUrlExternally.
echo "→ Enregistrement du schéma luma://"
mkdir -p "$APPS"
cat > "$DESKTOP" <<'EOF'
[Desktop Entry]
Type=Application
Name=Luma
Comment=Ouvre Luma depuis le dock
Exec=coati-luma %u
Icon=coati.luma
Terminal=false
NoDisplay=true
StartupNotify=true
StartupWMClass=coati-luma
MimeType=x-scheme-handler/luma;
Categories=Office;Calendar;
EOF

command -v update-desktop-database >/dev/null && update-desktop-database "$APPS" || true
mkdir -p "${XDG_CONFIG_HOME:-$HOME/.config}"
command -v xdg-mime >/dev/null && xdg-mime default coati-luma-dock.desktop x-scheme-handler/luma || true

if [ "${1:-}" = "--restart" ]; then
    echo "→ Relance de dde-shell"
    if command -v systemctl >/dev/null && systemctl --user restart dde-shell 2>/dev/null; then
        echo "   dde-shell relancé"
    else
        pkill -x dde-shell || true
        echo "   dde-shell arrêté : la session le relance au prochain démarrage"
    fi
else
    cat <<'EOF'
→ Terminé. Pour voir le widget :

  1. Fermez la session et reconnectez-vous (ou : systemctl --user restart dde-shell)
  2. L'horloge Luma apparaît dans le dock, à droite des notifications
  3. Masquez l'ancienne horloge : clic droit dessus puis « Masquer », ou
     dde-dconfig set -a org.deepin.ds.dock -r org.deepin.ds.dock.tray \
       -k dockHiddenSurfaceIds -v '["datetime::datetime"]'
EOF
fi
