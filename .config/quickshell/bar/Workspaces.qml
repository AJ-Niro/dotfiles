import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts
import "../config"
import "../common"

// Workspace rings around a separator: dot = active / has windows, green = urgent
Item {
    id: root

    // --- Typography (defaults from Theme, per-component overrides in Theme.overrides.workspaces) ---
    readonly property var themeOverrides: Theme.overrides.workspaces ?? ({})

    property int workspaceCount: Config.workspaces.workspaceCount
    property int itemSpacing: Config.workspaces.itemSpacing

    property string separatorIcon: Config.workspaces.separatorIcon

    property int ringSize: Config.workspaces.ringSize
    property int ringBorderWidth: Config.workspaces.ringBorderWidth

    property int activeDotSize: Config.workspaces.activeDotSize
    property int hasWindowsDotSize: Config.workspaces.hasWindowsDotSize

    property color background: themeOverrides.background ?? "transparent"
    property color accentColor: themeOverrides.accentColor ?? Theme.foreground
    property color notificationColor: themeOverrides.notificationColor ?? Theme.green

    // Workspaces split in two groups around the separator; with an odd count
    // the extra one goes to the second group (e.g. 7 -> 3 | 4)
    readonly property int firstGroupCount: Math.floor(workspaceCount / 2)
    readonly property int secondGroupCount: workspaceCount - firstGroupCount

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    // workspaceId -> windows[], built once instead of one pass per circle
    readonly property var windowsByWorkspace: {
        const map = {}
        for (const toplevel of Hyprland.toplevels.values) {
            const workspaceId = toplevel.workspace?.id
            if (workspaceId === undefined) continue
            if (!map[workspaceId]) map[workspaceId] = []
            map[workspaceId].push(toplevel)
        }
        return map
    }

    component WorkspaceCircle: Rectangle {
        id: circle
        required property int index
        required property int wsIndex
        required property var windowsInWs

        readonly property bool isActive: Hyprland.focusedWorkspace?.id === (wsIndex + 1)
        readonly property bool hasWindows: windowsInWs.length > 0
        readonly property bool hasNotification: windowsInWs.some(t => t.urgent === true)

        readonly property color dotColor: {
            if (hasNotification) return root.notificationColor
            if (isActive || hasWindows) return root.accentColor
            return root.background
        }

        readonly property int dotSize: {
            if (isActive) return root.activeDotSize
            if (hasWindows) return root.hasWindowsDotSize
            return 0
        }

        readonly property color borderColor: hasNotification ? root.notificationColor : root.accentColor

        width: root.ringSize
        height: width
        radius: width / 2
        color: root.background
        border.color: circle.borderColor
        border.width: root.ringBorderWidth

        Rectangle {
            anchors.centerIn: parent
            width: circle.dotSize
            height: width
            radius: width / 2
            color: circle.dotColor
        }
    }

    RowLayout {
        id: row
        anchors.fill: parent
        spacing: root.itemSpacing

        Repeater {
            model: root.firstGroupCount
            delegate: WorkspaceCircle {
                wsIndex: index
                windowsInWs: root.windowsByWorkspace[index + 1] ?? []
            }
        }

        BarIcon {
            overrides: root.themeOverrides
            text: root.separatorIcon
            color: root.accentColor
        }

        Repeater {
            model: root.secondGroupCount
            delegate: WorkspaceCircle {
                wsIndex: index + root.firstGroupCount
                windowsInWs: root.windowsByWorkspace[wsIndex + 1] ?? []
            }
        }
    }
}
