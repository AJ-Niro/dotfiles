import Quickshell
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts
import "../../config"
import "../common"

// Month calendar below `anchorItem`, right edges aligned. Header arrows,
// scroll and Left/Right change month; clicking the title jumps to today's
// month; Escape or a click outside (other than the bar) closes it.
SnappedPopup {
    id: popup

    required property Item anchorItem
    property date today: new Date()
    // DateTime's Theme.overrides entry (calendar* color keys, fonts)
    property var overrides: ({})

    // --- Colors ---
    property color backgroundColor: overrides.calendarBackground ?? Theme.background
    property color borderColor: overrides.calendarBorderColor ?? Theme.foreground
    property color headerColor: overrides.calendarHeaderColor ?? Theme.foreground
    property color headerHoverColor: overrides.openColor ?? Theme.blue
    property color weekdayColor: overrides.calendarWeekdayColor ?? Theme.blue
    property color dayColor: overrides.calendarDayColor ?? Theme.foreground
    property color otherMonthColor: overrides.calendarOtherMonthColor ?? Theme.gray
    property color todayBackground: overrides.calendarTodayBackground ?? Theme.blue
    property color todayColor: overrides.calendarTodayColor ?? Theme.background
    property color hoverBackground: overrides.calendarHoverBackground ?? Theme.background_alt

    // --- Layout and behavior ---
    property int firstDayOfWeek: Config.dateTime.calendar.firstDayOfWeek // 1 = Monday ... 7 = Sunday
    property string headerFormat: Config.dateTime.calendar.headerFormat
    property string prevIcon: Config.dateTime.calendar.prevIcon
    property string nextIcon: Config.dateTime.calendar.nextIcon
    property int cellSize: Config.dateTime.calendar.cellSize
    property int cellSpacing: Config.dateTime.calendar.cellSpacing
    property int padding: Config.dateTime.calendar.padding
    property int borderWidth: Config.dateTime.calendar.borderWidth
    property int radius: Config.dateTime.calendar.radius
    property int offset: Config.dateTime.calendar.offset // gap below the bar

    // --- State ---
    // Shown month (any day inside it)
    property date shownMonth: new Date()
    readonly property int shownYear: shownMonth.getFullYear()
    readonly property int shownMonthIndex: shownMonth.getMonth()

    // 6 weeks x 7 days starting on firstDayOfWeek
    readonly property var days: {
        const first = new Date(shownYear, shownMonthIndex, 1)
        const leading = (first.getDay() - (popup.firstDayOfWeek % 7) + 7) % 7
        const cells = []
        for (let i = 0; i < 42; i++) {
            cells.push(new Date(shownYear, shownMonthIndex, 1 - leading + i))
        }
        return cells
    }

    readonly property var barWindow: anchorItem.QsWindow.window

    // --- Functions ---
    // Opens on today's month
    function toggle() {
        if (!popup.visible) popup.showMonth(popup.today)
        popup.visible = !popup.visible
    }
    function showMonth(date) {
        popup.shownMonth = new Date(date.getFullYear(), date.getMonth(), 1)
    }
    function shiftMonth(delta) {
        popup.shownMonth = new Date(popup.shownYear, popup.shownMonthIndex + delta, 1)
    }

    visible: false

    implicitWidth: snapUp(content.implicitWidth + popup.padding * 2)
    implicitHeight: snapUp(content.implicitHeight + popup.padding * 2)

    // Below the anchor item, right edges aligned, growing to the left
    anchor.window: barWindow
    anchor.edges: Edges.Top | Edges.Left
    anchor.gravity: Edges.Bottom | Edges.Right
    anchor.rect.x: barWindow
        ? snap(anchorItem.mapToItem(barWindow.contentItem, anchorItem.width, 0).x - implicitWidth)
        : 0
    // below the bar, not the anchor item
    anchor.rect.y: barWindow ? snap(barWindow.height + popup.offset) : 0

    // --- Close on click outside ---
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
        onTriggered: popup.grabReady = popup.visible
    }
    HyprlandFocusGrab {
        active: popup.grabReady
        windows: [popup, popup.barWindow]
        onCleared: popup.visible = false
    }

    // --- UI ---
    // Clickable bold header text that highlights on hover
    component HeaderButton: BarText {
        id: button
        property color normalColor
        property color hoverColor
        signal clicked()

        horizontalAlignment: Text.AlignHCenter
        color: area.containsMouse ? button.hoverColor : button.normalColor
        font.weight: Font.Bold

        ClickArea {
            id: area
            hoverEnabled: true
            onLeftClicked: button.clicked()
        }
    }

    Rectangle {
        anchors.fill: parent
        color: popup.backgroundColor
        border.color: popup.borderColor
        border.width: popup.borderWidth
        radius: popup.radius

        focus: true
        Keys.onEscapePressed: popup.visible = false
        Keys.onLeftPressed: popup.shiftMonth(-1)
        Keys.onRightPressed: popup.shiftMonth(1)

        WheelHandler {
            onWheel: event => popup.shiftMonth(event.angleDelta.y > 0 ? -1 : 1)
        }

        ColumnLayout {
            id: content
            anchors.centerIn: parent
            spacing: popup.cellSpacing

            // Header: ‹ Month Year ›
            RowLayout {
                Layout.fillWidth: true

                HeaderButton {
                    overrides: popup.overrides
                    normalColor: popup.headerColor
                    hoverColor: popup.headerHoverColor
                    text: popup.prevIcon
                    onClicked: popup.shiftMonth(-1)
                }
                HeaderButton {
                    overrides: popup.overrides
                    normalColor: popup.headerColor
                    hoverColor: popup.headerHoverColor
                    Layout.fillWidth: true
                    text: Qt.formatDate(popup.shownMonth, popup.headerFormat)
                    onClicked: popup.showMonth(popup.today)
                }
                HeaderButton {
                    overrides: popup.overrides
                    normalColor: popup.headerColor
                    hoverColor: popup.headerHoverColor
                    text: popup.nextIcon
                    onClicked: popup.shiftMonth(1)
                }
            }

            GridLayout {
                columns: 7
                rowSpacing: popup.cellSpacing
                columnSpacing: popup.cellSpacing

                // Weekday names
                Repeater {
                    model: 7
                    BarText {
                        required property int index
                        overrides: popup.overrides
                        Layout.preferredWidth: popup.cellSize
                        horizontalAlignment: Text.AlignHCenter
                        // Locale.dayName: 0 = Sunday
                        text: Qt.locale().dayName((popup.firstDayOfWeek + index) % 7, Locale.ShortFormat)
                        color: popup.weekdayColor
                    }
                }

                // Days
                Repeater {
                    model: popup.days
                    Rectangle {
                        id: cell
                        required property date modelData
                        readonly property bool inMonth: modelData.getMonth() === popup.shownMonthIndex
                        readonly property bool isToday: modelData.toDateString() === popup.today.toDateString()
                        readonly property color fillColor: {
                            if (isToday) return popup.todayBackground
                            if (cellMouse.containsMouse) return popup.hoverBackground
                            return "transparent"
                        }
                        readonly property color textColor: {
                            if (isToday) return popup.todayColor
                            if (inMonth) return popup.dayColor
                            return popup.otherMonthColor
                        }

                        Layout.preferredWidth: popup.cellSize
                        Layout.preferredHeight: popup.cellSize
                        radius: width / 2
                        color: cell.fillColor

                        BarText {
                            overrides: popup.overrides
                            anchors.centerIn: parent
                            text: cell.modelData.getDate()
                            color: cell.textColor
                            font.weight: cell.isToday ? Font.Bold : defaultWeight
                        }

                        MouseArea {
                            id: cellMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            // Clicking a day of another month jumps to that month
                            onClicked: if (!cell.inMonth) popup.showMonth(cell.modelData)
                        }
                    }
                }
            }
        }
    }
}
