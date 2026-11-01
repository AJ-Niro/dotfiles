import Quickshell
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts
import "../config"

// Date + time; click opens a month calendar below it
Item {
    id: root

    // --- Typography (defaults from Theme, per-component overrides in Theme.overrides.dateTime) ---
    readonly property var themeOverrides: Theme.overrides.dateTime ?? ({})
    property string fontFamily: themeOverrides.fontFamily ?? Theme.font.family
    property int fontSize: themeOverrides.fontSize ?? Theme.font.size
    property int fontWeight: themeOverrides.fontWeight ?? Theme.font.weight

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

    // --- Calendar popup ---
    property color calendarBackground: themeOverrides.calendarBackground ?? Theme.background
    property color calendarBorderColor: themeOverrides.calendarBorderColor ?? Theme.foreground
    property color calendarHeaderColor: themeOverrides.calendarHeaderColor ?? Theme.foreground
    property color calendarWeekdayColor: themeOverrides.calendarWeekdayColor ?? Theme.blue
    property color calendarDayColor: themeOverrides.calendarDayColor ?? Theme.foreground
    property color calendarOtherMonthColor: themeOverrides.calendarOtherMonthColor ?? Theme.gray
    property color calendarTodayBackground: themeOverrides.calendarTodayBackground ?? Theme.blue
    property color calendarTodayColor: themeOverrides.calendarTodayColor ?? Theme.background
    property color calendarHoverBackground: themeOverrides.calendarHoverBackground ?? Theme.background_alt

    property int calendarFirstDayOfWeek: Config.dateTime.calendarFirstDayOfWeek
    property string calendarHeaderFormat: Config.dateTime.calendarHeaderFormat
    property string calendarPrevIcon: Config.dateTime.calendarPrevIcon
    property string calendarNextIcon: Config.dateTime.calendarNextIcon
    property int calendarCellSize: Config.dateTime.calendarCellSize
    property int calendarCellSpacing: Config.dateTime.calendarCellSpacing
    property int calendarPadding: Config.dateTime.calendarPadding
    property int calendarBorderWidth: Config.dateTime.calendarBorderWidth
    property int calendarRadius: Config.dateTime.calendarRadius
    property int calendarOffset: Config.dateTime.calendarOffset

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

            Text {
                visible: root.showIcons
                text: root.calendarIcon
                color: calendar.visible ? root.openColor : root.iconColor
                font.family: root.fontFamily
                font.pixelSize: root.fontSize
                font.weight: root.fontWeight
                Layout.alignment: Qt.AlignVCenter
            }

            Text {
                text: Qt.formatDateTime(clock.date, root.dateFormat)
                color: calendar.visible ? root.openColor : root.textColor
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

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (!calendar.visible) calendar.showMonth(clock.date)
            calendar.visible = !calendar.visible
        }
    }

    // --- Calendar ---
    PopupWindow {
        id: calendar
        visible: false
        color: "transparent"

        // Shown month (any day inside it)
        property date shownMonth: new Date()
        readonly property int shownYear: shownMonth.getFullYear()
        readonly property int shownMonthIndex: shownMonth.getMonth()

        function showMonth(date) {
            shownMonth = new Date(date.getFullYear(), date.getMonth(), 1)
        }
        function shiftMonth(delta) {
            shownMonth = new Date(shownYear, shownMonthIndex + delta, 1)
        }

        // 6 weeks x 7 days starting on calendarFirstDayOfWeek (1 = Monday ... 7 = Sunday)
        readonly property var days: {
            const first = new Date(shownYear, shownMonthIndex, 1)
            const offset = (first.getDay() - (root.calendarFirstDayOfWeek % 7) + 7) % 7
            const cells = []
            for (let i = 0; i < 42; i++)
                cells.push(new Date(shownYear, shownMonthIndex, 1 - offset + i))
            return cells
        }

        // With fractional scaling (e.g. 1.25) a popup whose position or size isn't a
        // whole number of physical pixels gets resampled and its borders blur, so both
        // are snapped to the smallest logical step that maps to whole pixels (4 at 1.25)
        readonly property var barWindow: root.QsWindow.window
        readonly property real scale: barWindow ? barWindow.devicePixelRatio : 1
        readonly property int pixelStep: {
            for (let step = 1; step <= 8; step++)
                if (Math.abs(step * scale - Math.round(step * scale)) < 0.001) return step
            return 1
        }
        function snap(value) { return Math.round(value / pixelStep) * pixelStep }
        function snapUp(value) { return Math.ceil(value / pixelStep) * pixelStep }

        implicitWidth: snapUp(content.implicitWidth + root.calendarPadding * 2)
        implicitHeight: snapUp(content.implicitHeight + root.calendarPadding * 2)

        // Below the widget, right edges aligned, growing to the left
        anchor.window: barWindow
        anchor.edges: Edges.Top | Edges.Left
        anchor.gravity: Edges.Bottom | Edges.Right
        anchor.rect.x: barWindow ? snap(root.mapToItem(barWindow.contentItem, root.width, 0).x - implicitWidth) : 0
        anchor.rect.y: barWindow ? snap(barWindow.height + root.calendarOffset) : 0 // below the bar, not the text

        // Click outside (other than the bar) or Escape closes it
        // Activated a moment after the popup maps; grabbing in the same frame makes
        // Hyprland treat the popup itself as "outside" and clear on the first click
        property bool grabReady: false
        onVisibleChanged: {
            grabReady = false
            if (visible) grabDelay.restart()
        }
        Timer {
            id: grabDelay
            interval: 50
            onTriggered: calendar.grabReady = calendar.visible
        }

        HyprlandFocusGrab {
            active: calendar.grabReady
            windows: [calendar, root.QsWindow.window]
            onCleared: calendar.visible = false
        }

        Rectangle {
            anchors.fill: parent
            color: root.calendarBackground
            border.color: root.calendarBorderColor
            border.width: root.calendarBorderWidth
            radius: root.calendarRadius

            focus: true
            Keys.onEscapePressed: calendar.visible = false
            Keys.onLeftPressed: calendar.shiftMonth(-1)
            Keys.onRightPressed: calendar.shiftMonth(1)

            // Scroll changes month
            WheelHandler {
                onWheel: event => calendar.shiftMonth(event.angleDelta.y > 0 ? -1 : 1)
            }

            ColumnLayout {
                id: content
                anchors.centerIn: parent
                spacing: root.calendarCellSpacing

                // Header: ‹ Month Year ›  (click the title to jump back to today)
                RowLayout {
                    Layout.fillWidth: true

                    Repeater {
                        model: ["prev", "title", "next"]
                        Text {
                            required property string modelData
                            Layout.fillWidth: modelData === "title"
                            horizontalAlignment: Text.AlignHCenter
                            text: modelData === "prev" ? root.calendarPrevIcon
                                : modelData === "next" ? root.calendarNextIcon
                                : Qt.formatDate(calendar.shownMonth, root.calendarHeaderFormat)
                            color: headerMouse.containsMouse ? root.openColor : root.calendarHeaderColor
                            font.family: root.fontFamily
                            font.pixelSize: root.fontSize
                            font.weight: Font.Bold

                            MouseArea {
                                id: headerMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (parent.modelData === "prev") calendar.shiftMonth(-1)
                                    else if (parent.modelData === "next") calendar.shiftMonth(1)
                                    else calendar.showMonth(clock.date)
                                }
                            }
                        }
                    }
                }

                GridLayout {
                    columns: 7
                    rowSpacing: root.calendarCellSpacing
                    columnSpacing: root.calendarCellSpacing

                    // Weekday names
                    Repeater {
                        model: 7
                        Text {
                            required property int index
                            Layout.preferredWidth: root.calendarCellSize
                            horizontalAlignment: Text.AlignHCenter
                            // Locale.dayName: 0 = Sunday
                            text: Qt.locale().dayName((root.calendarFirstDayOfWeek + index) % 7, Locale.ShortFormat)
                            color: root.calendarWeekdayColor
                            font.family: root.fontFamily
                            font.pixelSize: root.fontSize
                            font.weight: root.fontWeight
                        }
                    }

                    // Days
                    Repeater {
                        model: calendar.days
                        Rectangle {
                            id: cell
                            required property date modelData
                            readonly property bool inMonth: modelData.getMonth() === calendar.shownMonthIndex
                            readonly property bool isToday: modelData.toDateString() === clock.date.toDateString()

                            Layout.preferredWidth: root.calendarCellSize
                            Layout.preferredHeight: root.calendarCellSize
                            radius: width / 2
                            color: isToday ? root.calendarTodayBackground
                                : cellMouse.containsMouse ? root.calendarHoverBackground
                                : "transparent"

                            Text {
                                anchors.centerIn: parent
                                text: cell.modelData.getDate()
                                color: cell.isToday ? root.calendarTodayColor
                                    : cell.inMonth ? root.calendarDayColor
                                    : root.calendarOtherMonthColor
                                font.family: root.fontFamily
                                font.pixelSize: root.fontSize
                                font.weight: cell.isToday ? Font.Bold : root.fontWeight
                            }

                            MouseArea {
                                id: cellMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                // Clicking a day of another month jumps to that month
                                onClicked: if (!cell.inMonth) calendar.showMonth(cell.modelData)
                            }
                        }
                    }
                }
            }
        }
    }
}
