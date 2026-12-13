//@ pragma UseQApplication
//@ pragma IconTheme Papirus-Dark
import Quickshell
import qs.bar
import qs.notifications
import qs.osd
import qs.app_launcher
import qs.lockscreen

Scope {
  Bar {}
  NotificationCenter {}
  NotificationPopup {}
  Osd {}
  AppLauncher {}
  LockScreen {}
}
