import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import "../config"
import "../common"

// swaync status (count, do-not-disturb, panel open)
// Left click toggles the panel, right click toggles DND, middle click clears all
Item {
    id: root

    // --- Typography (defaults from Theme, per-component overrides in Theme.overrides.notifications) ---
    readonly property var themeOverrides: Theme.overrides.notifications ?? ({})

    property color normalColor: themeOverrides.normalColor ?? Theme.foreground
    property color unreadColor: themeOverrides.unreadColor ?? Theme.yellow
    property color dndColor: themeOverrides.dndColor ?? Theme.gray
    property color panelOpenColor: themeOverrides.panelOpenColor ?? Theme.blue
    property color unavailableColor: themeOverrides.unavailableColor ?? Theme.gray

    property string icon: Config.notifications.icon
    property string unreadIcon: Config.notifications.unreadIcon
    property string dndIcon: Config.notifications.dndIcon
    property bool showCount: Config.notifications.showCount
    property string togglePanelCommand: Config.notifications.togglePanelCommand
    property string toggleDndCommand: Config.notifications.toggleDndCommand
    property string clearAllCommand: Config.notifications.clearAllCommand
    property int spacingAmount: Config.notifications.spacingAmount

    // --- State (from swaync) ---
    // False until the first state line of the current subscription, and again
    // whenever it stops (swaync down or restarting): count/dnd are stale then
    property bool available: false
    property int count: 0
    property bool dnd: false
    property bool panelOpen: false

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    enum Status { Unavailable, Idle, Unread, Dnd }

    readonly property int status: {
        if (!available) return Notifications.Status.Unavailable
        if (dnd) return Notifications.Status.Dnd
        if (count > 0) return Notifications.Status.Unread
        return Notifications.Status.Idle
    }

    // Status -> { icon, color }
    readonly property var statusStyles: ({
        [Notifications.Status.Unavailable]: { icon: root.icon, color: root.unavailableColor },
        [Notifications.Status.Idle]: { icon: root.icon, color: root.normalColor },
        [Notifications.Status.Unread]: { icon: root.unreadIcon, color: root.unreadColor },
        [Notifications.Status.Dnd]: { icon: root.dndIcon, color: root.dndColor }
    })
    readonly property var style: statusStyles[status]

    // An open panel overrides the status color, but not the icon
    readonly property color currentColor: available && panelOpen ? root.panelOpenColor : style.color

    // Prints one JSON line per change: { "count", "dnd", "visible", "inhibited" }.
    // Restarts by itself when swaync restarts or isn't up yet.
    PersistentProcess {
        command: ["swaync-client", "--subscribe"]
        stdout: SplitParser {
            onRead: line => {
                try {
                    const state = JSON.parse(line)
                    root.count = state.count
                    root.dnd = state.dnd
                    root.panelOpen = state.visible
                    root.available = true
                } catch (e) {
                    console.warn("Notifications:", e)
                }
            }
        }
        onRunningChanged: if (!running) root.available = false
    }

    RowLayout {
        id: row
        anchors.fill: parent
        spacing: root.spacingAmount

        BarIcon {
            overrides: root.themeOverrides
            text: root.style.icon
            color: root.currentColor
        }

        BarText {
            overrides: root.themeOverrides
            visible: root.available && root.showCount && root.count > 0
            text: root.count
            color: root.currentColor
        }
    }

    ClickArea {
        leftCommand: root.togglePanelCommand
        rightCommand: root.toggleDndCommand
        middleCommand: root.clearAllCommand
    }
}
