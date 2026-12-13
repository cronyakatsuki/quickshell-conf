// components/AuthCard.qml — the login box: clock + password field + the
// shake animation on a wrong password. It only handles the LOOKS — it
// knows nothing about PAM. What it hands to whoever uses it:
//   goes in:   authenticating / authFailed (true/false flags)
//   goes out:  accepted(password) — Enter pressed with some text
//   functions: clear() / refocus() / refocusSoon()
//
// Focus rules (learned the hard way): the password box must ALWAYS have
// the keyboard while the lock is up, or typing goes nowhere. Two ways to
// give it back:
//   refocus()      right now — for button clicks that steal focus
//   refocusSoon()  after 50ms — for a lock surface that just appeared,
//                  where the compositor has not handed us the keyboard
//                  yet and an instant focus call gets dropped

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.services

Item {
  id: root

  property bool authenticating: false
  property bool authFailed: false
  property string promptText: "Enter Password: "
  property string busyText: "Verifying..."

  signal accepted(string password)

  Timer {
    id: focusTimer

    interval: 50
    repeat: false
    onTriggered: pwField.forceActiveFocus()
  }

  // see the focus rules in the header: now vs. in 50ms
  function refocus() {
    pwField.forceActiveFocus();
  }

  function refocusSoon() {
    focusTimer.restart();
  }

  // wipes the field; callers that also want focus back pair it with
  // refocus()/refocusSoon() (e.g. Escape, re-lock)
  function clear() {
    pwField.text = "";
  }

  onAuthFailedChanged: {
    if (authFailed) {
      shakeAnim.start();
      clear();
    }
  }

  width: 320
  height: contentColumn.height

  property real animOffsetX: 0
  transform: Translate {
    x: root.animOffsetX
  }

  SequentialAnimation {
    id: shakeAnim
    loops: 1
    NumberAnimation {
      target: root
      property: "animOffsetX"
      to: -12
      duration: 50
      easing.type: Easing.OutQuad
    }
    NumberAnimation {
      target: root
      property: "animOffsetX"
      to: 12
      duration: 50
      easing.type: Easing.OutQuad
    }
    NumberAnimation {
      target: root
      property: "animOffsetX"
      to: -8
      duration: 50
      easing.type: Easing.OutQuad
    }
    NumberAnimation {
      target: root
      property: "animOffsetX"
      to: 8
      duration: 50
      easing.type: Easing.OutQuad
    }
    NumberAnimation {
      target: root
      property: "animOffsetX"
      to: 0
      duration: 50
      easing.type: Easing.OutQuad
    }
  }

  Column {
    id: contentColumn
    width: parent.width
    spacing: Theme.spacing

    Text {
      id: clock
      anchors.horizontalCenter: parent.horizontalCenter
      text: Time.time
      font.pixelSize: 80
      font.weight: Font.Thin
      color: Theme.text
    }

    Item {
      height: 12
      width: 1
    }

    Rectangle {
      id: fieldWrap
      width: parent.width
      height: 50
      radius: 14
      color: Theme.base
      border.width: pwField.activeFocus ? 2 : (root.authFailed ? 2 : 1)
      border.color: root.authFailed ? Theme.red : (pwField.activeFocus ? Theme.lavender : Theme.subtext0)

      Behavior on border.color {
        ColorAnimation {
          duration: 200
        }
      }

      Behavior on border.width {
        NumberAnimation {
          duration: 150
        }
      }

      RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        spacing: 10

        TextField {
          id: pwField
          Layout.fillWidth: true
          echoMode: TextInput.Password
          enabled: !root.authenticating
          placeholderText: root.authenticating ? root.busyText : root.promptText
          placeholderTextColor: Theme.surface0
          color: Theme.text
          background: null
          font.pixelSize: Theme.fontSize
          verticalAlignment: TextInput.AlignVCenter

          onAccepted: {
            if (text.length > 0)
              root.accepted(text);
          }

          Keys.onPressed: function (event) {
            if (event.key === Qt.Key_Escape) {
              if (!root.authenticating)
                root.clear();
              event.accepted = true;
            }
          }
        }

        BusyIndicator {
          visible: root.authenticating
          running: root.authenticating
          implicitWidth: 18
          implicitHeight: 18
        }
      }
    }

    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      text: "Incorrect Password"
      color: Theme.red
      font.pixelSize: Theme.fontSizeSmall
      font.weight: Font.Bold
      opacity: root.authFailed ? 1 : 0

      Behavior on opacity {
        NumberAnimation {
          duration: 200
          easing.type: Easing.InOutSine
        }
      }
    }
  }

  Component.onCompleted: clear()
}
