import Quickshell.Io
import QtQuick

// Long-lived Process (e.g. a `subscribe` event stream) that starts right away
// and starts again after it stops: the daemon restarted, isn't up yet, or the
// command failed to launch. Retries back off exponentially (restartDelay,
// x2 each time, up to maxRestartDelay) so a missing daemon or binary isn't
// respawned every couple of seconds forever; a run that lasted at least
// stableRunTime resets the delay.
//
// Consumers that show live state should treat it as stale while
// `running` is false (see Notifications).
Process {
    id: root

    property int restartDelay: 2000      // ms, first retry
    property int maxRestartDelay: 60000  // ms, cap
    property int stableRunTime: 10000    // ms; a longer run resets the backoff

    property int nextDelay: restartDelay
    property real startedAt: 0           // ms timestamp, 0 when not running

    function scheduleRestart() {
        const ranStable = startedAt > 0 && Date.now() - startedAt >= stableRunTime
        startedAt = 0
        if (ranStable) nextDelay = restartDelay

        restartTimer.interval = nextDelay
        restartTimer.restart()
        nextDelay = Math.min(nextDelay * 2, maxRestartDelay)
    }

    running: true
    // A launch failure only emits runningChanged (no started/exited)
    onStarted: startedAt = Date.now()
    onRunningChanged: if (!running) scheduleRestart()

    // Process takes no child objects, so the Timer lives in a property
    readonly property Timer restartTimer: Timer {
        onTriggered: root.running = true
    }
}
