// The bar's volume bit: glyph + percent straight from the Audio service.
// Click = open the VolumePanel popup right below this widget (Popup.qml
// handles the anchoring and the click-away-to-close part).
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
