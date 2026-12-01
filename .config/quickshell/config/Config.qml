pragma Singleton
import Quickshell
import QtQuick

// Layout and behavior per component. Keys match each component's property
// names; components read them as defaults, so a single instance can still
// override any value (e.g. `Battery { showPercentage: false }`).
// Typography and colors live in Theme.qml. Sizes wrapped in Theme.scaled()
// stay proportional to Theme.font.size; borders, hairlines and screen offsets
// are fixed on purpose.
QtObject {
    readonly property QtObject bar: QtObject {
        readonly property int height: Theme.scaled(34)
        readonly property int horizontalPadding: Theme.scaled(12)
        readonly property int sectionsSpacing: Theme.scaled(12)
    }

    // common/Tooltip.qml (SystemTray, WorkspaceWindows and Wifi hovers)
    readonly property QtObject tooltip: QtObject {
        readonly property int paddingH: Theme.scaled(8)   // per side
        readonly property int paddingV: Theme.scaled(6)   // per side
        readonly property int borderWidth: 1
        readonly property int radius: 4
        readonly property int offset: 6     // gap below the hovered item
    }

    readonly property QtObject workspaces: QtObject {
        readonly property int workspaceCount: 8 // split in two groups around the separator
        readonly property int itemSpacing: Theme.scaled(5)
        readonly property string separatorIcon: "󰧾"
        readonly property int ringSize: Theme.scaled(20)
        readonly property int ringBorderWidth: Math.max(1, Theme.scaled(2))
        readonly property int activeDotSize: Theme.scaled(12)
        readonly property int hasWindowsDotSize: Theme.scaled(6)
    }

    readonly property QtObject workspaceWindows: QtObject {
        readonly property int itemSpacing: Theme.scaled(12)
        readonly property int maxTitleLength: 40
        readonly property int itemExtraHeight: 4 // room for the focused underline
        readonly property int focusedUnderlineHeight: 2
        readonly property int focusedUnderlineOverhang: 2
        readonly property real focusedUnderlineGap: 1.5
        readonly property string emptyText: "No windows"
        readonly property real emptyTextOpacity: 0.5
    }

    readonly property QtObject systemTray: QtObject {
        readonly property int itemSpacing: Theme.scaled(10)
        // Case-insensitive substring match against each item's id/title
        readonly property var blacklist: ["network"]
    }

    readonly property QtObject cpuTemp: QtObject {
        // First hwmon sensor whose name matches wins (AMD: k10temp/zenpower, Intel: coretemp)
        readonly property var sensorNames: ["k10temp", "zenpower", "coretemp"]
        readonly property int interval: 2000 // ms between reads
        readonly property int warmThreshold: 70 // °C
        readonly property int criticalThreshold: 85 // °C
        readonly property string icon: "󰔏"
        readonly property string clickCommand: "kitty -e btop"
        readonly property int spacingAmount: Theme.scaled(5)
    }

    readonly property QtObject wifi: QtObject {
        readonly property bool showName: true // SSID / status text next to the icon
        // The label always takes this text's width so the widget never changes size;
        // longer SSIDs end in "…" and show the full name in a tooltip on hover
        readonly property string labelWidthText: "Disconnected"
        readonly property var signalIcons: ["󰤟", "󰤢", "󰤥", "󰤨"] // weakest -> strongest
        readonly property string wiredIcon: "󰈀"
        readonly property string wiredText: "Ethernet"
        readonly property string disconnectedIcon: "󰤮"
        readonly property string disconnectedText: "Disconnected"
        readonly property string offIcon: "󰤭"
        readonly property string offText: "Off"
        readonly property string clickCommand: "kitty -e wlctl"
        readonly property int spacingAmount: Theme.scaled(5)
    }

    // Default Pipewire source; left click toggles mute (same state as XF86AudioMicMute),
    // right click opens the mixer
    readonly property QtObject microphone: QtObject {
        readonly property string internalIcon: "󰍬"
        readonly property string internalMutedIcon: "󰍭"
        readonly property string externalIcon: "󰋎"      // headset
        readonly property string externalMutedIcon: "󰋐" // headset off
        // Sources on these buses always count as external; on other buses (pci) the
        // active port decides (anything but the internal mic, e.g. a jack, is external)
        readonly property var externalBuses: ["usb", "bluetooth"]
        readonly property string rightClickCommand: "kitty -e wiremix --tab input"
    }

    // Default adapter state only (no device names); click opens bluetui
    readonly property QtObject bluetooth: QtObject {
        readonly property string onIcon: "󰂯"        // enabled, nothing connected
        readonly property string connectedIcon: "󰂱" // at least one device connected
        readonly property string offIcon: "󰂲"       // disabled, blocked (rfkill) or no adapter
        readonly property string clickCommand: "kitty -e bluetui"
    }

    readonly property QtObject battery: QtObject {
        readonly property int spacingAmount: Theme.scaled(5)
        readonly property int lowThreshold: 30
        readonly property int criticalThreshold: 20
        readonly property bool showPercentage: true
        // Emptiest -> fullest, each covering an equal share of 0-100%
        readonly property var levelIcons: ["󰁺", "󰁻", "󰁼", "󰁽", "󰁾", "󰁿", "󰂀", "󰂁", "󰂂", "󰁹"]
        readonly property string chargingIcon: "󰂄"
        readonly property string fullIcon: "󰁹"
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
        readonly property int groupSpacing: Theme.scaled(3)
        readonly property int iconSpacing: Theme.scaled(5)

        // Calendar popup (click the date/time)
        readonly property QtObject calendar: QtObject {
            readonly property int firstDayOfWeek: 7 // 1 = Monday ... 7 = Sunday
            readonly property string headerFormat: "MMMM yyyy"
            readonly property string prevIcon: "󰅁"
            readonly property string nextIcon: "󰅂"
            readonly property int cellSize: Theme.scaled(32)
            readonly property int cellSpacing: Theme.scaled(4)
            readonly property int padding: Theme.scaled(12)
            readonly property int borderWidth: 1
            readonly property int radius: 6
            readonly property int offset: 6 // gap below the bar
        }
    }

    // swaync status; left click panel, right click DND, middle click clear all
    readonly property QtObject notifications: QtObject {
        readonly property string icon: "󰂚"       // no notifications
        readonly property string unreadIcon: "󰂞" // pending notifications
        readonly property string dndIcon: "󰂛"    // do not disturb
        readonly property bool showCount: true    // number next to the icon when > 0
        readonly property string togglePanelCommand: "swaync-client -t -sw"
        readonly property string toggleDndCommand: "swaync-client -d -sw"
        readonly property string clearAllCommand: "swaync-client -C -sw"
        readonly property int spacingAmount: Theme.scaled(5)
    }

    // BrightnessOSD + VolumeOSD
    readonly property QtObject osd: QtObject {
        readonly property int hideDelay: 1500
        readonly property int barWidth: Theme.scaled(160)
        readonly property int barHeight: Theme.scaled(8)
        readonly property int contentSpacing: Theme.scaled(10)
        readonly property int paddingH: Theme.scaled(16)
        readonly property int paddingV: Theme.scaled(12)
        readonly property int bottomMargin: 40
        readonly property int borderWidth: 1
        readonly property int animationDuration: 120

        readonly property QtObject volume: QtObject {
            readonly property string mutedIcon: "󰝟"
            readonly property string zeroIcon: "󰕿"
            readonly property string lowIcon: "󰖀"   // 1-49%
            readonly property string highIcon: "󰕾"  // 50%+
        }

        readonly property QtObject brightness: QtObject {
            readonly property string icon: "󰃞"
        }
    }
}
