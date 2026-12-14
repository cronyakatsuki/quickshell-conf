// bar/Bar.qml — the top bar, one per screen. Three zones: left
// (workspaces + focused window title), middle (media), right (stats,
// volume, bluetooth, clock, tray). The widgets read data from services/,
// the look comes from components/.

import Quickshell
import QtQuick.Layouts
import qs.services
import "widgets"

Scope {
  Variants {
    model: Quickshell.screens

    PanelWindow {
      required property var modelData
      screen: modelData

      // Hide on fullscreen window, so that direct scanout can work
      visible: !UmbrielState.activeFullscreen

      // anchor the bar to the top of the screen
      anchors {
        top: true
        left: true
        right: true
      }

      // set size to 30
      implicitHeight: 30

      // chage background bg
      color: Theme.mantle

      RowLayout {
        id: left
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: 6
        spacing: Theme.spacing
        Workspaces {}
        ActiveWindow {}
      }

      RowLayout {
        id: middle
        anchors.centerIn: parent
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.spacing
        Media {}
      }

      RowLayout {
        id: right
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.rightMargin: 6
        spacing: Theme.spacing
        CpuUsage {}
        CpuTemp {}
        MemoryUsage {}
        Gpu {}
        VolumeWidget {}
        Bluetooth {}
        ClockWidget {}
        SystemTrayWidget {}
      }
    }
  }
}
