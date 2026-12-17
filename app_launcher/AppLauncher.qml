// app_launcher/AppLauncher.qml — the fuzzel-style app launcher, now just
// the "what apps are and what happens when one is picked" half.
//
// Everything generic (window, list, typing, arrows, the ipc toggle) lives
// in components/PickerMenu.qml now. What stays here is only what makes
// this menu an APP launcher: the entries (desktop entries), what counts
// as a match, the recents-first sort, and the launch action (umbriel
// spawn + remember the id).
//
// Rule of thumb while editing: if something here would make sense for
// ANY menu, it belongs over in PickerMenu instead.

import Quickshell
import QtQuick
import qs.components
import qs.app_launcher

Scope {
  PickerMenu {
    id: picker

    // same IPC target as the old inline handler — my hyprland bind
    // (`qs ipc call applauncher toggle`) keeps working untouched
    ipcTarget: "applauncher"

    // turn DesktopEntries into the { label, icon, payload } shape the
    // menu wants. The whole desktop entry goes into payload so the
    // launch code below can just use it, no second lookup by id.
    entries: {
      var vals = DesktopEntries.applications.values;
      return vals.map(function (e) {
        return {
          label: e.name,
          icon: e.icon,
          payload: e
        };
      });
    }

    // what counts as a match: the old launcher matched name, genericName
    // and keywords — same behavior, just injected as a function.
    // `q` arrives already lowercased from PickerMenu's shown binding.
    matchFn: function (e, q) {
      var p = e.payload;
      if (p.name.toLowerCase().indexOf(q) !== -1)
        return true;
      if (p.genericName && p.genericName.toLowerCase().indexOf(q) !== -1)
        return true;
      if (p.keywords) {
        for (let i = 0; i < p.keywords.length; i++)
          if (p.keywords[i].toLowerCase().indexOf(q) !== -1)
            return true;
      }
      return false;
    }

    // ordering, and this is where the old two-branch behavior lives:
    //   - with a query: plain alphabetical (searching wants predictability)
    //   - no query: my most recent launches first (AppLauncherState),
    //     everything else alphabetical after
    // sortFn can see the current query through `picker.query` — that is
    // why the instance has an id.
    // NOTE: recents ids of uninstalled apps simply never match an entry,
    // so they fall through to the alphabetical tail. That is also what
    // kills the old "'icon' of undefined" crash on stale recentIds.
    sortFn: function (a, b) {
      if (picker.query.trim() !== "")
        return a.label.localeCompare(b.label);

      var recent = AppLauncherState.recentIds;
      var ai = recent.indexOf(a.payload.id);
      var bi = recent.indexOf(b.payload.id);
      if (ai !== -1 && bi !== -1)
        return ai - bi;
      if (ai !== -1)
        return -1;
      if (bi !== -1)
        return 1;
      return a.label.localeCompare(b.label);
    }

    // what happens when I press Enter or click an app: launch + remember.
    // The menu only calls this — it never launches anything itself, which
    // is exactly why the power menu can reuse it later.
    onChosen: function (entry) {
      var e = entry.payload;
      AppLauncherState.recordLaunch(e.id);
      // umbriel msg spawn joins its remaining words into one shell command,
      // so shell-quote each parsed Exec token first. Going through the
      // compositor gives the app a launch activation token and a systemd
      // scope (this replaces the removed uwsm).
      function shq(s) {
        return "'" + String(s).replace(/'/g, "'\\''") + "'";
      }
      var cmd = e.command.map(shq).join(" ");
      if (e.workingDirectory)
        cmd = "cd " + shq(e.workingDirectory) + " && " + cmd;
      Quickshell.execDetached(["umbriel", "msg", "spawn", cmd]);
      picker.hide();
    }
  }
}
