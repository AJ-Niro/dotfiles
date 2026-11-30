import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "../config"
import "../common"

// Its own layer-shell surface on the overlay layer, so it shows above
// fullscreen windows (a popup of the bar would be hidden with the bar).
// Bottom-centered, click-through and never takes keyboard focus.
PanelWindow {
    id: root

    // --- Typography (defaults from Theme, per-component overrides in Theme.overrides.osd) ---
    readonly property var themeOverrides: Theme.overrides.osd ?? ({})
    property int iconSize: themeOverrides.iconSize ?? Theme.icon.size

    // --- Public API ---
    property int value: 0
    property int hideDelay: Config.osd.hideDelay
    property int barWidth: Config.osd.barWidth
    property int barHeight: Config.osd.barHeight
    property string icon: ""

    property color background: themeOverrides.background ?? Theme.background
    property color borderColor: themeOverrides.borderColor ?? Theme.foreground
    property color trackColor: themeOverrides.trackColor ?? Theme.gray
    property color fillColor: themeOverrides.fillColor ?? Theme.blue
    property color textColor: themeOverrides.textColor ?? Theme.foreground

    property int paddingH: Config.osd.paddingH
    property int paddingV: Config.osd.paddingV
    property int bottomMargin: Config.osd.bottomMargin
    property int contentSpacing: Config.osd.contentSpacing
    property int borderWidth: Config.osd.borderWidth
    property int animationDuration: Config.osd.animationDuration

    visible: false
    color: "transparent"

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-osd"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore // don't push windows away
    mask: Region {}                     // empty input region: clicks pass through

    // Anchored to the bottom edge only, so the compositor centers it horizontally
    anchors.bottom: true
    margins.bottom: root.bottomMargin

    implicitWidth: content.implicitWidth + paddingH * 2
    implicitHeight: content.implicitHeight + paddingV * 2

    // --- Functions ---

    // The first call is the initial read at startup: it sets the value
    // without popping up
    property bool hasInitialValue: false

    function show(newValue) {
        root.value = newValue
        if (!root.hasInitialValue) {
            root.hasInitialValue = true
            return
        }
        root.popUp()
    }

    function popUp() {
        root.visible = true
        hideTimer.restart()
    }

    Timer {
        id: hideTimer
        interval: root.hideDelay
        onTriggered: root.visible = false
    }

    // --- UI ---

    Rectangle {
        anchors.fill: parent
        color: root.background
        border.color: root.borderColor
        border.width: root.borderWidth

        RowLayout {
            id: content
            anchors.centerIn: parent
            spacing: root.contentSpacing

            BarIcon {
                overrides: root.themeOverrides
                text: root.icon
                color: root.textColor
                horizontalAlignment: Text.AlignHCenter
                Layout.preferredWidth: root.iconSize
                Layout.alignment: Qt.AlignVCenter
            }

            Rectangle {
                id: track
                width: root.barWidth
                height: root.barHeight
                color: root.trackColor
                Layout.alignment: Qt.AlignVCenter

                Rectangle {
                    width: track.width * root.value / 100
                    height: track.height
                    color: root.fillColor

                    Behavior on width {
                        NumberAnimation { duration: root.animationDuration }
                    }
                }
            }

            BarText {
                id: percentText
                overrides: root.themeOverrides
                text: root.value + "%"
                color: root.textColor
                Layout.alignment: Qt.AlignVCenter
                Layout.minimumWidth: metrics.advanceWidth
            }
        }
    }

    TextMetrics {
        id: metrics
        font: percentText.font
        text: "100%"
    }
}
