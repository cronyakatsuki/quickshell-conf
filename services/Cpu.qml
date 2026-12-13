// CPU service: usage% + temperature in one singleton.
// How usage works: /proc/stat is a running counter since boot, so I read
// it twice and compare (see update()). A Timer reloads everything every
// 2 seconds. The temp path is found once at startup by digging through
// /sys/class/hwmon (different motherboards put it in different places).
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
    // /proc/stat line 1 is the whole-CPU totals; the numbers are jiffies
    // since boot. usage = how much of the difference between two reads
    // was NOT idle time.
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

  // one-shot: locate the temp sensor file at startup
  // (grep for coretemp, then for the "Package id 0" label next to it)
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

  // the 2s heartbeat: reload both files, update() runs on each load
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
