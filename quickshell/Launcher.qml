// Launcher.qml – App-Launcher für Quickshell im Insel-Stil, Gruvbox Dark
// Öffnen/Schließen: qs ipc call launcher toggle

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets

Scope {
    id: root

    property bool shown: false
    property string terminal: "kitty"                 // für Terminal-Apps (btop, nvim, ranger …)
    property string fontFamily: "MonaspiceNe Nerd Font" // mit `fc-list | grep -i monaspice` prüfen
    property int maxVisible: 7                         // sichtbare Einträge ohne Scrollen

    // Gruvbox Dark
    readonly property QtObject gb: QtObject {
        readonly property color bg0:    "#282828"
        readonly property color bg1:    "#3c3836"
        readonly property color bg2:    "#504945"
        readonly property color fg:     "#ebdbb2"
        readonly property color gray:   "#928374"
        readonly property color yellow: "#fabd2f"
        readonly property color orange: "#fe8019"
        readonly property color aqua:   "#8ec07c"
    }

    IpcHandler {
        target: "launcher"
        function toggle(): void { root.shown = !root.shown }
        function open(): void   { root.shown = true }
        function close(): void  { root.shown = false }
    }

    // Einfache Bewertung: Anfang > enthält > Beschreibung > Buchstaben in Reihenfolge
    function score(app, q) {
        const n = app.name.toLowerCase();
        if (n.startsWith(q)) return 100;
        if (n.includes(q)) return 80;
        if ((app.genericName ?? "").toLowerCase().includes(q)) return 60;
        if (Array.from(app.keywords ?? []).some(k => k.toLowerCase().includes(q))) return 40;
        if ((app.comment ?? "").toLowerCase().includes(q)) return 20;
        let i = 0;
        for (const c of n) if (c === q[i]) i++;
        return i === q.length ? 10 : 0;
    }

    function launch(app) {
        if (!app) return;
        if (app.runInTerminal)
            Quickshell.execDetached([root.terminal, "-e"].concat(Array.from(app.command)));
        else
            app.execute();
        root.shown = false;
    }

    LazyLoader {
        active: root.shown

        PanelWindow {
            id: win
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            WlrLayershell.namespace: "quickshell-launcher"

            property string query: ""
            readonly property var apps: {
                const q = query.trim().toLowerCase();
                const all = DesktopEntries.applications.values.filter(a => !a.noDisplay);
                if (q === "")
                    return all.sort((a, b) => a.name.localeCompare(b.name));
                return all.map(a => ({ a: a, s: root.score(a, q) }))
                          .filter(x => x.s > 0)
                          .sort((x, y) => y.s - x.s || x.a.name.localeCompare(y.a.name))
                          .map(x => x.a);
            }

            // Abgedunkelter Hintergrund – Klick daneben schließt
            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, 0.35)
                MouseArea { anchors.fill: parent; onClicked: root.shown = false }
            }

            ColumnLayout {
                id: box
                width: 520
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: parent.height * 0.22
                spacing: 8

                // Klicks innerhalb des Launchers nicht zum Hintergrund durchlassen
                MouseArea { Layout.fillWidth: true; Layout.preferredHeight: 0 }

                // ── Insel 1: Suche ────────────────────────────────
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 50
                    radius: 12
                    color: root.gb.bg0
                    border.width: 2
                    border.color: input.activeFocus ? root.gb.yellow : root.gb.bg2

                    MouseArea { anchors.fill: parent }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 16
                        anchors.rightMargin: 16
                        spacing: 12

                        Text {
                            text: "\uf002"   // Nerd-Font-Lupe
                            color: root.gb.yellow
                            font.family: root.fontFamily
                            font.pixelSize: 16
                        }

                        TextInput {
                            id: input
                            Layout.fillWidth: true
                            color: root.gb.fg
                            font.family: root.fontFamily
                            font.pixelSize: 16
                            selectionColor: root.gb.bg2
                            selectedTextColor: root.gb.fg
                            clip: true
                            focus: true
                            Component.onCompleted: forceActiveFocus()

                            onTextChanged: {
                                win.query = text;
                                list.currentIndex = 0;
                            }

                            Keys.onPressed: event => {
                                const ctrl = event.modifiers & Qt.ControlModifier;
                                if (event.key === Qt.Key_Escape) {
                                    root.shown = false;
                                } else if (event.key === Qt.Key_Down || event.key === Qt.Key_Tab
                                           || (ctrl && (event.key === Qt.Key_J || event.key === Qt.Key_N))) {
                                    list.incrementCurrentIndex();
                                } else if (event.key === Qt.Key_Up || event.key === Qt.Key_Backtab
                                           || (ctrl && (event.key === Qt.Key_K || event.key === Qt.Key_P))) {
                                    list.decrementCurrentIndex();
                                } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                    root.launch(win.apps[list.currentIndex]);
                                } else {
                                    return;
                                }
                                event.accepted = true;
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: input.text === ""
                                text: "Programm suchen …"
                                color: root.gb.gray
                                font: input.font
                            }
                        }

                        Text {
                            text: win.apps.length
                            color: root.gb.gray
                            font.family: root.fontFamily
                            font.pixelSize: 12
                        }
                    }
                }

                // ── Insel 2: Ergebnisse ───────────────────────────
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: win.apps.length > 0
                        ? Math.min(win.apps.length, root.maxVisible) * 48 + 16
                        : 48
                    radius: 12
                    color: root.gb.bg0
                    border.width: 2
                    border.color: root.gb.bg2

                    MouseArea { anchors.fill: parent }

                    Text {
                        anchors.centerIn: parent
                        visible: win.apps.length === 0
                        text: "Keine Treffer"
                        color: root.gb.gray
                        font.family: root.fontFamily
                        font.pixelSize: 14
                    }

                    ListView {
                        id: list
                        anchors.fill: parent
                        anchors.margins: 8
                        clip: true
                        model: win.apps
                        boundsBehavior: Flickable.StopAtBounds
                        highlightMoveDuration: 80
                        highlightFollowsCurrentItem: true

                        highlight: Rectangle {
                            radius: 8
                            color: root.gb.bg1
                            Rectangle {   // gelber Akzent links
                                width: 3
                                radius: 2
                                color: root.gb.yellow
                                anchors { left: parent.left; top: parent.top; bottom: parent.bottom; margins: 8 }
                            }
                        }

                        delegate: Item {
                            id: entry
                            required property var modelData
                            required property int index
                            width: ListView.view.width
                            height: 48

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 18
                                anchors.rightMargin: 12
                                spacing: 12

                                IconImage {
                                    implicitSize: 28
                                    source: Quickshell.iconPath(entry.modelData.icon, "application-x-executable")
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 0

                                    Text {
                                        Layout.fillWidth: true
                                        text: entry.modelData.name
                                        color: entry.ListView.isCurrentItem ? root.gb.yellow : root.gb.fg
                                        font.family: root.fontFamily
                                        font.pixelSize: 14
                                        font.bold: entry.ListView.isCurrentItem
                                        elide: Text.ElideRight
                                    }
                                    Text {
                                        Layout.fillWidth: true
                                        text: entry.modelData.genericName || entry.modelData.comment || ""
                                        visible: text !== ""
                                        color: root.gb.gray
                                        font.family: root.fontFamily
                                        font.pixelSize: 11
                                        elide: Text.ElideRight
                                    }
                                }

                                Text {   // Markierung für Terminal-Apps
                                    visible: entry.modelData.runInTerminal
                                    text: "\uf120"
                                    color: root.gb.aqua
                                    font.family: root.fontFamily
                                    font.pixelSize: 14
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                onEntered: list.currentIndex = entry.index
                                onClicked: root.launch(entry.modelData)
                            }
                        }
                    }
                }
            }
        }
    }
}
