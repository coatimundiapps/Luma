#!/bin/bash
# build_deb.sh — Compile le paquet .deb pour Luma (coati-luma)

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Vérifications (tests, compilation, cohérence des traductions)
./check.sh || { echo "❌ Vérifications échouées : build annulé"; exit 1; }

if [ ! -f "src/main.py" ]; then
    echo "❌ Fichier principal 'src/main.py' introuvable"
    exit 1
fi

if [ ! -d "src" ]; then
    echo "❌ Dossier 'src' introuvable"
    exit 1
fi

if [ ! -d "po" ]; then
    echo "❌ Dossier 'po' introuvable"
    exit 1
fi

if [ ! -d "debian" ]; then
    echo "❌ Dossier 'debian' introuvable"
    exit 1
fi

# Nettoyage
echo "→ Nettoyage..."
rm -rf build-area/ 2>/dev/null || true
rm -f ../coati-luma_*.deb 2>/dev/null || true
rm -f ../coati-luma_*.buildinfo 2>/dev/null || true
rm -f ../coati-luma_*.changes 2>/dev/null || true

# Création de l'aire de build
mkdir -p build-area

# Copie des fichiers sources
echo "→ Copie des sources..."
cp -r src build-area/
rm -rf build-area/src/tests build-area/src/migrate_allday.py
cp -r vendor build-area/
cp -r po build-area/
cp -r src/data build-area/
cp -r assets build-area/
cp -r dock-plugin build-area/
cp src/reminder_daemon.py build-area/src/ 2>/dev/null || true
cp src/luma-reminder.service build-area/src/ 2>/dev/null || true
cp -r debian build-area/

# S'assurer que le fichier principal est exécutable (si nécessaire)
chmod +x build-area/src/main.py 2>/dev/null || true

cd build-area

# Build du paquet (avec -d pour ignorer les Build-Depends non satisfaites)
echo "→ Construction du paquet .deb..."
dpkg-buildpackage -us -uc -b -d

cd ..

# Déplacement du .deb à la racine
mv ../coati-luma_*.deb . 2>/dev/null || true
mv ../coati-luma_*.buildinfo . 2>/dev/null || true
mv ../coati-luma_*.changes . 2>/dev/null || true

echo ""
echo "✓ Paquet construit : $(ls coati-luma_*.deb 2>/dev/null)"
echo ""
echo "Pour l'installer :"
echo "  sudo dpkg -i coati-luma_*.deb"
echo "  sudo apt install -f  # pour corriger les dépendances si besoin"