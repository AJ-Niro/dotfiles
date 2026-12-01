import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts
import "../config"
import "../common"

// Windows on the focused workspace; click focuses one, hover shows its title
Item {
    id: root

    // --- Typography (defaults from Theme, per-component overrides in Theme.overrides.workspaceWindows) ---
    readonly property var themeOverrides: Theme.overrides.workspaceWindows ?? ({})
    property int iconSize: themeOverrides.iconSize ?? Theme.icon.size

    property int itemSpacing: Config.workspaceWindows.itemSpacing
    property int maxTitleLength: Config.workspaceWindows.maxTitleLength
    property int itemExtraHeight: Config.workspaceWindows.itemExtraHeight

    property color focusedUnderlineColor: themeOverrides.focusedUnderlineColor ?? Theme.blue
    property int focusedUnderlineHeight: Config.workspaceWindows.focusedUnderlineHeight
    property int focusedUnderlineOverhang: Config.workspaceWindows.focusedUnderlineOverhang
    property real focusedUnderlineGap: Config.workspaceWindows.focusedUnderlineGap
    property string emptyText: Config.workspaceWindows.emptyText
    property real emptyTextOpacity: Config.workspaceWindows.emptyTextOpacity
    property color emptyTextColor: themeOverrides.emptyTextColor ?? Theme.foreground

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    property int currentWorkspaceId: Hyprland.focusedWorkspace?.id ?? -1
    readonly property string focusedAddress: Hyprland.activeToplevel?.address ?? ""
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

    RowLayout {
        id: row
        anchors.fill: parent
        spacing: root.itemSpacing

        Repeater {
            model: root.windows
            delegate: Item {
                id: windowItem
                required property var modelData
                readonly property bool focused: windowItem.modelData.address === root.focusedAddress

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
                    visible: windowItem.focused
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
                        tooltip.target = windowItem
                        tooltip.text = root.truncateTitle(windowItem.modelData.title)
                        tooltip.shown = true
                    }
                    onExited: tooltip.shown = false
                    onClicked: root.focusWindow(windowItem.modelData)
                }
            }
        }

        BarText {
            overrides: root.themeOverrides
            visible: root.windows.length === 0
            text: root.emptyText
            color: root.emptyTextColor
            opacity: root.emptyTextOpacity
        }
    }

    Tooltip {
        id: tooltip
        overrides: root.themeOverrides
    }
}
