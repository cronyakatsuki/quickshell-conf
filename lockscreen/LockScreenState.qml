// lockscreen/LockScreenState.qml — the lockscreen's shared state + PAM
// (the password checking).
//
// ALL lock paths end up here (the stasis rune triggers, keybinds,
// `qs ipc call lockscreen lock`) → lock(). Keeping one door matters:
// when hyprlock still existed as a second lock client, the two stepped
// on each other and the state got stuck (the double-lock bug of
// 2026-12-13). Never start a second lock client.
//
// How a password check runs: AuthCard calls authenticate(password) →
// the password is stored in pendingPassword and PAM starts → when PAM
// asks for it (onPamMessage) we hand it over → PAM answers
// (onCompleted): success unlocks, failure sets authFailed (the AuthCard
// shakes and clears the field). The password is stored first because
// pam.respond() can only be called from inside the message handler.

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

  // the early-return makes this safe to call while already locked — it
  // must not reset authFailed while I am mid-typing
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

  // the single entry point for external triggers (stasis, keybinds):
  //   qs ipc call lockscreen lock
  // No unlock here on purpose — only a correct password can unlock, so
  // no process can bypass the lock.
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
