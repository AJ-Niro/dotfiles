import Quickshell
import Quickshell.Services.SystemTray
import QtQuick
import QtQuick.Layouts
import "../config"

RowLayout {
    id: root

    // --- Typography (defaults from Theme, per-component overrides in Theme.overrides.systemTray) ---
    readonly property var themeOverrides: Theme.overrides.systemTray ?? ({})
    property string fontFamily: themeOverrides.fontFamily ?? Theme.font.family
    property int fontSize: themeOverrides.fontSize ?? Theme.font.size
    property int fontWeight: themeOverrides.fontWeight ?? Theme.font.weight
    property int iconSize: themeOverrides.iconSize ?? Theme.icon.size

    property int itemSpacing: Config.systemTray.itemSpacing
    property int tooltipPaddingH: Config.tooltip.paddingH
    property int tooltipPaddingV: Config.tooltip.paddingV
    property int tooltipBorderWidth: Config.tooltip.borderWidth
    property int tooltipRadius: Config.tooltip.radius
    property int tooltipOffset: Config.tooltip.offset

    property color tooltipBackground: themeOverrides.tooltipBackground ?? Theme.background
    property color tooltipTextColor: themeOverrides.tooltipTextColor ?? Theme.foreground
    property color tooltipBorderColor: themeOverrides.tooltipBorderColor ?? Theme.foreground

    // Match against each item's id/title — case-insensitive substring match
    property var blacklist: Config.systemTray.blacklist

    spacing: root.itemSpacing

    function isBlacklisted(item) {
        const haystack = ((item.id || "") + " " + (item.title || "")).toLowerCase()
        return root.blacklist.some(term => haystack.includes(term.toLowerCase()))
    }

    Repeater {
        model: SystemTray.items

        delegate: Item {
            id: trayItem
            required property var modelData

            visible: !root.isBlacklisted(modelData)
            implicitWidth: visible ? root.iconSize : 0
            implicitHeight: root.iconSize
            Layout.alignment: Qt.AlignVCenter

            Image {
                anchors.fill: parent
                source: trayItem.modelData.icon
                fillMode: Image.PreserveAspectFit
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onClicked: trayItem.modelData.activate()
                onEntered: {
                    tooltipWindow.hoveredItem = trayItem
                    tooltipWindow.titleText = trayItem.modelData.tooltipTitle || trayItem.modelData.title || ""
                    tooltipWindow.visible = tooltipWindow.titleText.length > 0
                }
                onExited: {
                    tooltipWindow.visible = false
                }
            }
        }
    }

    // --- Floating tooltip window ---
    PopupWindow {
        id: tooltipWindow
        visible: false
        color: "transparent"

        property var hoveredItem: null
        property string titleText: ""

        anchor.window: hoveredItem ? hoveredItem.QsWindow.window : null
        anchor.rect.x: hoveredItem
            ? hoveredItem.mapToItem(hoveredItem.QsWindow.window.contentItem, 0, 0).x
            : 0
        anchor.rect.y: hoveredItem
            ? hoveredItem.mapToItem(hoveredItem.QsWindow.window.contentItem, 0, hoveredItem.height + root.tooltipOffset).y
            : 0

        implicitWidth: tooltipText.implicitWidth + root.tooltipPaddingH * 2
        implicitHeight: tooltipText.implicitHeight + root.tooltipPaddingV * 2

        Rectangle {
            anchors.fill: parent
            color: root.tooltipBackground
            border.color: root.tooltipBorderColor
            border.width: root.tooltipBorderWidth
            radius: root.tooltipRadius

            Text {
                id: tooltipText
                anchors.centerIn: parent
                text: tooltipWindow.titleText
                color: root.tooltipTextColor
                font.family: root.fontFamily
                font.pixelSize: root.fontSize
                font.weight: root.fontWeight
            }
        }
    }
}
