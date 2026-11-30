import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import "../config"
import "../common"

// CPU temperature from hwmon; click opens btop
Item {
    id: root

    // --- Typography (defaults from Theme, per-component overrides in Theme.overrides.cpuTemp) ---
    readonly property var themeOverrides: Theme.overrides.cpuTemp ?? ({})

    property color normalColor: themeOverrides.normalColor ?? Theme.foreground
    property color warmColor: themeOverrides.warmColor ?? Theme.yellow
    property color criticalColor: themeOverrides.criticalColor ?? Theme.red

    property var sensorNames: Config.cpuTemp.sensorNames
    property int interval: Config.cpuTemp.interval
    property int warmThreshold: Config.cpuTemp.warmThreshold
    property int criticalThreshold: Config.cpuTemp.criticalThreshold
    property string icon: Config.cpuTemp.icon
    property string clickCommand: Config.cpuTemp.clickCommand
    property int spacingAmount: Config.cpuTemp.spacingAmount

    property int temperature: -1 // °C, -1 until the first read / no sensor

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    enum Status { Unknown, Normal, Warm, Critical }

    readonly property int status: {
        if (temperature < 0) return CpuTemp.Status.Unknown
        if (temperature >= root.criticalThreshold) return CpuTemp.Status.Critical
        if (temperature >= root.warmThreshold) return CpuTemp.Status.Warm
        return CpuTemp.Status.Normal
    }

    // Status -> { label, color }
    readonly property var statusStyles: ({
        [CpuTemp.Status.Unknown]: { label: "--°C", color: root.normalColor },
        [CpuTemp.Status.Normal]: { label: root.temperature + "°C", color: root.normalColor },
        [CpuTemp.Status.Warm]: { label: root.temperature + "°C", color: root.warmColor },
        [CpuTemp.Status.Critical]: { label: root.temperature + "°C", color: root.criticalColor }
    })
    readonly property var style: statusStyles[status]

    // Looks the sensor up by name on every read, hwmonN numbering isn't stable across boots
    Process {
        id: reader
        command: ["sh", "-c",
            "for h in /sys/class/hwmon/hwmon*; do " +
            "case \" $* \" in *\" $(cat \"$h/name\") \"*) cat \"$h/temp1_input\"; exit;; esac; " +
            "done", "sh"].concat(root.sensorNames)
        stdout: StdioCollector {
            onStreamFinished: {
                const milli = parseInt(text)
                root.temperature = isNaN(milli) ? -1 : Math.round(milli / 1000)
            }
        }
    }

    Timer {
        interval: root.interval
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: reader.running = true
    }

    RowLayout {
        id: row
        anchors.fill: parent
        spacing: root.spacingAmount

        BarIcon {
            overrides: root.themeOverrides
            text: root.icon
            color: root.style.color
        }

        BarText {
            overrides: root.themeOverrides
            text: root.style.label
            color: root.style.color
        }
    }

    ClickArea {
        leftCommand: root.clickCommand
    }
}
