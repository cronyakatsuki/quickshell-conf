// System tray: one icon per tray app, laid out in a row.
// Click rules (set by the tray apps themselves, I just forward them):
//   left-click          = the app's normal action
//   right-click         = its menu (or second action if there is no menu)
//   menu-only apps       = open the menu on any click
import QtQuick
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import QtQuick.Layouts
import Quickshell

RowLayout {
  id: root
  spacing: 6

  property var handle

  Repeater {
    model: SystemTray.items

    // one tray icon — modelData is the tray app behind it
    IconImage {
      id: icon
      required property SystemTrayItem modelData
      source: modelData.icon
      implicitSize: 16

      MouseArea {
        id: buttonArea
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => {
          if (icon.modelData.onlyMenu || (mouse.button === Qt.RightButton && icon.modelData.hasMenu)) {
            menu.anchor.item = icon;
            menu.menu = icon.modelData.menu;
            menu.open();
            return;
          }
          if (mouse.button === Qt.LeftButton) {
            icon.modelData.activate();
            return;
          }
          icon.modelData.secondaryActivate();
        }
      }
    }
  }

  // the popup menu itself is drawn by quickshell's own menu widget —
  // I only tell it which icon to anchor under and which menu to show
  QsMenuAnchor {
    id: menu
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom
  }
}
