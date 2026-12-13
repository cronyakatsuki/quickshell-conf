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
      if (!root.dnd)
        root.popups = root.popups.concat([n]);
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
    popups = popups.filter(p => p !== n);
    n.tracked = false;
    try {
      if (!n.closed)
        n.dismiss();
    } catch (e) {}
  }

  function clearHistory() {
    history.clear();
  }

  function removeHistory(index) {
    history.remove(index);
  }
}
