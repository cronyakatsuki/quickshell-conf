// Volume popup — the panel that opens when I click the volume widget.
// This is the reference consumer of components/Popup.qml: the content
// goes in the Popup, anchorItem is the bar widget it hangs off.
// Inside: output picker (ComboBox), volume slider, mute button.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import qs.services
import qs.components

Popup {
  id: popup

  implicitWidth: 280
  implicitHeight: content.implicitHeight + 2 * content.anchors.margins + 75

  Card {
    id: root
    anchors.fill: parent
    borderColor: Theme.overlay0

    // real output devices only — "sink and not a stream" filters out
    // app audio streams that also show up in the Pipewire node list
    readonly property list<PwNode> outputNodes: {
      const nodes = Pipewire.nodes.values.filter(n => n.isSink && !n.isStream);
      return nodes;
    }

    ColumnLayout {
      id: content
      anchors.top: parent.top
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.margins: 20
      spacing: 5
      ComboBox {
        id: outputBox
        Layout.fillWidth: true
        model: root.outputNodes
        textRole: "description"
        // opens with the current default output selected
        currentIndex: root.outputNodes.findIndex(n => n === Audio.sink)
        // picking a row makes that device the system default output
        onActivated: index => Pipewire.preferredDefaultAudioSink = root.outputNodes[index]
      }

      // volume slider + mute toggle in one row
      RowLayout {
        Indicator {
          id: volumeText
          label: Audio.percent(Audio.volume)
          accent: Theme.text
          showUnderline: false
        }
        Slider {
          id: outputSlider
          Layout.fillWidth: true
          from: 0
          to: 1
          value: Audio.volume
          onMoved: Audio.sink.audio.volume = value
        }
        Indicator {
          id: muteButton
          glyph: Audio.glyph(Audio.volume, Audio.muted)
          accent: Audio.muted ? Theme.red : Theme.text
          showUnderline: false

          MouseArea {
            id: muteArea
            anchors.fill: parent
            onClicked: Audio.sink.audio.muted = !Audio.muted
          }
        }
      }
    }
  }
}
