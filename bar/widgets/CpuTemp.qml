import qs.services
import qs.components

Indicator {
  id: widget
  glyph: ""
  label: Cpu.tempPath === "" ? "--°C" : Math.round(Cpu.temp) + "°C"
  accent: Theme.peach
}
