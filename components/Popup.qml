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
