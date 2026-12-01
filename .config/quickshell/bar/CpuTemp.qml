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

    property string sensorPath: ""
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

    // Resolves the sensor path once on startup, in Config preference order.
    // hwmonN numbering isn't stable across boots, so the name has to be read.
    Process {
        id: sensorLookup
        running: true
        command: ["sh", "-c",
            "for name in \"$@\"; do " +
            "for hwmon in /sys/class/hwmon/hwmon*; do " +
            "read -r current < \"$hwmon/name\" || continue; " +
            "if [ \"$current\" = \"$name\" ]; then " +
            "printf '%s\\n' \"$hwmon/temp1_input\"; exit; fi; " +
            "done; done", "sh"].concat(root.sensorNames)
        stdout: StdioCollector {
            onStreamFinished: root.sensorPath = text.trim()
        }
    }

    FileView {
        id: temperatureFile
        path: root.sensorPath
        onLoaded: {
            const milli = parseInt(text())
            root.temperature = isNaN(milli) ? -1 : Math.round(milli / 1000)
        }
    }

    Timer {
        interval: root.interval
        running: root.sensorPath !== ""
        repeat: true
        onTriggered: temperatureFile.reload()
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
