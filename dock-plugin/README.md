# Luma — plugin pour le dock de Deepin 25

Ce plugin remplace le widget « Date et Heure » du dock par une horloge Luma.
Un clic sur l'horloge ouvre un calendrier du mois avec les événements de Luma
du jour choisi.

## Fonctionnement

Deepin 25 n'utilise plus `dde-dock` : le dock est le panneau `org.deepin.ds.dock`
de **dde-shell**. L'horloge d'origine est un greffon C++ (`libdatetime.so`,
paquet `dde-tray-loader`) affiché dans la zone de notification.

Ce plugin est un **applet dde-shell en QML pur** : aucun fichier à compiler.
Il est déclaré dans `package/metadata.json` avec `"Parent": "org.deepin.ds.dock"`
et une position `dockOrder: 28` : dans la zone de droite, à droite des
notifications.

Le dock découpe ses applets en trois zones par `dockOrder` : 0 à 10 = gauche,
10 à 20 = centre (liste des fenêtres), 20 à 30 = droite. La zone de
notification est à 25 et le bouton « Afficher le bureau » à 30.

Pour déplacer le widget, créez `~/.config/luma/dock.json` :

```json
{ "order": 26 }
```

Les valeurs utiles vont de 21 à 30 : `26` le place à gauche des notifications,
`28` à leur droite, `29` tout à droite. Reconnectez-vous ensuite.

Les événements sont lus dans le cache de Luma, en lecture seule :

```
~/.config/luma/events_cache.json
```

Qt ne lit un fichier en QML que par un nom relatif au dossier du plugin, et
seulement si le processus `dde-shell` reçoit `QML_XHR_ALLOW_FILE_READ=1`.
L'installation crée donc deux choses :

- un lien `events_cache.json` dans le dossier du plugin, vers le cache ;
- un fichier systemd `dde-shell@DDE.service.d/luma-dock.conf` qui pose la
  variable pour le dock.

Le plugin ne modifie jamais le cache. Il le relit toutes les 20 secondes et à
chaque ouverture de la fenêtre.

## Installation

Depuis Luma : **Réglages → Dock**, puis activez « Widget du dock ». Le dock
redémarre, le widget apparaît et l'horloge Date et Heure de Deepin est masquée.
Désactiver le widget remet l'horloge d'origine.

En ligne de commande :

```bash
cd dock-plugin
./install.sh              # copie le plugin
./install.sh --restart    # copie puis relance dde-shell
```

Les fichiers vont dans `~/.local/share/dde-shell/org.coati.luma.dock/`.
Le script enregistre aussi un lanceur `coati-luma-dock.desktop` pour le schéma
`luma://` : le bouton « Ouvrir Luma » s'en sert pour démarrer l'application.

Après l'installation, fermez la session et reconnectez-vous (ou relancez
`dde-shell`). L'horloge apparaît dans le dock, à gauche des notifications.

## Masquer l'horloge d'origine

Les réglages de Luma le font automatiquement. À la main :

```bash
dde-dconfig set -a org.deepin.dde.shell -r org.deepin.ds.dock.tray \
  -k dockHiddenSurfaceIds -v '["datetime::datetime"]'
```

Pour la remettre, retirez `datetime::datetime` de la liste.

## Utilisation

- **Horloge** : heure, jour et date. Un point bleu signale des événements aujourd'hui.
- **Clic** : ouvre le calendrier.
La fenêtre est large, en deux colonnes :

- **À gauche** : numéro du jour, date complète, puis la liste des événements.
- **À droite** : mois courant, flèches `‹` `›` pour changer de mois, calendrier
  (un point sous un jour signale des événements), puis les boutons.
- **Langue** : le widget suit la langue choisie dans Luma
  (`~/.config/luma/config.json`), sinon celle du bureau. Huit langues :
  de, en, es, fr, ja, pt, th, zh.
- **Événement** : un clic ouvre Luma sur le jour de l'événement
  (lien `luma://day/AAAA-MM-JJ`).
- **Ouvrir Luma** : lance Luma sur le jour affiché.
- **Aujourd'hui** : revient au jour courant.

La fenêtre s'ouvre au-dessus du widget, alignée sur lui. La position est
calculée à chaque ouverture depuis la position de l'icône dans la fenêtre du
dock (`DockPanelPositioner.bounding`), comme le fait le lanceur Deepin.

## Prise en charge des séries

Le plugin répète les séries simples directement dans le QML :

- `FREQ=DAILY` et `FREQ=WEEKLY` (avec `BYDAY` et `INTERVAL`)
- `FREQ=MONTHLY` (avec `BYMONTHDAY`) et `FREQ=YEARLY`
- `UNTIL`, `EXDATE`, et les occurrences modifiées (`RECURRENCE-ID`)
- événements sur plusieurs jours

Les règles exotiques (`BYWEEKNO`, `BYSETPOS`, `COUNT`…) ne sont pas interprétées :
l'occurrence peut alors ne pas s'afficher. L'application reste la référence.

## Limites

- Le plugin lit le cache ; si Luma n'a jamais été lancé, la liste est vide.
- L'interface du plugin est en français.
- Il ne crée ni ne modifie d'événement : il faut ouvrir Luma pour écrire.
- Le schéma `luma://` ouvre Luma sans transmettre la date choisie.

## Désinstallation

Dans Luma : **Réglages → Dock**, désactivez « Widget du dock ». Ou :

```bash
./uninstall.sh
```

Puis reconnectez-vous et remettez l'horloge d'origine avec la commande ci-dessus.

## Fichiers

```
dock-plugin/
├── package/
│   ├── metadata.json     déclaration de l'applet pour dde-shell
│   ├── main.qml          horloge et fenêtre calendrier
│   └── lumaEvents.js     lecture du cache, séries, grille du mois
├── install.sh
├── uninstall.sh
└── README.md
```
