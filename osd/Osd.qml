// osd/Osd.qml — the little popups that flash on volume change and on
// power profile change, one window per screen. Both work the same way:
// show on change → hide again after 1.5s (timer restarts on every
// change). The mask line is the important bit: it makes the rest of the
// fullscreen window click-through, so only the card itself blocks the
// mouse.

import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import qs.services
import qs.components

Scope {

  Variants {
    model: Quickshell.screens
    PanelWindow {
      id: powerOsd
      required property var modelData
      screen: modelData
      visible: false
      color: "transparent"
      exclusionMode: ExclusionMode.Ignore
      WlrLayershell.layer: WlrLayer.Overlay

      anchors {
        // top: true
        left: true
        right: true
        bottom: true
      }
      margins {
        bottom: 500
      }

      Timer {
        id: hidePowerTimer
        interval: 1500
        onTriggered: powerOsd.visible = false
      }

      Connections {
        target: PowerProfiles
        function onProfileChanged() {
          powerOsd.visible = true;
          hidePowerTimer.restart();
        }
      }
      mask: Region {
        item: perfbox
      }

      Card {
        id: perfbox
        anchors.horizontalCenter: parent.horizontalCenter
        implicitWidth: 300
        implicitHeight: 100

        Text {
          text: PowerProfile.toString(PowerProfiles.profile)
          color: Theme.text
          font.family: Theme.fontText
          font.pixelSize: Theme.fontSize + 20
          font.bold: true
          anchors.centerIn: parent
        }
      }
    }
  }

  Variants {
    model: Quickshell.screens
    PanelWindow {
      id: volumeOsd
      required property var modelData
      screen: modelData

      readonly property real volume: Audio.volume
      readonly property bool muted: Audio.muted
      property bool armed: false

      visible: false
      color: "transparent"
      exclusionMode: ExclusionMode.Ignore
      WlrLayershell.layer: WlrLayer.Overlay

      anchors {
        // top: true
        left: true
        right: true
        bottom: true
      }
      margins {
        bottom: 500
      }

      // 500ms grace before OSD reactions: at session start ALL Pipewire
      // state flips once → without the grace the OSD pops on login.
      // Same first-sample problem as Cpu's prevTotal guard.
      Timer {
        interval: 500
        running: true
        onTriggered: volumeOsd.armed = true
      }

      Timer {
        id: hideTimer
        interval: 1500
        onTriggered: volumeOsd.visible = false
      }

      onVolumeChanged: {
        if (!volumeOsd.armed)
          return;
        volumeOsd.visible = true;
        hideTimer.restart();
      }
      onMutedChanged: {
        if (!volumeOsd.armed)
          return;
        volumeOsd.visible = true;
        hideTimer.restart();
      }

      mask: Region {
        item: box
      }

      Card {
        id: box
        anchors.horizontalCenter: parent.horizontalCenter
        implicitWidth: row.implicitWidth + 40
        implicitHeight: row.implicitHeight + 30

        RowLayout {
          id: row
          anchors.centerIn: parent
          spacing: 10
          Text {
            text: Audio.glyph(Audio.volume, Audio.muted)
            color: Theme.blue
            font.family: Theme.fontIcons
            font.pixelSize: Theme.fontSizeXl
          }
          Text {
            text: Audio.percent(Audio.volume)
            color: Theme.text
            font.family: Theme.fontText
            font.pixelSize: Theme.fontSize + 20
            font.bold: true
            Layout.alignment: Qt.AlignVCenter
          }
        }
      }
    }
  }
}
