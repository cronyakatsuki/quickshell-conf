// notifications/NotificationPopup.qml — the toasts, top right. Draws
// whatever sits in NotificationService.popups — those are the real
// notification objects, so closing one goes through the service
// (dismissPopup), never done from here directly. Normal notifications
// vanish after 5s; critical ones (red border) wait until I click them.

import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

Variants {
  model: Quickshell.screens

  // Single notification
  PanelWindow {
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-notification"
    required property var modelData
    screen: modelData
    // unmap when empty — a mapped overlay blocks Hyprland scanout for fullscreen games
    visible: NotificationService.popups.length > 0
    anchors {
      top: true
      right: true
    }
    margins {
      top: 12
      right: 12
    }

    implicitWidth: 380
    implicitHeight: Math.max(1, column.implicitHeight)
    color: "transparent"

    exclusionMode: ExclusionMode.Ignore

    ColumnLayout {
      id: column
      width: parent.width
      spacing: Theme.spacing

      Repeater {
        model: NotificationService.popups

        delegate: NotificationCard {
          id: singleNotification
          required property var modelData

          notificationWidth: column.width
          cardImage: modelData.image
          cardAppIcon: modelData.appIcon
          cardSummary: modelData.summary
          cardBody: modelData.body
          cardAppName: modelData.appName
          cardTime: Qt.formatDateTime(new Date(), "HH:mm")
          cardBg: Theme.base
          cardBorder: modelData.urgency === NotificationUrgency.Critical ? Theme.red : Theme.lavender

          Timer {
            running: singleNotification.modelData.urgency !== NotificationUrgency.Critical
            interval: 5000
            onTriggered: NotificationService.dismissPopup(modelData)
          }

          MouseArea {
            anchors.fill: parent
            onClicked: NotificationService.dismissPopup(modelData)
          }
        }
      }
    }
  }
}
