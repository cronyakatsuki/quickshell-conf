pragma Singleton

import Quickshell
import Quickshell.Services.Pipewire

Singleton {
  id: root

  readonly property PwNode sink: Pipewire.defaultAudioSink
  readonly property real volume: sink?.audio.volume ?? 0
  readonly property bool muted: sink?.audio.muted ?? false

  PwObjectTracker {
    objects: [root.sink]
  }

  // shared formatting
  function glyph(volume, muted) {
    if (muted)
      return "󰖁";
    if (volume > 0.66)
      return "󰕾";
    if (volume > 0.33)
      return "󰖀";
    return "󰕿";
  }

  function percent(volume) {
    return Math.round(volume * 100).toString().padStart(2, "0") + "%";
  }
}
