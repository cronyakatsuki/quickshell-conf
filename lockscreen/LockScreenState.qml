pragma Singleton

import Quickshell.Io
import Quickshell
import Quickshell.Services.Pam
import QtQuick

Singleton {
  id: root

  property bool locked: false
  property bool authenticating: pam.active
  property bool authFailed: false

  PamContext {
    id: pam
    config: "login"

    onCompleted: result => {
      if (result === PamResult.Success) {
        root.unlock();
      } else {
        root.authFailed = true;
      }
      root.pendingPassword = "";
    }

    onError: error => {
      root.authFailed = true;
      pam.active = false;
      root.pendingPassword = "";
    }

    onPamMessage: {
      if (pam.responseRequired && !pam.messageIsError) {
        pam.respond(root.pendingPassword);
      }
    }
  }

  property string pendingPassword: ""

  function lock() {
    if (root.locked)
      return;
    authFailed = false;
    root.locked = true;
  }

  function unlock() {
    authFailed = false;
    root.locked = false;
  }

  function authenticate(password) {
    if (pam.active)
      return;

    authFailed = false;
    pendingPassword = password;

    pam.start();
  }

  IpcHandler {
    target: "lockscreen"

    function lock(): void {
      root.lock();
    }

    function isLocked(): bool {
      return root.locked;
    }
  }
}
