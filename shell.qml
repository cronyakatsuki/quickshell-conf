// shell.qml — the top of the whole shell. Everything gets started here.
// Each feature lives in its own folder (bar/, notifications/, osd/,
// app_launcher/, lockscreen/); the shared bits are services/ (data
// singletons) and components/ (reusable widgets).
//@ pragma UseQApplication
//@ pragma IconTheme Papirus-Dark
import Quickshell
import qs.bar
import qs.notifications
import qs.osd
import qs.app_launcher
import qs.lockscreen
import qs.polkit
import qs.menus

Scope {
  Bar {}
  NotificationCenter {}
  NotificationPopup {}
  Osd {}
  AppLauncher {}
  LockScreen {}
  Polkit {}
  PowerMenu {}
  AudioOutput {}
}
