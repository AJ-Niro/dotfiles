import Quickshell
import Quickshell.Services.SystemTray
import QtQuick
import QtQuick.Layouts
import "../config"
import "../common"

// Tray icons; left click activates the item, hover shows its title
Item {
    id: root

    // --- Typography (defaults from Theme, per-component overrides in Theme.overrides.systemTray) ---
    readonly property var themeOverrides: Theme.overrides.systemTray ?? ({})
    property int iconSize: themeOverrides.iconSize ?? Theme.icon.size

    property int itemSpacing: Config.systemTray.itemSpacing

    // Match against each item's id/title — case-insensitive substring match
    property var blacklist: Config.systemTray.blacklist

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    function isBlacklisted(item) {
        const haystack = ((item.id || "") + " " + (item.title || "")).toLowerCase()
        return root.blacklist.some(term => haystack.includes(term.toLowerCase()))
    }

    RowLayout {
        id: row
        anchors.fill: parent
        spacing: root.itemSpacing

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
                        tooltip.target = trayItem
                        tooltip.text = trayItem.modelData.tooltipTitle || trayItem.modelData.title || ""
                        tooltip.shown = true
                    }
                    onExited: tooltip.shown = false
                }
            }
        }
    }

    Tooltip {
        id: tooltip
        overrides: root.themeOverrides
    }
}
