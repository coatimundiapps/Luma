// SPDX-FileCopyrightText: 2026 David Tavares
// SPDX-License-Identifier: GPL-3.0-or-later
//
// Horloge Luma pour le dock de Deepin 25 (dde-shell).
// Remplace l'affichage Date et Heure et affiche les événements de Luma.

import QtQuick 2.15
import Qt.labs.platform 1.1 as LP
import org.deepin.ds 1.0
import org.deepin.ds.dock 1.0
import org.deepin.dtk 1.0 as D
import "lumaEvents.js" as Luma

AppletDockItem {
    id: root

    // Le dock découpe ses applets en trois zones par dockOrder :
    //   0-10 = gauche, 10-20 = centre (liste des fenêtres), 20-30 = droite.
    // La zone de notification (tray) est à 25, le bouton « Afficher le bureau » à 30.
    // 28 place l'horloge à droite des notifications, comme l'horloge d'origine.
    dockOrder: preferredOrder
    shouldVisible: Applet.visible === undefined ? true : Applet.visible

    // Position réglable sans modifier le QML : ~/.config/luma/dock.json
    // {"order": 26}   (valeur acceptée : 21 à 30, défaut : 28)
    // Nom relatif : Qt refuse les chemins absolus en QML.
    readonly property string settingsFile: "dock.json"

    readonly property int preferredOrder: {
        var data = Luma.readCache(settingsFile);
        var value = (data && data.order !== undefined) ? parseInt(data.order, 10) : NaN;
        if (isNaN(value) || value <= 20 || value > 30) {
            return 28;
        }
        return value;
    }

    readonly property bool dark: Panel.colorTheme === Dock.Dark
    readonly property int dockPx: (Panel.rootObject && Panel.rootObject.dockSize)
                                  ? Panel.rootObject.dockSize : 40
    readonly property color textColor: dark ? "#ffffff" : "#000000"
    readonly property color subColor: dark ? Qt.rgba(1, 1, 1, 0.62) : Qt.rgba(0, 0, 0, 0.55)
    readonly property color lineColor: dark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.10)
    readonly property color accent: "#3584e4"

    implicitWidth: useColumnLayout
                   ? dockPx
                   : Math.max(Math.round(dockPx * 1.2), clockTexts.implicitWidth + 18)
    implicitHeight: useColumnLayout ? Math.round(dockPx * 0.85) : dockPx

    property date now: new Date()
    property string todayIso: Luma.isoOfDate(new Date())
    property var events: []
    property int todayCount: 0
    property int shownYear: new Date().getFullYear()
    property int shownMonth: new Date().getMonth()
    property string selectedIso: Luma.isoOfDate(new Date())
    property var selectedEvents: []
    property var gridCells: Luma.monthGrid(shownYear, shownMonth, events)
    // Prochains jours qui ont au moins un événement (7 jours à partir de demain).
    property var upcoming: []
    // Rappel en cours, écrit par le démon de rappels de Luma.
    property var reminder: null
    // Clé « uid|début » de l'occurrence reportée. On ne mémorise plus l'UID
    // seul : le rappel suivant du même événement doit pouvoir revenir.
    property string dismissedKey: ""

    // Lien créé par l'installation vers ~/.config/luma/events_cache.json.
    // Un nom relatif est obligatoire : Qt refuse les chemins absolus en QML.
    readonly property string cacheFile: "events_cache.json"
    // Fichier écrit par le démon de rappels quand un événement approche.
    readonly property string reminderFile: "dock_reminder.json"

    // Langue : celle choisie dans Luma (~/.config/luma/config.json), sinon
    // celle du bureau. Les liens sont créés par l'installation.
    readonly property string configFile: "luma-config.json"
    readonly property string language: Luma.detectLang(Luma.readCache(configFile),
                                                      Qt.locale().name)

    function t(key) {
        return Luma.tr(language, key);
    }

    function longDate(iso) {
        return Luma.longDate(iso, language);
    }

    function shortDay(d) {
        return Luma.shortDate(d, language);
    }

    function monthTitle(year, month) {
        return Luma.monthTitle(year, month, language);
    }

    // ========================================================
    // Données
    // ========================================================
    function reload() {
        var data = Luma.readCache(cacheFile);
        events = (data && data.events) ? data.events : [];
        todayIso = Luma.isoOfDate(new Date());
        refreshToday();
        refreshSelected();
        refreshUpcoming();
        refreshReminder();
    }

    function refreshUpcoming() {
        var out = [];
        var base = new Date();
        for (var i = 1; i <= 7; i++) {
            var d = new Date(base.getFullYear(), base.getMonth(), base.getDate() + i);
            var iso = Luma.isoOfDate(d);
            var count = Luma.eventsOn(events, iso, language).length;
            if (count > 0) {
                out.push({ iso: iso, label: shortDay(d), count: count });
            }
        }
        upcoming = out;
    }

    // Identifie une occurrence : même UID, mais un autre début = autre rappel.
    function reminderKey(data) {
        if (!data) {
            return "";
        }
        var stamp = String(data.start || data.expires || "");
        return String(data.uid || "") + "|" + stamp;
    }

    function refreshReminder() {
        var data = Luma.readCache(reminderFile);
        var when = (data && data.expires) ? new Date(String(data.expires)) : null;
        var over = !when || isNaN(when.getTime()) || when <= new Date();
        if (!data || !data.uid || over) {
            // Plus de rappel en cours (fichier absent, vidé ou périmé) : le
            // masque du report ne vaut plus rien. Un rappel suivant du même
            // événement pourra donc s'afficher, sans redémarrer le dock.
            dismissedKey = "";
            reminder = null;
            return;
        }
        if (reminderKey(data) === dismissedKey) {
            reminder = null;
            return;
        }
        // Le dock n'a pas de police emoji : on nettoie le titre comme ailleurs.
        data.title = Luma.cleanTitle(data.title);
        reminder = data;
    }

    function snoozeReminder() {
        if (!reminder) {
            return;
        }
        var uid = String(reminder.uid || "");
        // On masque cette occurrence seulement (uid + heure de début) :
        // le rappel reporté, avec un nouveau début, réaffichera la bulle.
        dismissedKey = reminderKey(reminder);
        // QML ne peut pas écrire de fichier : on demande le report à Luma,
        // qui écrit dock_snooze.json pour le démon de rappels.
        Qt.openUrlExternally("luma://snooze/" + encodeURIComponent(uid));
        reminder = null;
    }

    function refreshToday() {
        todayCount = Luma.eventsOn(events, todayIso, language).length;
    }

    function refreshSelected() {
        selectedEvents = Luma.eventsOn(events, selectedIso, language);
    }

    function selectDay(iso) {
        selectedIso = iso;
        var parts = String(iso).split("-");
        if (parts.length === 3) {
            shownYear = parseInt(parts[0], 10);
            shownMonth = parseInt(parts[1], 10) - 1;
        }
        refreshSelected();
    }

    function tick() {
        now = new Date();
        var iso = Luma.isoOfDate(now);
        if (iso !== todayIso) {
            selectedIso = iso;
            shownYear = now.getFullYear();
            shownMonth = now.getMonth();
        }
        // Luma écrit le cache quand il enregistre ou synchronise : on le relit
        // à chaque battement, sinon le point du dock reste sur l'ancienne liste
        // jusqu'à la prochaine ouverture de la fenêtre déroulante.
        reload();
    }

    function shiftMonth(delta) {
        var m = shownMonth + delta;
        var y = shownYear;
        if (m < 0) {
            m = 11;
            y -= 1;
        } else if (m > 11) {
            m = 0;
            y += 1;
        }
        shownYear = y;
        shownMonth = m;
    }

    function openLuma(iso) {
        popup.close();
        // Le schéma luma:// ouvre Luma sur le jour demandé.
        Qt.openUrlExternally("luma://day/" + (iso || Luma.isoOfDate(new Date())));
    }

    function togglePopup() {
        if (popup.visible) {
            popup.close();
            return;
        }
        // À chaque ouverture, on repart du jour même.
        selectDay(Luma.isoOfDate(new Date()));
        // Ancrage : point central de l'icône, exprimé dans la fenêtre du dock.
        // La valeur est fixée à l'ouverture, comme le fait le lanceur Deepin.
        var center = root.mapToItem(null, root.width / 2, root.height / 2);
        popup.DockPanelPositioner.bounding = Qt.rect(center.x, center.y, popup.width, popup.height);
        popup.open();
    }

    Component.onCompleted: reload()

    Timer {
        interval: 20000
        running: true
        repeat: true
        onTriggered: root.tick()
    }

    // ========================================================
    // Contenu du dock
    // ========================================================
    AppletItemBackground {
        anchors.fill: parent
        radius: Math.round(root.dockPx / 6)
        enabled: false
        opacity: (hover.hovered || popup.visible || root.reminder !== null) ? 1 : 0
        D.ColorSelector.hovered: hover.hovered || popup.visible || root.reminder !== null

        Behavior on opacity {
            NumberAnimation {
                duration: 120
                easing.type: Easing.OutCubic
            }
        }
    }

    HoverHandler {
        id: hover
    }

    Column {
        id: clockTexts
        anchors.centerIn: parent
        spacing: -1

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Luma.hhmm(root.now)
            color: root.textColor
            font.pixelSize: Math.max(10, Math.round(root.dockPx * 0.30))
            font.bold: true
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 3

            Text {
                text: root.shortDay(root.now)
                color: root.subColor
                font.pixelSize: Math.max(8, Math.round(root.dockPx * 0.20))
            }

            Rectangle {
                visible: root.todayCount > 0
                width: 4
                height: 4
                radius: 2
                color: root.accent
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }

    TapHandler {
        onTapped: root.togglePopup()
    }

    // ========================================================
    // Fenêtre déroulante
    //   gauche : date du jour et événements
    //   droite : mois et calendrier, puis les boutons
    // ========================================================
    PanelPopup {
        id: popup

        readonly property int sideWidth: 250
        readonly property int calendarWidth: 294

        Accessible.role: Accessible.Dialog
        width: 28 + sideWidth + 20 + 1 + 20 + calendarWidth
        height: content.implicitHeight + 28

        popupX: DockPanelPositioner.x
        popupY: DockPanelPositioner.y

        onVisibleChanged: {
            if (visible) {
                root.todayIso = Luma.isoOfDate(new Date());
                root.reload();
            }
        }

        Column {
            id: content
            x: 14
            y: 14
            spacing: 10

            // ---------- Bandeau de rappel ----------
            // Écrit par le démon de rappels dans dock_reminder.json.
            Rectangle {
                id: reminderBanner
                visible: root.reminder !== null
                width: popup.width - 28
                height: 42
                radius: 8
                color: Qt.rgba(0.208, 0.518, 0.894, 0.14)
                border.width: 1
                border.color: Qt.rgba(0.208, 0.518, 0.894, 0.35)

                Rectangle {
                    id: reminderBar
                    width: 3
                    height: parent.height - 16
                    radius: 1.5
                    color: root.accent
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    id: reminderTitle
                    anchors.left: reminderBar.right
                    anchors.leftMargin: 8
                    anchors.right: reminderButton.left
                    anchors.rightMargin: 8
                    anchors.top: parent.top
                    anchors.topMargin: 7
                    text: root.reminder ? root.reminder.title : ""
                    color: root.textColor
                    font.pixelSize: 12
                    font.bold: true
                    elide: Text.ElideRight
                }

                Text {
                    anchors.left: reminderBar.right
                    anchors.leftMargin: 8
                    anchors.top: reminderTitle.bottom
                    anchors.topMargin: 1
                    text: root.reminder ? root.reminder.time : ""
                    color: root.subColor
                    font.pixelSize: 11
                }

                Rectangle {
                    id: reminderButton
                    width: 74
                    height: 26
                    radius: 13
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    color: reminderArea.containsMouse ? root.lineColor : "transparent"
                    border.width: 1
                    border.color: root.lineColor

                    Text {
                        anchors.centerIn: parent
                        text: root.t("snooze")
                        color: root.textColor
                        font.pixelSize: 11
                    }

                    MouseArea {
                        id: reminderArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.snoozeReminder()
                    }
                }
            }

            Row {
                id: body
                spacing: 20

            // ---------- Colonne gauche : date et événements ----------
            Column {
                id: sideColumn
                width: popup.sideWidth
                spacing: 6

                Text {
                    text: Luma.dayNumber(root.selectedIso)
                    color: root.textColor
                    font.pixelSize: 44
                    font.bold: true
                }

                Text {
                    width: parent.width
                    text: root.longDate(root.selectedIso)
                    color: root.subColor
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }

                Rectangle {
                    width: parent.width
                    height: 1
                    color: root.lineColor
                    anchors.topMargin: 4
                    anchors.bottomMargin: 4
                }

                Text {
                    text: root.t("events")
                    color: root.subColor
                    font.pixelSize: 10
                    font.letterSpacing: 1
                }

                Text {
                    visible: root.selectedEvents.length === 0
                    text: root.t("none")
                    color: root.subColor
                    font.pixelSize: 12
                }

                Column {
                    width: parent.width
                    spacing: 4

                    Repeater {
                        model: root.selectedEvents

                        delegate: Rectangle {
                            width: sideColumn.width
                            height: 22
                            radius: 5
                            color: eventArea.containsMouse ? root.lineColor : "transparent"

                            MouseArea {
                                id: eventArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.openLuma(modelData.iso)
                            }

                            Rectangle {
                                id: eventDot
                                width: 7
                                height: 7
                                radius: 3.5
                                color: modelData.color
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.leftMargin: 4
                            }

                            Text {
                                id: eventTime
                                anchors.left: eventDot.right
                                anchors.leftMargin: 7
                                anchors.verticalCenter: parent.verticalCenter
                                width: 74
                                text: modelData.timeLabel
                                color: root.subColor
                                font.pixelSize: 11
                                elide: Text.ElideRight
                            }

                            Text {
                                anchors.left: eventTime.right
                                anchors.leftMargin: 4
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData.title
                                color: root.textColor
                                font.pixelSize: 12
                                elide: Text.ElideRight
                            }
                        }
                    }
                }
                // ---------- Prochains jours ----------
                Rectangle {
                    visible: root.upcoming.length > 0
                    width: parent.width
                    height: 1
                    color: root.lineColor
                    anchors.topMargin: 4
                }

                Text {
                    visible: root.upcoming.length > 0
                    text: root.t("upcoming")
                    color: root.subColor
                    font.pixelSize: 10
                    font.letterSpacing: 1
                }

                Column {
                    width: parent.width
                    spacing: 2

                    Repeater {
                        model: root.upcoming

                        delegate: Rectangle {
                            width: sideColumn.width
                            height: 22
                            radius: 5
                            color: upcomingArea.containsMouse ? root.lineColor : "transparent"

                            MouseArea {
                                id: upcomingArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.selectDay(modelData.iso)
                            }

                            Text {
                                anchors.left: parent.left
                                anchors.leftMargin: 4
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData.label
                                color: root.textColor
                                font.pixelSize: 12
                            }

                            Rectangle {
                                width: 18
                                height: 16
                                radius: 8
                                color: root.lineColor
                                anchors.right: parent.right
                                anchors.rightMargin: 4
                                anchors.verticalCenter: parent.verticalCenter

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.count
                                    color: root.subColor
                                    font.pixelSize: 10
                                }
                            }
                        }
                    }
                }
            }

            Rectangle {
                width: 1
                height: body.height
                color: root.lineColor
            }

            // ---------- Colonne droite : mois, calendrier, boutons ----------
            Column {
                id: calendarColumn
                width: popup.calendarWidth
                spacing: 8

                // En-tête : mois affiché et navigation
                Item {
                    width: parent.width
                    height: 28

                    Text {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.monthTitle(root.shownYear, root.shownMonth)
                        color: root.textColor
                        font.pixelSize: 15
                        font.bold: true
                    }

                    Row {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 4

                        Repeater {
                            model: [-1, 1]

                            delegate: Rectangle {
                                width: 26
                                height: 26
                                radius: 13
                                color: navArea.containsMouse ? root.lineColor : "transparent"

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData < 0 ? "‹" : "›"
                                    color: root.textColor
                                    font.pixelSize: 17
                                }

                                MouseArea {
                                    id: navArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.shiftMonth(modelData)
                                }
                            }
                        }
                    }
                }

                // Jours de la semaine
                Row {
                    width: parent.width

                    Repeater {
                        model: Luma.weekdays(root.language)

                        delegate: Text {
                            width: calendarColumn.width / 7
                            horizontalAlignment: Text.AlignHCenter
                            text: modelData
                            color: root.subColor
                            font.pixelSize: 11
                        }
                    }
                }

                // Grille du mois
                Grid {
                    id: grid

                    width: parent.width
                    columns: 7
                    rows: 6
                    rowSpacing: 2

                    Repeater {
                        model: root.gridCells

                        delegate: Item {
                            width: grid.width / 7
                            height: 32

                            Rectangle {
                                anchors.centerIn: parent
                                width: 28
                                height: 28
                                radius: 14
                                color: modelData.iso === root.selectedIso
                                       ? root.accent
                                       : (modelData.iso === root.todayIso
                                          ? root.lineColor : "transparent")

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.day
                                    color: modelData.iso === root.selectedIso
                                           ? "#ffffff"
                                           : (modelData.inMonth ? root.textColor : root.subColor)
                                    font.pixelSize: 12
                                    font.bold: modelData.iso === root.todayIso
                                }

                                Rectangle {
                                    visible: modelData.hasEvents
                                    width: 4
                                    height: 4
                                    radius: 2
                                    color: modelData.iso === root.selectedIso ? "#ffffff" : root.accent
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.bottom: parent.bottom
                                    anchors.bottomMargin: 2
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.selectDay(modelData.iso)
                            }
                        }
                    }
                }

                // Actions, sous le calendrier
                Row {
                    width: parent.width
                    spacing: 8

                                            Rectangle {
                            width: (parent.width - 8) / 2
                            height: 30
                            radius: 15
                            color: root.accent

                            Text {
                                anchors.centerIn: parent
                                text: root.t("open")
                                color: "#ffffff"
                                font.pixelSize: 12
                                font.bold: true
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.openLuma(root.selectedIso)
                            }
                        }

                    Rectangle {
                        width: (parent.width - 8) / 2
                        height: 30
                        radius: 15
                        color: todayArea.containsMouse ? root.lineColor : "transparent"
                        border.width: 1
                        border.color: root.lineColor

                        Text {
                            anchors.centerIn: parent
                            text: root.t("today")
                            color: root.textColor
                            font.pixelSize: 12
                        }

                        MouseArea {
                            id: todayArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.selectDay(Luma.isoOfDate(new Date()))
                        }
                    }
                }
            }
            }
        }
    }
}
