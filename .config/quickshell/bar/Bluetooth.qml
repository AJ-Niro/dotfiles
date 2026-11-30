import Quickshell.Bluetooth as Bt // aliased: this file is also named Bluetooth
import QtQuick
import "../config"
import "../common"

// Bluetooth adapter state (icon only, no device names); click opens bluetui
Item {
    id: root

    // --- Typography (defaults from Theme, per-component overrides in Theme.overrides.bluetooth) ---
    readonly property var themeOverrides: Theme.overrides.bluetooth ?? ({})

    property color onColor: themeOverrides.onColor ?? Theme.foreground
    property color connectedColor: themeOverrides.connectedColor ?? Theme.blue
    property color offColor: themeOverrides.offColor ?? Theme.gray
    property color blockedColor: themeOverrides.blockedColor ?? Theme.red

    property string onIcon: Config.bluetooth.onIcon
    property string connectedIcon: Config.bluetooth.connectedIcon
    property string offIcon: Config.bluetooth.offIcon
    property string clickCommand: Config.bluetooth.clickCommand

    // --- State ---
    readonly property var adapter: Bt.Bluetooth.defaultAdapter
    readonly property bool blocked: adapter !== null && adapter.state === Bt.BluetoothAdapterState.Blocked
    readonly property bool powered: adapter !== null && adapter.enabled
    readonly property bool connected: powered && adapter.devices.values.some(d => d.connected)

    enum Status { Off, Blocked, On, Connected }

    readonly property int status: {
        if (connected) return Bluetooth.Status.Connected
        if (powered) return Bluetooth.Status.On
        if (blocked) return Bluetooth.Status.Blocked
        return Bluetooth.Status.Off
    }

    // Status -> { icon, color }
    readonly property var statusStyles: ({
        [Bluetooth.Status.Off]: { icon: root.offIcon, color: root.offColor },
        [Bluetooth.Status.Blocked]: { icon: root.offIcon, color: root.blockedColor },
        [Bluetooth.Status.On]: { icon: root.onIcon, color: root.onColor },
        [Bluetooth.Status.Connected]: { icon: root.connectedIcon, color: root.connectedColor }
    })
    readonly property var style: statusStyles[status]

    implicitWidth: icon.implicitWidth
    implicitHeight: icon.implicitHeight

    BarIcon {
        id: icon
        anchors.fill: parent
        overrides: root.themeOverrides
        text: root.style.icon
        color: root.style.color
    }

    ClickArea {
        leftCommand: root.clickCommand
    }
}
