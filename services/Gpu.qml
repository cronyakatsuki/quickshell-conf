// GPU service — Nvidia only (nvidia-smi has no equivalent elsewhere).
// Polls util% + temp every 2s. If I ever go AMD, this is the file to
// swap the command in.
pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
  id: root

  property real util: 0
  property real temp: 0

  Process {
    id: nvidia
    command: ["nvidia-smi", "--query-gpu=utilization.gpu,temperature.gpu", "--format=csv,noheader,nounits"]
    stdout: StdioCollector {
      onStreamFinished: {
        const [utilPct, tempC] = this.text.trim().split(", ");
        root.util = Number(utilPct);
        root.temp = Number(tempC);
      }
    }
  }

  // the 2s heartbeat
  Timer {
    interval: 2000
    running: true
    repeat: true
    onTriggered: nvidia.running = true
  }
}
