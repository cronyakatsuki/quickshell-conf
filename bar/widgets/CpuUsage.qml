// CPU usage %. The number itself comes from the Cpu service (which reads
// /proc/stat every 2s — widgets only draw). padStart keeps it 2 digits
// wide so " 7%" and "17%" take the same space and the bar does not jitter.
import qs.services
import qs.components

Indicator {
  id: widget
  glyph: "󰻠"
  label: Math.round(Cpu.usage * 100).toString().padStart(2, "0") + "%"
  accent: Theme.green
}
