import Quickshell
import "./config"
import "./components"
import "./widgets"

Scope {
  Bar {
    id: bar
  }
  BrightnessOSD {
    anchorWindow: bar
  }
  VolumeOSD {
    anchorWindow: bar
  }
}
