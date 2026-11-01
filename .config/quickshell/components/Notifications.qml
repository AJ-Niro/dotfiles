import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import "../config"

// swaync status (count, do-not-disturb, panel open)
// Left click toggles the panel, right click toggles DND, middle click clears all
Item {
    id: root

    // --- Typography (defaults from Theme, per-component overrides in Theme.overrides.notifications) ---
    readonly property var themeOverrides: Theme.overrides.notifications ?? ({})
    property string fontFamily: themeOverrides.fontFamily ?? Theme.font.family
    property int fontSize: themeOverrides.fontSize ?? Theme.font.size
    property int fontWeight: themeOverrides.fontWeight ?? Theme.font.weight
    property int iconSize: themeOverrides.iconSize ?? Theme.icon.size

    property color normalColor: themeOverrides.normalColor ?? Theme.foreground
    property color unreadColor: themeOverrides.unreadColor ?? Theme.yellow
    property color dndColor: themeOverrides.dndColor ?? Theme.gray
    property color panelOpenColor: themeOverrides.panelOpenColor ?? Theme.blue

    property string icon: Config.notifications.icon
    property string unreadIcon: Config.notifications.unreadIcon
    property string dndIcon: Config.notifications.dndIcon
    property bool showCount: Config.notifications.showCount
    property string togglePanelCommand: Config.notifications.togglePanelCommand
    property string toggleDndCommand: Config.notifications.toggleDndCommand
    property string clearAllCommand: Config.notifications.clearAllCommand
    property int spacingAmount: Config.notifications.spacingAmount

    // --- State (from swaync) ---
    property int count: 0
    property bool dnd: false
    property bool panelOpen: false

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    readonly property string currentIcon: dnd ? root.dndIcon : (count > 0 ? root.unreadIcon : root.icon)
    readonly property color currentColor: {
        if (panelOpen) return root.panelOpenColor
        if (dnd) return root.dndColor
        if (count > 0) return root.unreadColor
        return root.normalColor
    }

    // Prints one JSON line per change: { "count", "dnd", "visible", "inhibited" }
    Process {
        id: subscriber
        running: true
        command: ["swaync-client", "--subscribe"]
        stdout: SplitParser {
            onRead: line => {
                try {
                    const state = JSON.parse(line)
                    root.count = state.count
                    root.dnd = state.dnd
                    root.panelOpen = state.visible
                } catch (e) {}
            }
        }
        // swaync restarted or isn't up yet: try again shortly
        onExited: restartTimer.start()
    }

    Timer {
        id: restartTimer
        interval: 2000
        onTriggered: subscriber.running = true
    }

    RowLayout {
        id: row
        anchors.fill: parent
        spacing: root.spacingAmount

        Text {
            text: root.currentIcon
            color: root.currentColor
            font.family: root.fontFamily
            font.pixelSize: root.iconSize
            font.weight: root.fontWeight
        }

        Text {
            visible: root.showCount && root.count > 0
            text: root.count
            color: root.currentColor
            font.family: root.fontFamily
            font.pixelSize: root.fontSize
            font.weight: root.fontWeight
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: mouse => {
            const command = mouse.button === Qt.RightButton ? root.toggleDndCommand
                : mouse.button === Qt.MiddleButton ? root.clearAllCommand
                : root.togglePanelCommand
            Quickshell.execDetached(["sh", "-c", command])
        }
    }
}
