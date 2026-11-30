import QtQuick
import "../../config"

// Text in the bar's font. Pass the component's Theme.overrides entry as
// `overrides` to apply its fontFamily / fontSize / fontWeight keys.
Text {
    property var overrides: ({})
    // Exposed so a usage can switch weights and still fall back to the theme's
    // (e.g. `font.weight: isToday ? Font.Bold : defaultWeight`)
    readonly property int defaultWeight: overrides.fontWeight ?? Theme.font.weight

    font.family: overrides.fontFamily ?? Theme.font.family
    font.pixelSize: overrides.fontSize ?? Theme.font.size
    font.weight: defaultWeight
}
