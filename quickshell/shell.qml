import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Bluetooth
import Quickshell.Services.UPower

Scope {
    id: root

    Launcher {}

    // false = Seiteninseln direkt neben der Uhr, true = ganz am Rand
    property bool anDenRand: true

    property int cpu: 0
    property int ram: 0
    property string gpu: ""
    property string ssid: ""
    property real lastTotal: 0
    property real lastIdle: 0

    // Eine Insel
    component Island: Rectangle {
        default property alias content: row.data
        height: 30
        width: row.implicitWidth + 24
        radius: height / 2
        color: "#111214"

        Row {
            id: row
            anchors.centerIn: parent
            spacing: 14
        }
    }

    // Text in einer Insel, optional klickbar
    component Item_: Text {
        id: label
        property string app: ""
        property string terminal: "alacritty"   // hier dein Terminal eintragen

        color: area.containsMouse && app !== "" ? "#8ec07c" : "#eeeeee"
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 13

        MouseArea {
            id: area
            anchors.fill: parent
            anchors.margins: -6
            hoverEnabled: true
            enabled: label.app !== ""
            cursorShape: Qt.PointingHandCursor
            onClicked: Quickshell.execDetached([label.terminal, "-e", label.app])
        }
    }

    function parseStats(text) {
        for (const line of text.split("\n")) {
            const p = line.trim().split(/\s+/)
            if (p[0] === "cpu") {
                const v = p.slice(1, 9).map(Number)
                const total = v.reduce((a, b) => a + b, 0)
                const idle = v[3] + v[4]
                const dt = total - lastTotal
                if (lastTotal > 0 && dt > 0)
                    cpu = Math.round(100 * (1 - (idle - lastIdle) / dt))
                lastTotal = total
                lastIdle = idle
            } else if (p[0] === "ram") {
                ram = Number(p[1])
            } else if (p[0] === "gpu") {
                gpu = p[1] || ""
            } else if (p[0] === "wlan") {
                ssid = line.slice(5)
            }
        }
    }

    Process {
        id: stats
        command: ["sh", "-c", `
            head -n1 /proc/stat
            awk '/MemTotal/{t=$2} /MemAvailable/{a=$2} END{print "ram", int((t-a)*100/t)}' /proc/meminfo
            g=$(cat /sys/class/drm/card*/device/gpu_busy_percent 2>/dev/null | head -n1)
            if [ -z "$g" ] && command -v nvidia-smi >/dev/null; then
                g=$(nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits 2>/dev/null | head -n1)
            fi
            echo "gpu $g"
            echo "wlan $(iw dev 2>/dev/null | sed -n 's/^[[:space:]]*ssid //p' | head -n1)"
        `]
        stdout: StdioCollector {
            onStreamFinished: root.parseStats(text)
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: stats.running = true
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    // Eine Bar pro Monitor
    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: bar
            required property var modelData
            screen: modelData

            anchors {
                top: true
                left: true
                right: true
            }
            implicitHeight: 40
            color: "transparent"

            // Klicks zwischen den Inseln gehen durch
            mask: Region {
                Region { item: controls }
                Region { item: center }
                Region { item: system }
            }

            // Mitte: Uhr und Datum
            Island {
                id: center
                anchors.centerIn: parent

                Item_ { text: "\uf017  " + Qt.formatDateTime(clock.date, "HH:mm") }
                Item_ { text: Qt.locale("de_DE").toString(clock.date, "ddd, d. MMM") }
            }

            // Links: Kontrollzentrum
            Island {
                id: controls
                anchors.verticalCenter: parent.verticalCenter
                x: root.anDenRand ? 8 : center.x - width - 8

                Item_ {
                    app: "impala"
                    text: "\uf1eb  " + (root.ssid || "offline")
                }

                Item_ {
                    readonly property var adapter: Bluetooth.defaultAdapter
                    readonly property int count: Bluetooth.devices.values.filter(d => d.connected).length

                    app: "bluetui"
                    text: "\uf293  " + (!adapter || !adapter.enabled ? "aus" : count > 0 ? count : "an")
                }
            }

            // Rechts: Systemmonitor
            Island {
                id: system
                anchors.verticalCenter: parent.verticalCenter
                x: root.anDenRand ? bar.width - width - 8 : center.x + center.width + 8

                Item_ { app: "btop"; text: "\uf2db  " + root.cpu + "%" }
                Item_ { app: "btop"; text: "\uf1c0  " + root.ram + "%" }
                Item_ { app: "btop"; text: "\uf108  " + (root.gpu !== "" ? root.gpu + "%" : "n/a") }

                Item_ {
                    readonly property var battery: UPower.displayDevice
                    readonly property int percent: battery ? Math.round(battery.percentage * 100) : 0

                    visible: battery !== null && battery.isLaptopBattery
                    app: "btop"
                    text: (percent > 80 ? "\uf240" : percent > 55 ? "\uf241" : percent > 30 ? "\uf242" : percent > 10 ? "\uf243" : "\uf244") + "  " + percent + "%"
                }
            }
        }
    }
}
