import qs.services
import qs.components

Widget {
  id: widget
  glyph: "󰍛"
  label: Math.round(Memory.usage * 100).toString().padStart(2, "0") + "%"
  accent: Theme.blue
}
