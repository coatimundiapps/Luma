#!/usr/bin/env bash
# Vérifications à lancer avant chaque build (build_deb.sh) :
# compilation, tests unitaires, cohérence po/ <-> src/locale/, msgfmt --check.
# Sortie non nulle si au moins une vérification échoue.

cd "$(dirname "$0")" || exit 1
export PYTHONDONTWRITEBYTECODE=1
fail=0

step() { echo "== $1"; }
ko()   { echo "   ECHEC : $1"; fail=1; }

step "Compilation des sources"
python3 -c '
import glob, sys
bad = False
for pattern in ("src/*.py", "src/ui/*.py", "src/modules/*.py"):
    for f in sorted(glob.glob(pattern)):
        try:
            compile(open(f, encoding="utf-8").read(), f, "exec")
        except SyntaxError as e:
            print(e)
            bad = True
sys.exit(1 if bad else 0)
' || ko "erreur de syntaxe Python"

step "Tests unitaires"
QT_QPA_PLATFORM=offscreen PYTHONPATH=src python3 -m unittest discover -s src/tests -p 'test_*.py' || ko "tests en échec"

step "Feuille de style Qt (QSS)"
# Un sélecteur invalide fait échouer le chargement sans message visible.
QT_QPA_PLATFORM=offscreen PYTHONPATH=src python3 -m unittest discover -s src/tests -p 'test_css_feuille.py' \
    || ko "la feuille de style QSS ne se charge pas dans Qt"

step "Aucune dépendance GTK restante"
if grep -rlE "from gi\.repository|import gi([^.a-zA-Z]|$)" src --include='*.py' | grep -v '^src/tests/' | grep -q .; then
    grep -rlE "from gi\.repository|import gi([^.a-zA-Z]|$)" src --include='*.py' | grep -v '^src/tests/' || true
    ko "des fichiers utilisent encore gi/GTK"
fi

step "Scripts de paquet"
for script in debian/coati-luma.postinst debian/coati-luma.prerm; do
    [ -f "$script" ] || continue
    sh -n "$script" || ko "syntaxe shell : $script"
    # Le marqueur doit être seul sur sa ligne : dans un commentaire, dh y insère
    # son bloc et la phrase devient du code (paquet en half-configured).
    extra=$(grep -n '#DEBHELPER#' "$script" | grep -vE '^[0-9]+:#DEBHELPER#$' || true)
    [ -z "$extra" ] || ko "#DEBHELPER# doit être seul sur sa ligne : $script"
done

step "Bibliothèques Python embarquées"
for mod in caldav icalendar dateutil pytz x_wr_timezone recurring_ical_events; do
    if [ ! -e "vendor/$mod" ] && [ ! -e "vendor/$mod.py" ]; then
        ko "vendor/$mod manquant"
    fi
done
for pkg in python3-caldav python3-icalendar python3-dateutil python3-pytz \
           python3-recurring-ical-events python3-x-wr-timezone; do
    if grep -q "$pkg" debian/control; then
        ko "debian/control ne doit pas dépendre de $pkg (embarqué)"
    fi
done
# Import sans les paquets du système (python3 -S) : le dossier suffit.
python3 -S -c 'import sys; sys.path.insert(0, "vendor");
import icalendar, dateutil, pytz, recurring_ical_events, x_wr_timezone' \
    || ko "import des bibliothèques embarquées"

step "Cohérence po/ et src/locale/"
if ! cmp -s po/coati-luma.pot src/locale/coati-luma.pot; then
    ko "po/coati-luma.pot diffère de src/locale/coati-luma.pot"
fi
for po in po/*.po; do
    lang=$(basename "$po" .po)
    ref="src/locale/$lang/LC_MESSAGES/coati-luma.po"
    if [ ! -f "$ref" ]; then
        ko "$lang présent dans po/ mais absent de src/locale/"
    elif ! cmp -s "$po" "$ref"; then
        ko "$po diffère de $ref"
    fi
done
for d in src/locale/*/LC_MESSAGES; do
    lang=$(basename "$(dirname "$d")")
    [ -f "po/$lang.po" ] || ko "$lang présent dans src/locale/ mais absent de po/"
done

step "msgfmt --check et .mo à jour"
for po in src/locale/*/LC_MESSAGES/coati-luma.po; do
    msgfmt --check -o /dev/null "$po" || ko "msgfmt --check : $po"
    mo="${po%.po}.mo"
    if ! msgfmt -o - "$po" 2>/dev/null | cmp -s - "$mo"; then
        ko "$mo n'est pas compilé à partir de $po (relancer msgfmt)"
    fi
    echo "   $(echo "$po" | cut -d/ -f3) : $(msgfmt --statistics -o /dev/null "$po" 2>&1)"
done

echo
if [ "$fail" -eq 0 ]; then
    echo "Toutes les vérifications sont passées."
else
    echo "Des vérifications ont échoué." >&2
fi
exit "$fail"
