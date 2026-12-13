// Now-playing widget (MPRIS). Shows "artist - title", cut to 40 chars.
// Right-click = play/pause. No underline so it reads as "media" and not
// as another stat like the CPU/memory widgets.
import QtQuick
import Quickshell.Services.Mpris
import qs.services
import qs.components
import qs.helpers

Item {
  id: root

  implicitWidth: widget.implicitWidth
  implicitHeight: widget.implicitHeight

  // prefer the player that is actually playing; if none is, fall back to
  // whatever player exists at all (and to nothing if there is none)
  readonly property MprisPlayer player: {
    const playing = Mpris.players.values.find(p => p.isPlaying);
    return playing ?? Mpris.players.values[0] ?? null;
  }

  readonly property string title: player?.trackTitle ?? ""
  readonly property string artist: player?.trackArtists?.join(", ") ?? ""

  Indicator {
    id: widget
    glyph: root.title ? "" : ""
    label: {
      const label = root.artist ? `${root.artist} - ${root.title}` : root.title;
      return Format.truncate(label, 40);
    }
    accent: Theme.pink
    showUnderline: false
  }

  MouseArea {
    id: buttonArea
    anchors.fill: parent
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    readonly property bool canTogglePlaying: root.player?.canTogglePlaying ?? false
    onClicked: mouse => {
      // only right-click acts (play/pause); left-click is ignored for now
      if (mouse.button !== Qt.RightButton)
        return;
      if (canTogglePlaying)
        root.player?.togglePlaying();
    }
  }
}
