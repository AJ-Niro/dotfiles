import Quickshell.Services.UPower
import QtQuick
import QtQuick.Layouts
import "../config"
import "../common"

// Battery level and charging state from UPower (no click action)
Item {
    id: root

    // --- Typography (defaults from Theme, per-component overrides in Theme.overrides.battery) ---
    readonly property var themeOverrides: Theme.overrides.battery ?? ({})

    property int spacingAmount: Config.battery.spacingAmount

    property color normalColor: themeOverrides.normalColor ?? Theme.foreground
    property color chargingColor: themeOverrides.chargingColor ?? Theme.green
    property color lowColor: themeOverrides.lowColor ?? Theme.red
    property color criticalColor: themeOverrides.criticalColor ?? Theme.red_dark

    property int lowThreshold: Config.battery.lowThreshold
    property int criticalThreshold: Config.battery.criticalThreshold

    property bool showPercentage: Config.battery.showPercentage

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    property var device: UPower.displayDevice
    property int percentage: device ? Math.round(device.percentage * 100) : 0
    property bool isCharging: device ? device.state === UPowerDeviceState.Charging : false
    property bool isFull: device ? device.state === UPowerDeviceState.FullyCharged : false

    enum Status { Normal, Low, Critical, Charging, Full }

    readonly property int status: {
        if (isCharging) return Battery.Status.Charging
        if (isFull) return Battery.Status.Full
        if (percentage <= root.criticalThreshold) return Battery.Status.Critical
        if (percentage <= root.lowThreshold) return Battery.Status.Low
        return Battery.Status.Normal
    }

    readonly property string levelIcon: {
        if (percentage <= 10) return "󰁺"
        if (percentage <= 20) return "󰁻"
        if (percentage <= 30) return "󰁼"
        if (percentage <= 40) return "󰁽"
        if (percentage <= 50) return "󰁾"
        if (percentage <= 60) return "󰁿"
        if (percentage <= 70) return "󰂀"
        if (percentage <= 80) return "󰂁"
        if (percentage <= 90) return "󰂂"
        return "󰁹"
    }

    // Status -> { icon, color }
    readonly property var statusStyles: ({
        [Battery.Status.Normal]: { icon: root.levelIcon, color: root.normalColor },
        [Battery.Status.Low]: { icon: root.levelIcon, color: root.lowColor },
        [Battery.Status.Critical]: { icon: root.levelIcon, color: root.criticalColor },
        [Battery.Status.Charging]: { icon: "󰂄", color: root.chargingColor },
        [Battery.Status.Full]: { icon: "󰁹", color: root.chargingColor }
    })
    readonly property var style: statusStyles[status]

    RowLayout {
        id: row
        anchors.fill: parent
        spacing: root.spacingAmount

        BarIcon {
            overrides: root.themeOverrides
            text: root.style.icon
            color: root.style.color
        }

        BarText {
            overrides: root.themeOverrides
            visible: root.showPercentage
            text: root.percentage + "%"
            color: root.style.color
        }
    }
}
