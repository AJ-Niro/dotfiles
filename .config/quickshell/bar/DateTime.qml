import Quickshell
import QtQuick
import QtQuick.Layouts
import "../config"
import "../common"
import "../popups"

// Date + time; click opens a month calendar below it
Item {
    id: root

    // --- Typography (defaults from Theme, per-component overrides in Theme.overrides.dateTime) ---
    readonly property var themeOverrides: Theme.overrides.dateTime ?? ({})

    property string timeFormat: Config.dateTime.timeFormat
    property string dateFormat: Config.dateTime.dateFormat
    property bool showDate: Config.dateTime.showDate
    property bool showIcons: Config.dateTime.showIcons

    property string calendarIcon: Config.dateTime.calendarIcon
    property string clockIcon: Config.dateTime.clockIcon

    property color textColor: themeOverrides.textColor ?? Theme.foreground
    property color iconColor: themeOverrides.iconColor ?? Theme.foreground
    property color openColor: themeOverrides.openColor ?? Theme.blue

    property int groupSpacing: Config.dateTime.groupSpacing
    property int iconSpacing: Config.dateTime.iconSpacing

    property int precision: Config.dateTime.precision

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    SystemClock {
        id: clock
        precision: root.precision
    }

    // --- Bar view ---
    RowLayout {
        id: row
        anchors.fill: parent
        spacing: root.groupSpacing

        RowLayout {
            visible: root.showDate
            spacing: root.iconSpacing

            BarText {
                overrides: root.themeOverrides
                visible: root.showIcons
                text: root.calendarIcon
                color: calendar.visible ? root.openColor : root.iconColor
                Layout.alignment: Qt.AlignVCenter
            }

            BarText {
                overrides: root.themeOverrides
                text: Qt.formatDateTime(clock.date, root.dateFormat)
                color: calendar.visible ? root.openColor : root.textColor
                Layout.alignment: Qt.AlignVCenter
            }
        }

        RowLayout {
            spacing: root.iconSpacing

            BarText {
                overrides: root.themeOverrides
                visible: root.showIcons
                text: root.clockIcon
                color: root.iconColor
                Layout.alignment: Qt.AlignVCenter
            }

            BarText {
                overrides: root.themeOverrides
                text: Qt.formatDateTime(clock.date, root.timeFormat)
                color: root.textColor
                Layout.alignment: Qt.AlignVCenter
            }
        }
    }

    ClickArea {
        onLeftClicked: calendar.toggle()
    }

    CalendarPopup {
        id: calendar
        anchorItem: root
        today: clock.date
        overrides: root.themeOverrides
    }
}
