import Quickshell
import QtQuick
import "../../config"

// Hover tooltip below `target`, left edges aligned. Visible while `shown` is
// true and there's text. Sizes come from Config.tooltip; pass the component's
// Theme.overrides entry as `overrides` for its tooltipBackground /
// tooltipTextColor / tooltipBorderColor and font keys.
SnappedPopup {
    id: root

    property Item target: null
    property string text: ""
    property bool shown: false
    property var overrides: ({})

    // null until the target is placed in a window (e.g. while the bar loads)
    readonly property var targetWindow: target ? target.QsWindow.window : null

    visible: shown && targetWindow !== null && text.length > 0

    anchor.window: targetWindow
    anchor.rect.x: targetWindow
        ? snap(target.mapToItem(targetWindow.contentItem, 0, 0).x)
        : 0
    anchor.rect.y: targetWindow
        ? snap(target.mapToItem(targetWindow.contentItem, 0, target.height + Config.tooltip.offset).y)
        : 0

    implicitWidth: snapUp(label.implicitWidth + Config.tooltip.paddingH * 2)
    implicitHeight: snapUp(label.implicitHeight + Config.tooltip.paddingV * 2)

    Rectangle {
        anchors.fill: parent
        color: root.overrides.tooltipBackground ?? Theme.background
        border.color: root.overrides.tooltipBorderColor ?? Theme.foreground
        border.width: Config.tooltip.borderWidth
        radius: Config.tooltip.radius

        BarText {
            id: label
            overrides: root.overrides
            anchors.centerIn: parent
            text: root.text
            color: root.overrides.tooltipTextColor ?? Theme.foreground
        }
    }
}
