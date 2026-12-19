import Quickshell
import QtQuick
import qs.components

Scope {
  PickerMenu {
    id: picker

    charWidth: 11
    itemCount: 4
    fontSize: 40

    ipcTarget: "power-menu"

    entries: [
      {
        label: "Power Off",
        icon: "system-shutdown",
        payload: "poweroff"
      },
      {
        label: "Reboot",
        icon: "system-reboot",
        payload: "reboot"
      },
      {
        label: "Log Out",
        icon: "system-log-out",
        payload: "logout"
      },
      {
        label: "Sleep",
        icon: "system-sleep",
        payload: "sleep"
      },
    ]

    onChosen: function (entry) {
      if (entry.payload === "poweroff")
        Quickshell.execDetached(["systemctl", "poweroff"]);
      if (entry.payload === "reboot")
        Quickshell.execDetached(["systemctl", "reboot"]);
      if (entry.payload === "logout")
        Quickshell.execDetached(["umbriel", "msg", "session-quit"]);
      if (entry.payload === "sleep")
        Quickshell.execDetached(["systemctl", "sleep"]);
      picker.hide();
    }
  }
}
