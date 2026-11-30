import Quickshell
import Quickshell.Networking
import QtQuick
import QtQuick.Layouts
import "../config"
import "common"

// Network status from NetworkManager (wifi signal + SSID, or wired); click opens a TUI
Item {
    id: root

    // --- Typography (defaults from Theme, per-component overrides in Theme.overrides.wifi) ---
    readonly property var themeOverrides: Theme.overrides.wifi ?? ({})

    property color connectedColor: themeOverrides.connectedColor ?? Theme.foreground
    property color disconnectedColor: themeOverrides.disconnectedColor ?? Theme.red
    property color offColor: themeOverrides.offColor ?? Theme.gray
    property color tooltipBackground: themeOverrides.tooltipBackground ?? Theme.background
    property color tooltipTextColor: themeOverrides.tooltipTextColor ?? Theme.foreground
    property color tooltipBorderColor: themeOverrides.tooltipBorderColor ?? Theme.foreground

    property int tooltipPaddingH: Config.tooltip.paddingH
    property int tooltipPaddingV: Config.tooltip.paddingV
    property int tooltipBorderWidth: Config.tooltip.borderWidth
    property int tooltipRadius: Config.tooltip.radius
    property int tooltipOffset: Config.tooltip.offset

    property bool showName: Config.wifi.showName
    property string labelWidthText: Config.wifi.labelWidthText
    property var signalIcons: Config.wifi.signalIcons
    property string wiredIcon: Config.wifi.wiredIcon
    property string wiredText: Config.wifi.wiredText
    property string disconnectedIcon: Config.wifi.disconnectedIcon
    property string disconnectedText: Config.wifi.disconnectedText
    property string offIcon: Config.wifi.offIcon
    property string offText: Config.wifi.offText
    property string clickCommand: Config.wifi.clickCommand
    property int spacingAmount: Config.wifi.spacingAmount

    // --- State ---
    // Only NM-managed devices, so docker/veth interfaces don't count as wired
    readonly property var devices: Networking.devices.values.filter(d => d.nmManaged)
    readonly property var wiredDevice: devices.find(d => d.type === DeviceType.Wired && d.connected) ?? null
    readonly property var wifiDevice: devices.find(d => d.type === DeviceType.Wifi && d.connected)
        ?? devices.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var wifiNetwork: wifiDevice ? (wifiDevice.networks.values.find(n => n.connected) ?? null) : null

    // "wired" | "wifi" | "disconnected" | "off"
    readonly property string status: {
        if (wiredDevice) return "wired"
        if (wifiNetwork) return "wifi"
        if (!Networking.wifiEnabled) return "off"
        return "disconnected"
    }

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    function signalIcon() {
        // signalStrength is 0..1, signalIcons go weakest -> strongest
        const levels = root.signalIcons.length
        const index = Math.min(levels - 1, Math.floor(wifiNetwork.signalStrength * levels))
        return root.signalIcons[Math.max(0, index)]
    }

    readonly property string icon: {
        switch (status) {
        case "wired": return root.wiredIcon
        case "wifi": return signalIcon()
        case "off": return root.offIcon
        default: return root.disconnectedIcon
        }
    }

    readonly property string label: {
        switch (status) {
        case "wired": return root.wiredText
        case "wifi": return wifiNetwork.name
        case "off": return root.offText
        default: return root.disconnectedText
        }
    }

    readonly property color statusColor: {
        switch (status) {
        case "off": return root.offColor
        case "disconnected": return root.disconnectedColor
        default: return root.connectedColor
        }
    }

    // --- Fixed width: widest status icon + width of labelWidthText ---
    readonly property var allIcons: signalIcons.concat([wiredIcon, disconnectedIcon, offIcon])
    readonly property real iconWidth: {
        let widest = 0
        for (let i = 0; i < iconProbe.count; i++) {
            const probe = iconProbe.itemAt(i)
            if (probe) widest = Math.max(widest, probe.implicitWidth)
        }
        return widest
    }

    Repeater {
        id: iconProbe
        model: root.allIcons
        BarIcon {
            overrides: root.themeOverrides
            visible: false
            text: modelData
        }
    }

    TextMetrics {
        id: labelMetrics
        text: root.labelWidthText
        font: labelText.font
    }

    RowLayout {
        id: row
        anchors.fill: parent
        spacing: root.spacingAmount

        BarIcon {
            overrides: root.themeOverrides
            Layout.preferredWidth: root.iconWidth
            horizontalAlignment: Text.AlignHCenter
            text: root.icon
            color: root.statusColor
        }

        BarText {
            id: labelText
            overrides: root.themeOverrides
            visible: root.showName
            Layout.preferredWidth: Math.ceil(labelMetrics.advanceWidth)
            elide: Text.ElideRight
            text: root.label
            color: root.statusColor
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: Quickshell.execDetached(["sh", "-c", root.clickCommand])
    }

    // --- Tooltip with the full name, only when the label is cut ---
    PopupWindow {
        id: tooltipWindow
        visible: mouseArea.containsMouse && labelText.visible && labelText.truncated
        color: "transparent"

        anchor.window: root.QsWindow.window
        anchor.rect.x: root.mapToItem(root.QsWindow.window.contentItem, 0, 0).x
        anchor.rect.y: root.mapToItem(root.QsWindow.window.contentItem, 0, root.height + root.tooltipOffset).y

        implicitWidth: tooltipText.implicitWidth + root.tooltipPaddingH * 2
        implicitHeight: tooltipText.implicitHeight + root.tooltipPaddingV * 2

        Rectangle {
            anchors.fill: parent
            color: root.tooltipBackground
            border.color: root.tooltipBorderColor
            border.width: root.tooltipBorderWidth
            radius: root.tooltipRadius

            BarText {
                id: tooltipText
                overrides: root.themeOverrides
                anchors.centerIn: parent
                text: root.label
                color: root.tooltipTextColor
            }
        }
    }
}
