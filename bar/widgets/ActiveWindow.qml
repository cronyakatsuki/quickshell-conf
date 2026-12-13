// Title of the focused window. Cut to 50 chars (Format.truncate) so one
// maximized game with a huge title cannot eat the whole bar.
import Quickshell.Wayland
import QtQuick
import qs.services
import qs.helpers

Text {
  id: title
  text: {
    // re-runs whenever the focused window changes; empty string when
    // nothing is focused (e.g. desktop)
    const toplevel = ToplevelManager.activeToplevel;
    if (toplevel) {
      return toplevel ? Format.truncate(toplevel.title, 50) : "";
    } else {
      return "";
    }
  }

  color: Theme.lavender
  font.family: Theme.fontText
  font.pixelSize: Theme.fontSize
  font.bold: true
}
