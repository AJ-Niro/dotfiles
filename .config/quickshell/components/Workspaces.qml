import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts
import "../config"

RowLayout {
    id: root

    // --- Typography (defaults from Theme, per-component overrides in Theme.overrides.workspaces) ---
    readonly property var themeOverrides: Theme.overrides.workspaces ?? ({})
    property string fontFamily: themeOverrides.fontFamily ?? Theme.font.family
    property int fontSize: themeOverrides.fontSize ?? Theme.font.size
    property int fontWeight: themeOverrides.fontWeight ?? Theme.font.weight
    property int iconSize: themeOverrides.iconSize ?? Theme.icon.size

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

    spacing: itemSpacing

    component WorkspaceCircle: Rectangle {
      property int wsIndex

      property bool isActive: Hyprland.focusedWorkspace?.id === (wsIndex + 1)
      property var windowsInWs: Hyprland.toplevels.values.filter(
          t => t.workspace && t.workspace.id === wsIndex + 1
      )
      property bool hasWindows: windowsInWs.length > 0
      property bool hasNotification: windowsInWs.some(t => t.urgent === true)

      function dotColor() {
          if (hasNotification) return root.notificationColor
          if (isActive || hasWindows) return root.accentColor
          return root.background
      }

      function dotSize() {
          if (isActive) return root.activeDotSize
          if (hasWindows) return root.hasWindowsDotSize
          return 0
      }

      function borderColor() {
          if (hasNotification) return root.notificationColor
          return root.accentColor
      }

      width: root.ringSize
      height: width
      radius: width / 2
      color: root.background
      border.color: borderColor()
      border.width: root.ringBorderWidth

      Rectangle {
          anchors.centerIn: parent
          width: dotSize()
          height: width
          radius: width / 2
          color: dotColor()
      }
    }

    Repeater {
      model: root.firstGroupCount
      delegate: WorkspaceCircle { wsIndex: index }
    }

    Text {
      text: root.separatorIcon
      color: root.accentColor 
      font.family: root.fontFamily
      font.pixelSize: root.iconSize
      font.weight: root.fontWeight
    }

    Repeater {
      model: root.secondGroupCount
      delegate: WorkspaceCircle { wsIndex: index + root.firstGroupCount }
    }
}
