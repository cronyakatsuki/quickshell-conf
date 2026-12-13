import Quickshell.Wayland
import QtQuick
import qs.services
import qs.helpers

Text {
  id: title
  text: {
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
