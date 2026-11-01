pragma Singleton
import QtQuick

QtObject {
  id: theme

  // --------------------
  // ---- TYPOGRAPHY ----
  // --------------------
  readonly property QtObject font: QtObject {
    readonly property string family: "CaskaydiaCove Nerd Font Propo"
    readonly property int size: 14
    readonly property int weight: Font.Normal // Font.Bold, Font.DemiBold, ...
  }

  // Sizes marked "scaled" were designed at this font size and grow/shrink with
  // font.size: Math.round(designValue * fontScale).
  readonly property int designFontSize: 14
  readonly property real fontScale: font.size / designFontSize

  readonly property QtObject icon: QtObject {
    readonly property int size: 16
  }

  // -------------------
  // ---- OVERRIDES ----
  // -------------------
  // Per-component exceptions to the globals above and the palette below. Keys
  // match each component's properties (fontFamily, fontSize, fontWeight,
  // iconSize, textColor, background, ...); anything not listed falls back to
  // the component's default from this Theme.
  readonly property var overrides: ({
    osd: { iconSize: 20 },              // BrightnessOSD + VolumeOSD
    workspaceWindows: { iconSize: Math.round(20 * theme.fontScale) }, // app icons in the bar (scaled)
    workspaces: { iconSize: Math.round(30 * theme.fontScale) },       // separator glyph (scaled)
  })

  // ---------------------------
  // ---- TOKYO NIGHT THEME ----
  // ---------------------------
  readonly property color background: "#1a1b26"
  readonly property color foreground: "#c0caf5"
  readonly property color black: "#15161e"
  readonly property color red: "#f7768e"
  readonly property color red_dark: "#db4b4b"
  readonly property color green: "#9ece6a"
  readonly property color yellow: "#e0af68"
  readonly property color blue: "#7aa2f7"
  readonly property color magenta: "#bb9af7"
  readonly property color cyan: "#7dcfff"
  readonly property color white: "#a9b1d6"
  readonly property color gray: "#414868"
  readonly property color background_alt: "#1f2335"
  readonly property color foreground_alt: "#a9b1d6"
}
