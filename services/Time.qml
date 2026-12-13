// Time service: one formatted date+time string for the bar and the
// lockscreen clock. Minute precision = the clock only ticks when the
// minute actually changes, no busywork.
pragma Singleton

import Quickshell
import QtQuick

Singleton {
  id: root
  readonly property string time: {
    Qt.formatDateTime(clock.date, "dd.MM.yyyy hh:mm")
  }

  SystemClock {
    id: clock
    precision: SystemClock.Minutes
  }
}
