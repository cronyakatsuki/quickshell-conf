// RAM usage %. Comes from the Memory service (/proc/meminfo every 2s).
// Same padStart trick as the CPU widget — stable width, no jitter.
import qs.services
import qs.components

Indicator {
  id: widget
  glyph: "󰍛"
  label: Math.round(Memory.usage * 100).toString().padStart(2, "0") + "%"
  accent: Theme.blue
}
