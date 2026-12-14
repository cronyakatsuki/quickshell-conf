pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
  id: root

  // State I expose to rest of the shell
  property var windows: []
  property var workspaces: []
  readonly property var activeWindow: windows.find(w => w.active && w.visible) ?? null
  readonly property var activeFullscreen: activeWindow ? (activeWindow.fullscreen || activeWindow.windowed_fullscreen) : false

  // Ipc connection to umbriel and data streams I parse for the needed data
  Socket {
    id: umbriel
    path: Quickshell.env("UMBRIEL_SOCKET") || Quickshell.env("XDG_RUNTIME_DIR") + "/umbriel-" + Quickshell.env("WAYLAND_DISPLAY") + ".sock"
    connected: true

    // Reading the event, currently only want windows related events and data
    parser: SplitParser {
      onRead: line => {
        let msg;
        try {
          msg = JSON.parse(line);
        } catch (e) {
          return;
        }
        // Save where it actually needs to go
        switch (msg.event) {
        case "windows":
          root.windows = msg.data;
          break;
        case "workspaces":
          root.workspaces = msg.data;
          break;
        default:
          break;
        }
      }
    }

    // Subscribing to windows data stream
    onConnectionStateChanged: {
      if (connected)
        umbriel.write(JSON.stringify({
          cmd: "subscribe",
          events: ["windows", "workspaces"]
        }) + "\n");
    }

    // Use a timer to retry on failure
    onError: retry.restart()
  }

  Timer {
    id: retry
    interval: 2000
    onTriggered: umbriel.connected = true
  }
}
