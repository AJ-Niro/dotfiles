import Quickshell.Io
import Quickshell.Services.Pipewire
import QtQuick
import "../config"
import "../common"

// Default Pipewire source (mic): internal vs external (jack, USB, Bluetooth)
// Left click toggles mute, right click opens the mixer
Item {
    id: root

    // --- Typography (defaults from Theme, per-component overrides in Theme.overrides.microphone) ---
    readonly property var themeOverrides: Theme.overrides.microphone ?? ({})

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

    enum Status { Unavailable, Muted, Active }

    readonly property int status: {
        if (!available) return Microphone.Status.Unavailable
        if (muted) return Microphone.Status.Muted
        return Microphone.Status.Active
    }

    readonly property string mutedIcon: external ? root.externalMutedIcon : root.internalMutedIcon
    readonly property string activeIcon: external ? root.externalIcon : root.internalIcon

    // Status -> { icon, color }
    readonly property var statusStyles: ({
        [Microphone.Status.Unavailable]: { icon: root.mutedIcon, color: root.unavailableColor },
        [Microphone.Status.Muted]: { icon: root.mutedIcon, color: root.mutedColor },
        [Microphone.Status.Active]: { icon: root.activeIcon, color: root.activeColor }
    })
    readonly property var style: statusStyles[status]

    implicitWidth: icon.implicitWidth
    implicitHeight: icon.implicitHeight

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

    // Re-check on plug/unplug: port changes arrive as source/card events.
    // Also on every (re)start, which covers startup and pipewire-pulse restarts.
    PersistentProcess {
        command: ["pactl", "subscribe"]
        stdout: SplitParser {
            onRead: line => {
                if (line.includes("source") || line.includes("card") || line.includes("server"))
                    detector.refresh()
            }
        }
        onStarted: detector.refresh()
    }

    // --- View ---
    BarIcon {
        id: icon
        anchors.fill: parent
        overrides: root.themeOverrides
        text: root.style.icon
        color: root.style.color
    }

    ClickArea {
        rightCommand: root.rightClickCommand
        onLeftClicked: {
            if (root.available) root.source.audio.muted = !root.source.audio.muted
        }
    }
}
