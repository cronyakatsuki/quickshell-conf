// Bluetooth widget. Shows one of three glyphs — device connected / radio
// on but idle / radio off — plus a count of connected devices.
// Right-click toggles the whole radio; left-click does nothing (yet).
import QtQuick
import Quickshell.Bluetooth
import qs.services
import qs.components

Item {
  id: root

  implicitWidth: widget.implicitWidth
  implicitHeight: widget.implicitHeight

  // everything below is derived from the adapter every time something
  // changes — this widget keeps no state of its own. The ?. and ?? bits
  // just mean "if bluetooth is missing, say nothing instead of crashing"
  readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter
  readonly property bool enabled: adapter?.enabled ?? false
  readonly property list<BluetoothDevice> devices: adapter?.devices?.values ?? []
  readonly property bool deviceConnected: devices.some(d => d.connected)
  readonly property int connectedCount: devices.filter(d => d.connected).length

  Indicator {
    id: widget
    glyph: root.deviceConnected ? "󰂱" : root.enabled ? "󰂯" : "󰂲"
    label: root.connectedCount > 0 ? root.connectedCount.toString() : ""
    accent: Theme.sky
  }

  MouseArea {
    id: buttonArea
    anchors.fill: parent
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    onClicked: mouse => {
      // only the right button acts; left is ignored for now
      if (mouse.button !== Qt.RightButton)
        return;
      if (!root.adapter)
        return;
      root.adapter.enabled = !root.adapter.enabled;
    }
  }
}
