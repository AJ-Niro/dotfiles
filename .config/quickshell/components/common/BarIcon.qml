import QtQuick
import "../../config"

// Nerd Font glyph: BarText sized by the `iconSize` override or Theme.icon.size
BarText {
    font.pixelSize: overrides.iconSize ?? Theme.icon.size
}
