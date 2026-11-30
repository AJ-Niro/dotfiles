import Quickshell.Networking
import QtQuick
import QtQuick.Layouts
import "../config"
import "../common"

// Network status from NetworkManager (wifi signal + SSID, or wired); click opens a TUI
Item {
    id: root

    // --- Typography (defaults from Theme, per-component overrides in Theme.overrides.wifi) ---
    readonly property var themeOverrides: Theme.overrides.wifi ?? ({})

    property color connectedColor: themeOverrides.connectedColor ?? Theme.foreground
    property color disconnectedColor: themeOverrides.disconnectedColor ?? Theme.red
    property color offColor: themeOverrides.offColor ?? Theme.gray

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

    enum Status { Off, Disconnected, Wireless, Wired }

    readonly property int status: {
        if (wiredDevice) return Wifi.Status.Wired
        if (wifiNetwork) return Wifi.Status.Wireless
        if (!Networking.wifiEnabled) return Wifi.Status.Off
        return Wifi.Status.Disconnected
    }

    // signalStrength is 0..1, signalIcons go weakest -> strongest
    readonly property string signalIcon: {
        if (!wifiNetwork) return ""
        const levels = root.signalIcons.length
        const index = Math.min(levels - 1, Math.floor(wifiNetwork.signalStrength * levels))
        return root.signalIcons[Math.max(0, index)]
    }

    // Status -> { icon, label, color }
    readonly property var statusStyles: ({
        [Wifi.Status.Off]: { icon: root.offIcon, label: root.offText, color: root.offColor },
        [Wifi.Status.Disconnected]: { icon: root.disconnectedIcon, label: root.disconnectedText, color: root.disconnectedColor },
        [Wifi.Status.Wireless]: { icon: root.signalIcon, label: root.wifiNetwork?.name ?? "", color: root.connectedColor },
        [Wifi.Status.Wired]: { icon: root.wiredIcon, label: root.wiredText, color: root.connectedColor }
    })
    readonly property var style: statusStyles[status]

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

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
            text: root.style.icon
            color: root.style.color
        }

        BarText {
            id: labelText
            overrides: root.themeOverrides
            visible: root.showName
            Layout.preferredWidth: Math.ceil(labelMetrics.advanceWidth)
            elide: Text.ElideRight
            text: root.style.label
            color: root.style.color
        }
    }

    ClickArea {
        id: mouseArea
        hoverEnabled: true
        leftCommand: root.clickCommand
    }

    // --- Tooltip with the full name, only when the label is cut ---
    Tooltip {
        target: root
        text: root.style.label
        shown: mouseArea.containsMouse && labelText.visible && labelText.truncated
        overrides: root.themeOverrides
    }
}
