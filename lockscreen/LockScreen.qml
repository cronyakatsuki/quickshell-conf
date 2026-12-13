import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects
import qs.services

WlSessionLock {
  id: lock

  locked: LockScreenState.locked

  onLockedChanged: {
    if (LockScreenState.locked !== locked) {
      LockScreenState.locked = locked;
    }
  }

  WlSessionLockSurface {
    id: surface

    Rectangle {
      id: mainContainer
      anchors.fill: parent
      color: "#000000"

      Image {
        id: wallpaper
        anchors.fill: parent
        source: "file://" + Quickshell.env("HOME") + "/pic/Wallpapers/luffy.png"
        fillMode: Image.PreserveAspectCrop
        smooth: true
        asynchronous: false
        cache: true

        sourceSize.width: surface.width
        sourceSize.height: surface.height

        visible: false
      }

      // Blur the wallpaper
      MultiEffect {
        id: blurredWallpaper
        anchors.fill: parent
        source: wallpaper
        blurEnabled: true
        blur: 0.8
        blurMax: 32

        visible: wallpaper.status === Image.Ready
      }

      // Dark overlay for contrast
      Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: 0.45
      }

      Item {
        id: card
        width: 320
        height: contentColumn.height
        anchors.centerIn: parent

        property real animOffsetX: 0

        transform: Translate {
          x: card.animOffsetX
        }

        opacity: LockScreenState.locked ? 1 : 0
        scale: LockScreenState.locked ? 1 : 0.92

        Behavior on opacity {
          NumberAnimation {
            duration: 300
            easing.type: Easing.OutCubic
          }
        }

        Behavior on scale {
          NumberAnimation {
            duration: 350
            easing.type: Easing.OutBack
            easing.overshoot: 1.2
          }
        }

        SequentialAnimation {
          id: shakeAnim
          loops: 1
          NumberAnimation {
            target: card
            property: "animOffsetX"
            to: -12
            duration: 50
            easing.type: Easing.OutQuad
          }
          NumberAnimation {
            target: card
            property: "animOffsetX"
            to: 12
            duration: 50
            easing.type: Easing.OutQuad
          }
          NumberAnimation {
            target: card
            property: "animOffsetX"
            to: -8
            duration: 50
            easing.type: Easing.OutQuad
          }
          NumberAnimation {
            target: card
            property: "animOffsetX"
            to: 8
            duration: 50
            easing.type: Easing.OutQuad
          }
          NumberAnimation {
            target: card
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
            border.width: pwField.activeFocus ? 2 : (LockScreenState.authFailed ? 2 : 1)
            border.color: LockScreenState.authFailed ? Theme.red : (pwField.activeFocus ? Theme.lavender : Theme.subtext0)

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
                enabled: !LockScreenState.authenticating
                placeholderText: LockScreenState.authenticating ? "Verifying..." : "Enter Password: "
                placeholderTextColor: Theme.surface0
                color: Theme.text
                background: null
                font.pixelSize: Theme.fontSize
                verticalAlignment: TextInput.AlignVCenter

                onAccepted: {
                  if (text.length > 0)
                    LockScreenState.authenticate(text);
                }
              }

              BusyIndicator {
                visible: LockScreenState.authenticating
                running: LockScreenState.authenticating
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
            opacity: LockScreenState.authFailed ? 1 : 0

            Behavior on opacity {
              NumberAnimation {
                duration: 200
                easing.type: Easing.InOutSine
              }
            }
          }
        }

        Connections {
          target: LockScreenState
          function onAuthFailedChanged() {
            if (LockScreenState.authFailed) {
              shakeAnim.start();
              pwField.text = "";
              pwField.forceActiveFocus();
            }
          }
          function onLockedChanged() {
            if (!LockScreenState.locked) {
              pwField.text = "";
            } else {
              pwField.forceActiveFocus();
            }
          }
        }

        Component.onCompleted: pwField.forceActiveFocus()
      }
    }
  }
}
