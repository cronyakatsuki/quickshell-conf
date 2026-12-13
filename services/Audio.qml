// Audio service: everything about the current default output in one
// place — volume, mute, and the two shared formatters (glyph/percent)
// so the bar widget and the OSD always render identically.
pragma Singleton

import Quickshell
import Quickshell.Services.Pipewire

Singleton {
  id: root

  readonly property PwNode sink: Pipewire.defaultAudioSink
  readonly property real volume: sink?.audio.volume ?? 0
  readonly property bool muted: sink?.audio.muted ?? false

  // Quickshell only gives live updates for Pipewire nodes we "track".
  // Without this line the volume would be read once and then go stale.
  PwObjectTracker {
    objects: [root.sink]
  }

  // shared formatting — three volume steps for the glyph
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
