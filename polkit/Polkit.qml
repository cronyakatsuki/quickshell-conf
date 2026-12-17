import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Polkit
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.components
import qs.services

Scope {
  id: polkit

  // One global polkit agent
  PolkitAgent {
    id: agent
    path: "/org/quickshell/Polkit"
  }

  // bridge so other windows can see it
  readonly property var flow: agent.flow
  readonly property bool active: agent.isActive

  Variants {
    model: Quickshell.screens

    PanelWindow {
      id: root
      required property var modelData
      screen: modelData

      visible: polkit.active
      color: "transparent"
      exclusionMode: ExclusionMode.Ignore
      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.keyboardFocus: polkit.active ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
      WlrLayershell.namespace: "polkit"

      // Timer to not refocus right away cause quickshell quirk
      Timer {
        id: focusTimer
        interval: 50
        onTriggered: responseField.forceActiveFocus()
      }
      function refocusSoon() {
        focusTimer.restart();
      }

      anchors {
        top: true
        bottom: true
        left: true
        right: true
      }

      // Actual box holding the input box
      Card {
        id: card
        anchors.centerIn: parent
        implicitWidth: 400
        implicitHeight: content.implicitHeight + 48

        // Dissmiss on escape
        Keys.onPressed: function (event) {
          if (event.key === Qt.Key_Escape && polkit.flow) {
            polkit.flow.cancelAuthenticationRequest();
            event.accepted = true;
          }
        }

        // Layout holding it all together stacked
        ColumnLayout {
          id: content
          anchors {
            fill: parent
            margins: 24
          }

          // The row layout holding the lock icon and text/error
          RowLayout {
            spacing: 12
            Image {
              visible: !!polkit.flow && polkit.flow.iconName !== ""
              Layout.preferredHeight: 32
              Layout.preferredWidth: 32
              source: polkit.flow ? Quickshell.iconPath(polkit.flow.iconName, true) : ""
            }
            Text {
              Layout.fillWidth: true
              wrapMode: Text.Wrap
              text: polkit.flow ? polkit.flow.message : ""
              color: Theme.text
              font.family: Theme.fontUi
              font.pixelSize: Theme.fontSize
            }
          }

          // The actual input field
          TextField {
            id: responseField
            Layout.fillWidth: true
            // Only make it visible when the response is actually required
            visible: polkit.flow ? polkit.flow.isResponseRequired : false
            // Show what you type unless an actuall password
            echoMode: polkit.flow && polkit.flow.responseVisible ? TextInput.Normal : TextInput.Password
            // Show inside placeholder the polkit message
            placeholderText: polkit.flow ? polkit.flow.inputPrompt : ""
            placeholderTextColor: Theme.surface0
            color: Theme.text
            font.pixelSize: Theme.fontSize

            // On accenting the event (basically pressing enter)
            onAccepted: {
              if (!polkit.flow || text.length === 0)
                return;

              polkit.flow.submit(text);
              text = "";
            }
          }

          // Show error message
          Text {
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            visible: text !== ""
            text: polkit.flow ? (polkit.flow.supplementaryMessage !== "" ? polkit.flow.supplementaryMessage : (polkit.flow.failed ? "Authentication failed" : "")) : ""
            font.pixelSize: Theme.fontSizeSmall
            color: polkit.flow && (polkit.flow.supplementaryIsError || polkit.flow.failed) ? Theme.red : Theme.subtext0
          }

          // Cancel and authenticate button's
          RowLayout {
            Layout.alignment: Qt.AlignRight
            spacing: 8
            Button {
              text: "Cancel"
              onClicked: if (polkit.flow)
                polkit.flow.cancelAuthenticationRequest()
            }
            Button {
              text: "Authenticate"
              enabled: polkit.flow && polkit.flow.isResponseRequired && responseField.text.length > 0

              onClicked: {
                if (!polkit.flow)
                  return;
                polkit.flow.submit(responseField.text);
                responseField.text = "";
              }
            }
          }
        }
      }

      onVisibleChanged: if (visible)
        root.refocusSoon()

      // clear the field on every change
      Connections {
        target: polkit.flow
        enabled: polkit.flow !== null
        function onIsResponseRequiredChanged() {
          if (polkit.flow && polkit.flow.isResponseRequired) {
            responseField.text = "";
            root.refocusSoon();
          }
        }
        function onInputPromptChanged() {
          responseField.text = "";
          root.refocusSoon();
        }
      }

      Connections {
        target: agent
        function onAuthenticationRequestStarted() {
          responseField.text = "";
          root.refocusSoon();
        }
      }
    }
  }
}
