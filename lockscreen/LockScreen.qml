// lockscreen/LockScreen.qml — the actual lock screen window.
// How the two lockscreen files split the work: this one talks to the
// compositor (WlSessionLock = "lock the screen now"), while
// LockScreenState keeps the shared flags (locked? checking password?) so
// outside triggers like stasis can lock without knowing about this file.
// When locked flips true the compositor hides everything else and shows
// our surface: blurred wallpaper → dark overlay → AuthCard in the middle,
// screen-off + suspend buttons at the bottom.

import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Effects
import qs.components
import qs.lockscreen
import qs.services

WlSessionLock {
  id: lock

  locked: LockScreenState.locked

  // if the lock ends some other way (surface dies etc.), write that back
  // into the shared state — otherwise the singleton would still say
  // "locked" while the desktop is usable again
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

      MultiEffect {
        id: blurredWallpaper
        anchors.fill: parent
        source: wallpaper
        blurEnabled: true
        blur: 0.8
        blurMax: 32

        visible: wallpaper.status === Image.Ready
      }

      Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: 0.45
      }

      AuthCard {
        id: authCard
        anchors.centerIn: parent

        authenticating: LockScreenState.authenticating
        authFailed: LockScreenState.authFailed

        onAccepted: password => LockScreenState.authenticate(password)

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
      }

      // screen-off + suspend buttons — SAFE, non-session actions only.
      // Lesson (2026-10-25): logout/reboot from inside a lock surface
      // hardlocks it; session-exit actions belong in a power menu instead.
      Row {
        anchors {
          bottom: parent.bottom
          bottomMargin: 150
          horizontalCenter: parent.horizontalCenter
        }

        spacing: dpmsButton.width / 2

        Rectangle {
          id: dpmsButton
          width: 80
          height: width
          radius: width / 2
          color: Theme.base
          border.width: Theme.borderWidth
          border.color: Theme.lavender

          Text {
            text: "󰶐"
            color: Theme.blue
            font.family: Theme.fontIcons
            font.pixelSize: dpmsButton.width / 2
            anchors {
              verticalCenter: parent.verticalCenter
              horizontalCenter: parent.horizontalCenter
            }
          }

          MouseArea {
            anchors.fill: parent
            onClicked: {
              Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.dpms({action = \"off\"})"]);
              authCard.refocus();
            }
          }
        }

        Rectangle {
          id: sleepButton
          width: 80
          height: width
          radius: width / 2
          color: Theme.base
          border.width: Theme.borderWidth
          border.color: Theme.lavender

          Text {
            text: "󰒲"
            color: Theme.blue
            font.family: Theme.fontIcons
            font.pixelSize: sleepButton.width / 2
            anchors {
              verticalCenter: parent.verticalCenter
              horizontalCenter: parent.horizontalCenter
            }
          }

          MouseArea {
            anchors.fill: parent
            onClicked: {
              Quickshell.execDetached(["systemctl", "suspend"]);
              authCard.refocus();
            }
          }
        }
      }

      // focus ritual: refocusSoon defers past the surface-mapping handshake
      // (forceActiveFocus is silently dropped before the compositor grants
      // keyboard to a freshly mapped lock surface). Both hooks needed:
      // Component.onCompleted = first map, Connections = every re-lock.
      Component.onCompleted: authCard.refocusSoon()

      Connections {
        target: LockScreenState
        function onLockedChanged() {
          if (LockScreenState.locked) {
            authCard.clear();
            authCard.refocusSoon();
          }
        }
      }
    }
  }
}
