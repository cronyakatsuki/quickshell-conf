import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Effects
import qs.components
import qs.lockscreen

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

      Connections {
        target: LockScreenState
        function onLockedChanged() {
          if (LockScreenState.locked)
            authCard.clear();
        }
      }
    }
  }
}
