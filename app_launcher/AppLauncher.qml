import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import qs.services
import qs.app_launcher

Scope {
  Variants {
    model: Quickshell.screens
    PanelWindow {
      id: root
      IpcHandler {
        target: "applauncher"
        function toggle() {
          AppLauncherState.toggle();
        }
      }

      visible: AppLauncherState.launcherVisible

      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.keyboardFocus: AppLauncherState.launcherVisible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
      WlrLayershell.namespace: "quickshell-laucher"

      anchors {
        top: true
        bottom: true
        left: true
        right: true
      }

      color: "transparent"

      // font metrics for size calculation
      TextMetrics {
        id: fontMetrics
        font.family: Theme.fontText
        font.pixelSize: Theme.fontSizeLauncher
        text: "W"
      }

      TextMetrics {
        id: widthSample
        font.family: fontMetrics.font.family
        font.pixelSize: Theme.fontSizeLauncher
        text: "0123456789abcdefghij" // 20 chars → /20 ≈ avg char width
      }

      property string searchQuery: ""
      property int selectedIndex: 0
      readonly property bool isSelected: searchQuery.trim() !== ""

      property var filteredApps: {
        var q = searchQuery.trim().toLowerCase();
        var vals = DesktopEntries.applications.values;

        if (q !== "") {
          return vals.filter(function (e) {
            if (e.name.toLowerCase().indexOf(q) !== -1)
              return true;
            if (e.genericName && e.genericName.toLowerCase().indexOf(q) !== -1)
              return true;
            for (let i = 0; e.keywords && i < e.keywords.length; i++)
              if (e.keywords[i].toLowerCase().indexOf(q) !== -1)
                return true;
            return false;
          }).sort(function (a, b) {
            return a.name.localeCompare(b.name);
          });
        }

        var recent = AppLauncherState.recentIds;
        return vals.slice().sort(function (a, b) {
          var ai = recent.indexOf(a.id);
          var bi = recent.indexOf(b.id);
          if (ai !== -1 && bi !== -1)
            return ai - bi;
          if (ai !== -1)
            return -1;
          if (bi !== -1)
            return 1;
          return a.name.localeCompare(b.name);
        });
      }

      onFilteredAppsChanged: selectedIndex = 0

      // Launch
      function launchEntry(entry) {
        AppLauncherState.recordLaunch(entry.id);
        // uwsm only accepts spec-valid entry ids; steam shortcuts with spaces
        // fail validation — pass their parsed Exec command instead
        if (/^[a-zA-Z0-9_][a-zA-Z0-9_.-]*$/.test(entry.id))
          Quickshell.execDetached(["uwsm", "app", "--", entry.id + ".desktop"]);
        else
          Quickshell.execDetached(["uwsm", "app", "--", ...entry.command]);
        AppLauncherState.hide();
      }

      // Navigation
      function navigate(delta) {
        if (filteredApps.length === 0)
          return;
        selectedIndex = (selectedIndex + delta + filteredApps.length) % filteredApps.length;
        listView.positionViewAtIndex(selectedIndex, ListView.Contain);
      }

      // reset UI state when the launcher is shown
      function resetUi() {
        searchInput.text = "";
        searchQuery = "";
        selectedIndex = 0;
        listView.positionViewAtBeginning();
        searchInput.forceActiveFocus();
      }

      onVisibleChanged: {
        if (visible)
          resetUi();
      }

      Connections {
        target: AppLauncherState
        function onLauncherVisibleChanged() {
          if (AppLauncherState.launcherVisible)
            root.resetUi();
        }
      }

      // Panel geometry — fixed height so the panel never jumps
      readonly property int maxVisible: 10
      readonly property int itemHeight: fontMetrics.height + 8
      readonly property int panelW: Math.round(widthSample.width / 20 * 40) + Theme.fontSizeLauncher + 4 + 45
      readonly property int panelH: 5 + (fontMetrics.height + 10) + maxVisible * itemHeight + 12

      MouseArea {
        anchors.fill: parent
        enabled: AppLauncherState.launcherVisible
        onClicked: AppLauncherState.hide()
      }

      // The panel itself
      Rectangle {
        id: panel
        width: root.panelW
        height: root.panelH

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter

        radius: Theme.radiumMedium
        border.color: Theme.lavender
        border.width: Theme.borderWidth
        color: Theme.base

        Column {
          anchors {
            top: parent.top
            topMargin: 5
            left: parent.left
            leftMargin: 15
            right: parent.right
            rightMargin: 15
          }
          spacing: 0

          RowLayout {
            width: parent.width
            height: fontMetrics.height + 10
            spacing: 5

            Text {
              text: ">"
              color: Theme.text
              font {
                pixelSize: Theme.fontSizeLauncher
                family: Theme.fontText
              }
            }

            TextInput {
              id: searchInput
              Layout.fillWidth: true
              color: Theme.text

              font {
                pixelSize: Theme.fontSizeLauncher
                family: Theme.fontText
              }

              onTextChanged: root.searchQuery = text

              Keys.onPressed: function (event) {
                if (event.key === Qt.Key_Up) {
                  root.navigate(-1);
                  event.accepted = true;
                } else if (event.key === Qt.Key_Down) {
                  root.navigate(1);
                  event.accepted = true;
                } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                  if (root.filteredApps.length > 0)
                    root.launchEntry(root.filteredApps[root.selectedIndex]);
                  event.accepted = true;
                } else if (event.key === Qt.Key_Escape) {
                  AppLauncherState.hide();
                  event.accepted = true;
                }
              }
            }
          }

          ListView {
            id: listView
            width: parent.width
            height: Math.min(root.filteredApps.length, root.maxVisible) * root.itemHeight
            model: root.filteredApps
            clip: true
            interactive: false

            delegate: Item {
              id: appRow
              width: listView.width
              height: root.itemHeight

              readonly property bool sel: root.selectedIndex === index

              Rectangle {
                anchors.fill: parent
                color: appRow.sel ? Theme.overlay0 : "transparent"
              }

              // Icon
              Image {
                id: appIcon
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.fontSizeLauncher + 4
                height: width
                source: modelData.icon !== "" ? "image://icon/" + modelData.icon : ""
                smooth: true
                mipmap: true
              }

              Text {
                x: appIcon.x + appIcon.width + 10
                anchors.verticalCenter: parent.verticalCenter
                text: modelData.name
                color: Theme.text
                font {
                  pixelSize: Theme.fontSizeLauncher
                  family: Theme.fontText
                }
              }
            }
          }

          // Big icon preview for single match
          Item {
            width: parent.width
            height: root.panelH - 5 - (fontMetrics.height + 10) - listView.height - 12
            visible: root.filteredApps.length === 1

            Image {
              anchors.centerIn: parent
              width: Math.min(parent.height - 16, parent.width - 40)
              height: width
              source: root.filteredApps.length === 1 && root.filteredApps[0].icon !== "" ? "image://icon/" + root.filteredApps[0].icon : ""
              smooth: true
              mipmap: true
            }
          }
        }
      }
    }
  }
}
