pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
  id: root

  property real usage: 0
  property real temp: 0
  property string tempPath: ""

  property real prevTotal: 0
  property real prevIdle: 0

  function update() {
    const lines = stat.text().split("\n");
    if (!lines.length || !lines[0].startsWith("cpu "))
      return;
    const v = lines[0].trim().split(/\s+/).slice(1).map(Number);
    const total = v.reduce((a, b) => a + b);
    const idle = (v[3] || 0) + (v[4] || 0);
    const dTotal = total - prevTotal;
    // skip first sample: without a baseline it would publish the since-boot average
    if (prevTotal > 0 && dTotal > 0)
      usage = 1 - (idle - prevIdle) / dTotal;
    prevTotal = total;
    prevIdle = idle;
  }

  FileView {
    id: stat
    path: "/proc/stat"
    blockLoading: true
    preload: true
    printErrors: false
    onLoaded: root.update()
  }

  Process {
    id: discover
    command: ["sh", "-c", "d=$(dirname $(grep -l '^coretemp$' /sys/class/hwmon/hwmon*/name)); l=$(grep -l 'Package id 0' $d/temp*_label); echo ${l%_label}"]
    stdout: StdioCollector {
      onStreamFinished: root.tempPath = this.text.trim() + "_input"
    }
  }
  Component.onCompleted: discover.running = true

  FileView {
    id: temp
    path: root.tempPath
    blockLoading: true
    preload: true
    printErrors: false
    onLoaded: root.temp = parseFloat(temp.text()) / 1000
  }

  Timer {
    interval: 2000
    running: true
    repeat: true
    onTriggered: {
      stat.reload();
      if (root.prevTotal === 0)
        root.update();
      if (root.tempPath !== "")
        temp.reload();
    }
  }
}
