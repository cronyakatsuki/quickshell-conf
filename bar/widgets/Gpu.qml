import qs.services
import qs.components

Widget {
  glyph: "󰢮"
  label: Math.round(Gpu.util).toString().padStart(2, "0") + "%" + " " + Math.round(Gpu.temp).toString().padStart(2, "0") + "°C"
  accent: Theme.mauve
}
