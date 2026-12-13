// app_launcher/AppLauncherState.qml — what I remember about the launcher:
// my last 12 launched app ids ("recents"), saved to disk (Qt Settings) so
// they survive restarts. Recents only change sort order (see
// AppLauncher.qml).
//
// The show/hide flag used to live here too, but that job moved to
// PickerMenu when I generalized the menu — this file is only about
// remembering what I launched.

pragma Singleton
import QtQuick
import QtCore
import Quickshell

QtObject {
  id: root

  property var recentIds: []

  property var _settings: Settings {
    category: "AppLauncher"
    property string recentIdsSerialized: "[]"
  }

  Component.onCompleted: {
    recentIds = JSON.parse(_settings.recentIdsSerialized);
  }

  // most-recent-first, capped at 12. Re-launching an old entry bumps it
  // back to the front instead of duplicating it.
  function recordLaunch(id) {
    var list = recentIds.slice();
    var idx = list.indexOf(id);

    if (idx !== -1)
      list.splice(idx, 1);

    list.unshift(id);

    if (list.length > 12)
      list = list.slice(0, 12);

    recentIds = list;
    _settings.recentIdsSerialized = JSON.stringify(list);
  }

  function clearRecents() {
    recentIds = [];
    _settings.recentIdsSerialized = "[]";
  }
}
