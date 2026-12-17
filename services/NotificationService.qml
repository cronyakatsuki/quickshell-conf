// services/NotificationService.qml — my notification daemon (the thing
// other apps send notifications to; replaces swaync). Three things live
// here:
//   - the server itself (NotificationServer)
//   - history: everything that ever arrived, newest first — the
//     notification center reads this list
//   - popups: the toasts currently on screen (the real notification
//     objects, so I can dismiss them properly later)
// dnd (do not disturb) only hides the popups — history still records
// everything.
// A note that saves debugging later: dismissPopup() must both untrack
// the notification AND call n.dismiss(), or the sending app thinks its
// notification is still showing. The lastGeneration check in
// onNotification stops a shell reload from re-showing old stuff.

pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import QtQuick

Singleton {
  id: root
  property bool dnd: false
  property bool centerOpen: false
  property var popups: []

  readonly property alias history: historyModel

  ListModel {
    id: historyModel
  }

  NotificationServer {
    id: server
    actionsSupported: true
    bodySupported: true
    imageSupported: true

    onNotification: n => {
      // reload re-delivers last generation's notifications; they were
      // already presented, so flush them instead of re-popping
      if (n.lastGeneration) {
        n.tracked = false;
        return;
      }
      n.tracked = true;
      historyModel.insert(0, {
        summary: n.summary,
        body: n.body,
        appName: n.appName,
        urgency: n.urgency,
        image: n.image,
        appIcon: n.appIcon,
        time: Qt.formatDateTime(new Date(), "HH:mm")
      });
      // defer one event-loop turn: mutating the popup Repeater's model
      // synchronously here can interrupt Qt's delegate incubation (SIGSEGV)
      if (!root.dnd)
        Qt.callLater(() => {
          root.popups = root.popups.concat([n]);
        });
    }
  }

  IpcHandler {
    target: "notifications"
    function toggle(): void {
      root.centerOpen = !root.centerOpen;
    }

    function show(): void {
      root.centerOpen = true;
    }

    function hide(): void {
      root.centerOpen = false;
    }
  }

  function dismissPopup(n) {
    if (!n)
      return;
    // same deferral as onNotification — this runs from inside a delegate
    // (Timer / MouseArea), the most reentrant moment for the Repeater
    Qt.callLater(() => {
      root.popups = root.popups.filter(p => p !== n);
      n.tracked = false;
      try {
        if (!n.closed)
          n.dismiss();
      } catch (e) {}
    });
  }

  function clearHistory() {
    history.clear();
  }

  function removeHistory(index) {
    history.remove(index);
  }
}
