import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import "../config"

// CPU temperature from hwmon; click opens btop
Item {
    id: root

    // --- Typography (defaults from Theme, per-component overrides in Theme.overrides.cpuTemp) ---
    readonly property var themeOverrides: Theme.overrides.cpuTemp ?? ({})
    property string fontFamily: themeOverrides.fontFamily ?? Theme.font.family
    property int fontSize: themeOverrides.fontSize ?? Theme.font.size
    property int fontWeight: themeOverrides.fontWeight ?? Theme.font.weight
    property int iconSize: themeOverrides.iconSize ?? Theme.icon.size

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

    function tempColor() {
        if (temperature >= root.criticalThreshold) return root.criticalColor
        if (temperature >= root.warmThreshold) return root.warmColor
        return root.normalColor
    }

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

        Text {
            text: root.icon
            color: root.tempColor()
            font.family: root.fontFamily
            font.pixelSize: root.iconSize
            font.weight: root.fontWeight
        }

        Text {
            text: root.temperature < 0 ? "--°C" : root.temperature + "°C"
            color: root.tempColor()
            font.family: root.fontFamily
            font.pixelSize: root.fontSize
            font.weight: root.fontWeight
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: Quickshell.execDetached(["sh", "-c", root.clickCommand])
    }
}
