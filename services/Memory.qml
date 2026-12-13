// Memory service: RAM usage as 0..1. Reads /proc/meminfo every 2s.
// Usage = 1 - (available / total) — MemAvailable is the kernel's own
// "how much could go away if needed" estimate, better than free.
pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
  id: root

  property real usage: 0

  FileView {
    id: stat
    path: "/proc/meminfo"
    blockLoading: true
    preload: true
    printErrors: false
    onLoaded: {
      let total = 0, avail = 0;
      for (const line of stat.text().split("\n")) {
        const m = line.match(/^(MemTotal|MemAvailable):\s+(\d+)/);
        if (!m)
          continue;
        if (m[1] === "MemTotal")
          total = Number(m[2]);
        else
          avail = Number(m[2]);
      }
      root.usage = total > 0 ? (1 - avail / total) : 0;
    }
  }

  // the 2s heartbeat
  Timer {
    interval: 2000
    running: true
    repeat: true
    onTriggered: stat.reload()
  }
}
