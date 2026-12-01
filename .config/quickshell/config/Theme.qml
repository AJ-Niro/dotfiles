pragma Singleton
import QtQuick

QtObject {
    id: theme

    // --------------------
    // ---- TYPOGRAPHY ----
    // --------------------
    readonly property QtObject font: QtObject {
        readonly property string family: "CaskaydiaCove Nerd Font Propo"
        readonly property int size: 14
        readonly property int weight: Font.Normal // Font.Bold, Font.DemiBold, ...
    }

    // Sizes wrapped in scaled() were designed at this font size and grow/shrink
    // with font.size, e.g. scaled(20) is 20 at 14px and 26 at 18px.
    readonly property int designFontSize: 14
    readonly property real fontScale: font.size / designFontSize

    function scaled(designValue) {
        return Math.round(designValue * fontScale)
    }

    readonly property QtObject icon: QtObject {
        readonly property int size: theme.scaled(16) // tray + battery
    }

    // -------------------
    // ---- OVERRIDES ----
    // -------------------
    // Per-component exceptions to the globals above and the palette below.
    // Every component reads fontFamily, fontSize and fontWeight through
    // common/BarText (and BarIcon); iconSize applies wherever a BarIcon or a
    // tray image is sized. Keys not listed for a component are ignored, and any
    // omitted key falls back to the default shown here.
    //
    //   bluetooth         iconSize, onColor=foreground, connectedColor=blue,
    //                     offColor=gray, blockedColor=red
    //   wifi              iconSize, connectedColor=foreground,
    //                     disconnectedColor=red, offColor=gray
    //   cpuTemp           iconSize, normalColor=foreground, warmColor=yellow,
    //                     criticalColor=red
    //   battery           iconSize, normalColor=foreground, chargingColor=green,
    //                     lowColor=red, criticalColor=red_dark
    //   microphone        iconSize, activeColor=foreground, mutedColor=red,
    //                     unavailableColor=gray
    //   notifications     iconSize, normalColor=foreground, unreadColor=yellow,
    //                     dndColor=gray, panelOpenColor=blue,
    //                     unavailableColor=gray
    //   dateTime          textColor=foreground, iconColor=foreground,
    //                     openColor=blue, calendarBackground=background,
    //                     calendarBorderColor=foreground,
    //                     calendarHeaderColor=foreground,
    //                     calendarWeekdayColor=blue, calendarDayColor=foreground,
    //                     calendarOtherMonthColor=gray,
    //                     calendarTodayBackground=blue,
    //                     calendarTodayColor=background,
    //                     calendarHoverBackground=background_alt
    //   workspaces        iconSize, background=transparent,
    //                     accentColor=foreground, notificationColor=green
    //   workspaceWindows  iconSize, focusedUnderlineColor=blue,
    //                     emptyTextColor=foreground
    //   systemTray        iconSize
    //   osd               iconSize, background=background, borderColor=foreground,
    //                     trackColor=gray, fillColor=blue, textColor=foreground
    //
    // Components with a hover tooltip (systemTray, wifi, workspaceWindows) also
    // read tooltipBackground=background, tooltipBorderColor=foreground and
    // tooltipTextColor=foreground.
    readonly property var overrides: ({
        osd: { iconSize: theme.scaled(20) },              // BrightnessOSD + VolumeOSD icon
        workspaceWindows: { iconSize: theme.scaled(20) }, // app icons in the bar
        workspaces: { iconSize: theme.scaled(30) },       // separator glyph between workspace groups
    })

    // ---------------------------
    // ---- TOKYO NIGHT THEME ----
    // ---------------------------
    readonly property color background: "#1a1b26"
    readonly property color foreground: "#c0caf5"
    readonly property color black: "#15161e"
    readonly property color red: "#f7768e"
    readonly property color red_dark: "#db4b4b"
    readonly property color green: "#9ece6a"
    readonly property color yellow: "#e0af68"
    readonly property color blue: "#7aa2f7"
    readonly property color magenta: "#bb9af7"
    readonly property color cyan: "#7dcfff"
    readonly property color white: "#a9b1d6"
    readonly property color gray: "#414868"
    readonly property color background_alt: "#1f2335"
    readonly property color foreground_alt: "#a9b1d6"
}
