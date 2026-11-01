import Quickshell
import QtQuick
import QtQuick.Layouts
import "../config"

RowLayout {
    id: root

    // --- Typography (defaults from Theme, per-component overrides in Theme.overrides.dateTime) ---
    readonly property var themeOverrides: Theme.overrides.dateTime ?? ({})
    property string fontFamily: themeOverrides.fontFamily ?? Theme.font.family
    property int fontSize: themeOverrides.fontSize ?? Theme.font.size
    property int fontWeight: themeOverrides.fontWeight ?? Theme.font.weight

    property string timeFormat: "hh:mm"
    property string dateFormat: "ddd, MMM d"
    property bool showDate: true
    property bool showIcons: true

    property string calendarIcon: "󰃭"
    property string clockIcon: "/"

    property color textColor: themeOverrides.textColor ?? Theme.foreground
    property color iconColor: themeOverrides.iconColor ?? Theme.foreground

    property int groupSpacing: 3
    property int iconSpacing: 5

    // SystemClock.Minutes is the default since seconds aren't shown by default.
    // Switch to SystemClock.Seconds if you set timeFormat to include "ss".
    property int precision: SystemClock.Minutes

    spacing: root.groupSpacing

    SystemClock {
        id: clock
        precision: root.precision
    }

    RowLayout {
        visible: root.showDate
        spacing: root.iconSpacing

        Text {
            visible: root.showIcons
            text: root.calendarIcon
            color: root.iconColor
            font.family: root.fontFamily
            font.pixelSize: root.fontSize
            font.weight: root.fontWeight
            Layout.alignment: Qt.AlignVCenter
        }

        Text {
            text: Qt.formatDateTime(clock.date, root.dateFormat)
            color: root.textColor
            font.family: root.fontFamily
            font.pixelSize: root.fontSize
            font.weight: root.fontWeight
            Layout.alignment: Qt.AlignVCenter
        }
    }

    RowLayout {
        spacing: root.iconSpacing

        Text {
            visible: root.showIcons
            text: root.clockIcon
            color: root.iconColor
            font.family: root.fontFamily
            font.pixelSize: root.fontSize
            font.weight: root.fontWeight
            Layout.alignment: Qt.AlignVCenter
        }

        Text {
            text: Qt.formatDateTime(clock.date, root.timeFormat)
            color: root.textColor
            font.family: root.fontFamily
            font.pixelSize: root.fontSize
            font.weight: root.fontWeight
            Layout.alignment: Qt.AlignVCenter
        }
    }
}
