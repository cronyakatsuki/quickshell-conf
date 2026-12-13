import QtQuick
import qs.services
import qs.components

Indicator {
  id: widget
  glyph: Audio.glyph(Audio.volume, Audio.muted)
  label: Audio.percent(Audio.volume)
  accent: Theme.teal

  MouseArea {
    id: buttonArea
    anchors.fill: parent
    onClicked: popup.toggle()
  }

  VolumePanel {
    id: popup
    anchorItem: buttonArea
  }
}
