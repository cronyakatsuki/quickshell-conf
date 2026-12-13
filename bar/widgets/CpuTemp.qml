// CPU temperature. Shows "--°C" when the sensor was not found — the hwmon
// discovery lives in Cpu.qml and takes a moment at startup.
import qs.services
import qs.components

Indicator {
  id: widget
  glyph: ""
  label: Cpu.tempPath === "" ? "--°C" : Math.round(Cpu.temp) + "°C"
  accent: Theme.peach
}
