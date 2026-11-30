import Quickshell
import QtQuick

// PopupWindow that keeps its borders sharp with fractional scaling. At e.g.
// 1.25 a popup whose position or size isn't a whole number of physical pixels
// gets resampled and blurs, so wrap anchor.rect.x/y in snap() and
// implicitWidth/Height in snapUp().
PopupWindow {
    // Smallest logical step that maps to whole physical pixels
    // (1 at 1x/2x, 2 at 1.5x, 4 at 1.25x)
    readonly property int pixelStep: {
        const scale = anchor.window ? anchor.window.devicePixelRatio : 1
        for (let step = 1; step <= 8; step++) {
            if (Math.abs(step * scale - Math.round(step * scale)) < 0.001) return step
        }
        return 1
    }

    // Nearest multiple of pixelStep (positions)
    function snap(value) {
        return Math.round(value / pixelStep) * pixelStep
    }

    // Next multiple of pixelStep (sizes, so content never gets clipped)
    function snapUp(value) {
        return Math.ceil(value / pixelStep) * pixelStep
    }

    color: "transparent"
}
