// components/Popup.qml — the popup shell my bar widgets drop their panel
// into (VolumePanel is the example: bar widget → popup right under it).
// It is two layers: the visible PopupWindow sticks to `anchorItem` (the
// bar widget that opened it), and an invisible fullscreen window below it
// catches every outside click and closes the popup — the click-away
// behavior for free.

import QtQuick
import Quickshell

Item {
  id: root

  property Item anchorItem: null
  property bool shown: false

  default property alias content: container.data

  function toggle() {
    shown = !shown;
  }
  function dismiss() {
    shown = false;
  }

  PopupWindow {
    color: "transparent"
    visible: root.shown
    implicitWidth: root.implicitWidth
    implicitHeight: root.implicitHeight

    anchor {
      item: root.anchorItem
      edges: Edges.Bottom
      gravity: Edges.Bottom
    }

    Item {
      id: container
      anchors.fill: parent
    }
  }

  PanelWindow {
    anchors {
      top: true
      bottom: true
      left: true
      right: true
    }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: root.shown

    MouseArea {
      anchors.fill: parent
      onClicked: root.dismiss()
    }
  }
}
