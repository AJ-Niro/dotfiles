import Quickshell
import Quickshell.Services.Pipewire
import QtQuick

OSD {
    id: root
    // --- Internal state ---
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool muted: root.sink ? root.sink.audio.muted : false

    icon: {
        if (root.muted) return "󰝟"
        if (root.value >= 50) return "󰕾"
        if (root.value > 0) return "󰖀"
        return "󰕿"
    }

    // --- Functions ---

    function syncFromSink() {
        if (!root.sink) return
        root.show(Math.round(root.sink.audio.volume * 100))
    }

    onSinkChanged: root.syncFromSink()

    // --- Default sink tracking (keeps the node's properties bound) ---

    PwObjectTracker {
        objects: root.sink ? [root.sink] : []
    }

    // --- Live volume/mute watcher (reactive, no polling) ---

    Connections {
        target: root.sink ? root.sink.audio : null
        function onVolumesChanged() { root.syncFromSink() }
        function onMutedChanged() { root.syncFromSink() }
    }
}
