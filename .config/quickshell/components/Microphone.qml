import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import QtQuick
import "../config"

// Default Pipewire source (mic): internal vs external (jack, USB, Bluetooth)
// Left click toggles mute, right click opens the mixer
Text {
    id: root

    // --- Typography (defaults from Theme, per-component overrides in Theme.overrides.microphone) ---
    readonly property var themeOverrides: Theme.overrides.microphone ?? ({})
    property string fontFamily: themeOverrides.fontFamily ?? Theme.font.family
    property int fontWeight: themeOverrides.fontWeight ?? Theme.font.weight
    property int iconSize: themeOverrides.iconSize ?? Theme.icon.size

    property color activeColor: themeOverrides.activeColor ?? Theme.foreground
    property color mutedColor: themeOverrides.mutedColor ?? Theme.red
    property color unavailableColor: themeOverrides.unavailableColor ?? Theme.gray

    property string internalIcon: Config.microphone.internalIcon
    property string internalMutedIcon: Config.microphone.internalMutedIcon
    property string externalIcon: Config.microphone.externalIcon
    property string externalMutedIcon: Config.microphone.externalMutedIcon
    property var externalBuses: Config.microphone.externalBuses
    property string rightClickCommand: Config.microphone.rightClickCommand

    // --- State ---
    readonly property var source: Pipewire.defaultAudioSource
    readonly property bool available: source !== null && source.audio !== null
    readonly property bool muted: available ? source.audio.muted : true
    property bool external: false

    // Binds the source so its audio properties are live and writable
    PwObjectTracker {
        objects: root.source ? [root.source] : []
    }

    // --- Internal vs external ---
    // External when the source is on an external bus (usb, bluetooth) or, for the
    // built-in sound card, when its active port isn't the internal mic (e.g. a jack).
    // Pipewire doesn't expose ports to QML, so this reads them from pactl.
    onSourceChanged: detector.refresh()

    Process {
        id: detector
        command: ["pactl", "-f", "json", "list", "sources"]

        function refresh() {
            if (running) pending = true
            else running = true
        }
        property bool pending: false

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const name = root.source ? root.source.name : ""
                    const entry = JSON.parse(text).find(s => s.name === name)
                    if (!entry) { root.external = false; return }
                    const bus = entry.properties["device.bus"] ?? ""
                    const port = entry.active_port ?? ""
                    root.external = root.externalBuses.includes(bus)
                        || (port !== "" && !port.includes("internal"))
                } catch (e) {
                    root.external = false
                }
            }
        }
        onExited: if (pending) { pending = false; running = true }
    }

    // Re-check on plug/unplug: port changes arrive as source/card events
    Process {
        id: events
        running: true
        command: ["pactl", "subscribe"]
        stdout: SplitParser {
            onRead: line => {
                if (line.includes("source") || line.includes("card") || line.includes("server"))
                    detector.refresh()
            }
        }
        // pipewire-pulse restarted: resubscribe shortly
        onExited: resubscribe.start()
    }

    Timer {
        id: resubscribe
        interval: 2000
        onTriggered: { events.running = true; detector.refresh() }
    }

    Component.onCompleted: detector.refresh()

    // --- View ---
    text: root.external
        ? (root.muted ? root.externalMutedIcon : root.externalIcon)
        : (root.muted ? root.internalMutedIcon : root.internalIcon)
    color: !root.available ? root.unavailableColor : (root.muted ? root.mutedColor : root.activeColor)
    font.family: root.fontFamily
    font.pixelSize: root.iconSize
    font.weight: root.fontWeight

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton)
                Quickshell.execDetached(["sh", "-c", root.rightClickCommand])
            else if (root.available)
                root.source.audio.muted = !root.source.audio.muted
        }
    }
}
