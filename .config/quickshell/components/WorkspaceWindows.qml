import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts
import "../config"

RowLayout {
    id: root

    // --- Typography (defaults from Theme, per-component overrides in Theme.overrides.workspaceWindows) ---
    readonly property var themeOverrides: Theme.overrides.workspaceWindows ?? ({})
    property string fontFamily: themeOverrides.fontFamily ?? Theme.font.family
    property int fontSize: themeOverrides.fontSize ?? Theme.font.size
    property int fontWeight: themeOverrides.fontWeight ?? Theme.font.weight
    property int iconSize: themeOverrides.iconSize ?? Theme.icon.size

    property int itemSpacing: Config.workspaceWindows.itemSpacing
    property int maxTitleLength: Config.workspaceWindows.maxTitleLength
    property int itemExtraHeight: Config.workspaceWindows.itemExtraHeight
    property int tooltipPaddingH: Config.tooltip.paddingH
    property int tooltipPaddingV: Config.tooltip.paddingV
    property int tooltipBorderWidth: Config.tooltip.borderWidth
    property int tooltipRadius: Config.tooltip.radius
    property int tooltipOffset: Config.tooltip.offset

    property color focusedUnderlineColor: themeOverrides.focusedUnderlineColor ?? Theme.blue
    property int focusedUnderlineHeight: Config.workspaceWindows.focusedUnderlineHeight
    property int focusedUnderlineOverhang: Config.workspaceWindows.focusedUnderlineOverhang
    property real focusedUnderlineGap: Config.workspaceWindows.focusedUnderlineGap
    property string emptyText: Config.workspaceWindows.emptyText
    property real emptyTextOpacity: Config.workspaceWindows.emptyTextOpacity

    property color tooltipBackground: themeOverrides.tooltipBackground ?? Theme.background
    property color tooltipTextColor: themeOverrides.tooltipTextColor ?? Theme.foreground
    property color tooltipBorderColor: themeOverrides.tooltipBorderColor ?? Theme.foreground

    spacing: root.itemSpacing

    property int currentWorkspaceId: Hyprland.focusedWorkspace?.id ?? -1
    property var windows: Hyprland.toplevels.values.filter(
        t => t.workspace && t.workspace.id === root.currentWorkspaceId
    )
    // appId -> icon name; apps without a .desktop icon are cached as their appId
    property var desktopIconCache: ({})
    // appIds with a lookup in flight (plain object: not bound, no change signals)
    property var pendingLookups: ({})

    // Prints the Icon= of the .desktop file for appId ($1): matched by filename
    // first, then by StartupWMClass. appId is passed as an argument, never
    // interpolated into the script.
    readonly property string iconLookupScript: [
        'app="$1"',
        'dirs=(/usr/share/applications "$HOME/.local/share/applications")',
        'f=$(find "${dirs[@]}" -iname "$app.desktop" 2>/dev/null | head -n1)',
        '[ -z "$f" ] && f=$(grep -rilxF -e "StartupWMClass=$app" "${dirs[@]}" 2>/dev/null | head -n1)',
        '[ -n "$f" ] && grep -m1 "^Icon=" "$f" | cut -d= -f2'
    ].join("\n")

    function isFocused(win) {
        return Hyprland.activeToplevel && win.address === Hyprland.activeToplevel.address
    }

    function truncateTitle(title) {
        if (!title) return ""
        if (title.length <= root.maxTitleLength) return title
        return title.substring(0, root.maxTitleLength) + "…"
    }

    function focusWindow(win) {
        Hyprland.dispatch(`focuswindow address:${win.address}`)
    }

    function iconFor(win) {
        const appId = win.wayland?.appId ?? ""
        if (!appId) return ""
        if (appId in root.desktopIconCache) return root.desktopIconCache[appId]
        root.lookUpIcon(appId)
        return appId
    }

    // One Process per appId, so concurrent lookups can't overwrite each other
    function lookUpIcon(appId) {
        if (root.pendingLookups[appId]) return
        root.pendingLookups[appId] = true
        const lookup = iconLookup.createObject(root, { appId: appId })
        lookup.running = true
    }

    function cacheIcon(appId, iconName) {
        delete root.pendingLookups[appId]
        // Reassign (not mutate) so bindings reading the cache re-evaluate
        root.desktopIconCache = Object.assign({}, root.desktopIconCache, {
            [appId]: iconName || appId
        })
    }

    Component {
        id: iconLookup

        Process {
            id: lookup
            required property string appId

            command: ["bash", "-c", root.iconLookupScript, "bash", lookup.appId]
            stdout: StdioCollector {
                onStreamFinished: {
                    root.cacheIcon(lookup.appId, text.split("\n")[0].trim())
                    lookup.destroy()
                }
            }
        }
    }

    Repeater {
        model: root.windows
        delegate: Item {
            id: windowItem
            required property var modelData
            property bool hovered: false

            implicitWidth: root.iconSize
            implicitHeight: root.iconSize + root.focusedUnderlineHeight + root.itemExtraHeight
            Layout.alignment: Qt.AlignVCenter

            IconImage {
                id: icon
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter
                implicitSize: root.iconSize
                source: Quickshell.iconPath(root.iconFor(windowItem.modelData), "image-missing")
            }

            Rectangle {
                visible: root.isFocused(windowItem.modelData)
                color: root.focusedUnderlineColor
                radius: height / 2

                height: root.focusedUnderlineHeight
                width: icon.width + (root.focusedUnderlineOverhang * 2)

                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: icon.bottom
                anchors.topMargin: root.focusedUnderlineGap
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                z: 1000
                onEntered: {
                    windowItem.hovered = true
                    tooltipWindow.hoveredItem = windowItem
                    tooltipWindow.titleText = root.truncateTitle(windowItem.modelData.title)
                    tooltipWindow.visible = true
                }
                onExited: {
                    windowItem.hovered = false
                    tooltipWindow.visible = false
                }
                onClicked: root.focusWindow(windowItem.modelData)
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

    Text {
        visible: root.windows.length === 0
        text: root.emptyText
        color: root.tooltipTextColor
        opacity: root.emptyTextOpacity
        font.family: root.fontFamily
        font.pixelSize: root.fontSize
        font.weight: root.fontWeight
    }
}
