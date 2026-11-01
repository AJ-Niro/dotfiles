import Quickshell
import Quickshell.Bluetooth as Bt // aliased: this file is also named Bluetooth
import QtQuick
import "../config"

// Bluetooth adapter state (icon only, no device names); click opens bluetui
Text {
    id: root

    // --- Typography (defaults from Theme, per-component overrides in Theme.overrides.bluetooth) ---
    readonly property var themeOverrides: Theme.overrides.bluetooth ?? ({})
    property string fontFamily: themeOverrides.fontFamily ?? Theme.font.family
    property int fontWeight: themeOverrides.fontWeight ?? Theme.font.weight
    property int iconSize: themeOverrides.iconSize ?? Theme.icon.size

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
    font.family: root.fontFamily
    font.pixelSize: root.iconSize
    font.weight: root.fontWeight

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: Quickshell.execDetached(["sh", "-c", root.clickCommand])
    }
}
