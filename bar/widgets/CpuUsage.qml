import qs.services
import qs.components

Indicator {
  id: widget
  glyph: "󰻠"
  label: Math.round(Cpu.usage * 100).toString().padStart(2, "0") + "%"
  accent: Theme.green
}
