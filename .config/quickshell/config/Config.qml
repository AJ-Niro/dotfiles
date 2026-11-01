pragma Singleton
import Quickshell
import QtQuick

// Layout and behavior per component. Keys match each component's property
// names; components read them as defaults, so a single instance can still
// override any value (e.g. `Battery { showPercentage: false }`).
// Typography and colors live in Theme.qml. Values marked "scaled" follow
// Theme.font.size (see Theme.fontScale).
QtObject {
  readonly property QtObject bar: QtObject {
    readonly property int height: Math.round(34 * Theme.fontScale) // scaled
    readonly property int horizontalPadding: 12
    readonly property int sectionsSpacing: 12
  }

  // Shared by the SystemTray and WorkspaceWindows hover tooltips
  readonly property QtObject tooltip: QtObject {
    readonly property int paddingH: 8   // per side
    readonly property int paddingV: 6   // per side
    readonly property int borderWidth: 1
    readonly property int radius: 4
    readonly property int offset: 6     // gap below the hovered item
  }

  readonly property QtObject workspaces: QtObject {
    readonly property int workspaceCount: 8 // split in two groups around the separator
    readonly property int itemSpacing: 5
    readonly property string separatorIcon: "󰧾"
    // scaled
    readonly property int ringSize: Math.round(20 * Theme.fontScale)
    readonly property int ringBorderWidth: Math.max(1, Math.round(2 * Theme.fontScale))
    readonly property int activeDotSize: Math.round(12 * Theme.fontScale)
    readonly property int hasWindowsDotSize: Math.round(6 * Theme.fontScale)
  }

  readonly property QtObject workspaceWindows: QtObject {
    readonly property int itemSpacing: 12
    readonly property int maxTitleLength: 40
    readonly property int itemExtraHeight: 4 // room for the focused underline
    readonly property int focusedUnderlineHeight: 2
    readonly property int focusedUnderlineOverhang: 2
    readonly property real focusedUnderlineGap: 1.5
    readonly property string emptyText: "No windows"
    readonly property real emptyTextOpacity: 0.5
  }

  readonly property QtObject systemTray: QtObject {
    readonly property int itemSpacing: 10
    // Case-insensitive substring match against each item's id/title
    readonly property var blacklist: ["network"]
  }

  readonly property QtObject battery: QtObject {
    readonly property int spacingAmount: 5
    readonly property int lowThreshold: 30
    readonly property int criticalThreshold: 20
    readonly property bool showPercentage: true
  }

  readonly property QtObject dateTime: QtObject {
    readonly property string timeFormat: "hh:mm"
    readonly property string dateFormat: "ddd, MMM d"
    // SystemClock.Seconds if timeFormat includes "ss"
    readonly property int precision: SystemClock.Minutes
    readonly property bool showDate: true
    readonly property bool showIcons: true
    readonly property string calendarIcon: "󰃭"
    readonly property string clockIcon: "/"
    readonly property int groupSpacing: 3
    readonly property int iconSpacing: 5
  }

  // BrightnessOSD + VolumeOSD
  readonly property QtObject osd: QtObject {
    readonly property int hideDelay: 1500
    readonly property int barWidth: 160
    readonly property int barHeight: 8
    readonly property int contentSpacing: 10
    readonly property int paddingH: 16
    readonly property int paddingV: 12
    readonly property int bottomMargin: 40
    readonly property int borderWidth: 1
    readonly property int animationDuration: 120
  }
}
