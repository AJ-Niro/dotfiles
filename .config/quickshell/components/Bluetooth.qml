import Quickshell
import Quickshell.Bluetooth as Bt // aliased: this file is also named Bluetooth
import QtQuick
import "../config"
import "common"

// Bluetooth adapter state (icon only, no device names); click opens bluetui
BarIcon {
    id: root

    // --- Typography (defaults from Theme, per-component overrides in Theme.overrides.bluetooth) ---
    readonly property var themeOverrides: Theme.overrides.bluetooth ?? ({})
    overrides: root.themeOverrides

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

    text: root.connected ? root.connectedIcon : (root.powered ? root.onIcon : root.offIcon)
    color: root.connected ? root.connectedColor
        : root.powered ? root.onColor
        : root.blocked ? root.blockedColor
        : root.offColor

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: Quickshell.execDetached(["sh", "-c", root.clickCommand])
    }
}
