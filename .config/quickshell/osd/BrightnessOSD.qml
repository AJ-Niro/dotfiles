import Quickshell
import Quickshell.Io
import QtQuick
import "../config"

// Shows the display brightness OSD; click-through, no mouse actions.
OSD {
    id: root
    icon: Config.osd.brightness.icon

    // --- Internal state ---
    property string deviceName: ""
    property int maxBrightness: 1

    // --- Functions ---

    function percentFromRaw(rawValue) {
        return Math.round((rawValue / root.maxBrightness) * 100)
    }

    function onBrightnessFileLoaded(rawText) {
        const raw = parseInt(rawText)
        if (isNaN(raw)) return
        root.show(root.percentFromRaw(raw))
    }

    // --- Device discovery (runs once at startup) ---

    Process {
        id: findBacklightDevice
        command: ["sh", "-c",
            "for device in /sys/class/backlight/*; do " +
            "[ -e \"$device\" ] || break; " +
            "printf '%s\\n' \"${device##*/}\"; break; done"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: root.deviceName = text.trim()
        }
    }

    FileView {
        id: maxBrightnessFile
        path: root.deviceName ? `/sys/class/backlight/${root.deviceName}/max_brightness` : ""
        onLoaded: {
            const value = parseInt(text())
            if (!isNaN(value)) root.maxBrightness = value
        }
    }

    // --- Live brightness watcher (reactive, no polling) ---

    FileView {
        id: brightnessFile
        path: root.deviceName ? `/sys/class/backlight/${root.deviceName}/brightness` : ""
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.onBrightnessFileLoaded(text())
    }
}
