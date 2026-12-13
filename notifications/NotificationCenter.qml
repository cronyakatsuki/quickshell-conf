// notifications/NotificationCenter.qml — the panel that lists my whole
// notification history, top right. Click a card to remove it, "Clear
// All" to empty the list. Nothing is stored here — the list lives in
// NotificationService and this file only draws it.

import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

Variants {
  model: Quickshell.screens

  // Notification Center
  PanelWindow {
    WlrLayershell.layer: WlrLayer.Overlay
    required property var modelData
    screen: modelData
    visible: NotificationService.centerOpen
    anchors {
      top: true
      right: true
    }
    margins {
      top: 12
      right: 12
    }

    implicitWidth: 380
    implicitHeight: centerCol.implicitHeight + 24
    color: "transparent"

    exclusionMode: ExclusionMode.Ignore

    Card {
      anchors.fill: parent
      radiusValue: Theme.radiumMedium
      borderColor: Theme.lavender

      ColumnLayout {
        id: centerCol
        anchors.fill: parent
        anchors.margins: 12
        spacing: Theme.spacing

        RowLayout {
          Layout.fillWidth: true
          Text {
            Layout.fillWidth: true
            text: "Notifications"
            color: Theme.text
            font.family: Theme.fontText
            font.bold: true
            font.pixelSize: Theme.fontSize + 2
          }

          Text {
            text: "Clear All"
            visible: NotificationService.history.count > 0
            color: Theme.red
            font.family: Theme.fontText
            font.pixelSize: Theme.fontSize - 1
            MouseArea {
              anchors.fill: parent
              onClicked: NotificationService.clearHistory()
            }
          }
        }
        ListView {
          id: historyList
          model: NotificationService.history
          clip: true
          spacing: 10
          Layout.fillWidth: true
          // never grow past 500px tall — the window is sized from this
          // column, so without the cap one big history would overflow
          Layout.preferredHeight: Math.min(Math.max(contentHeight, 1), 500)

          delegate: NotificationCard {
            id: listCard
            cardImage: image
            cardAppIcon: appIcon
            cardSummary: summary
            cardBody: body
            cardAppName: appName
            cardTime: time
            cardBorder: Theme.lavender
            cardBg: Theme.crust
            notificationWidth: historyList.width

            MouseArea {
              anchors.fill: parent
              onClicked: NotificationService.removeHistory(index)
            }
          }
        }
      }
    }
  }
}
