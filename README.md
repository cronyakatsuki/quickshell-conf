# Quickshell config

This quickshell config is ever growing, hoping to create a simple shell
that works exactly how I wan't it to work.

## Why create my own shell

I'm not a fun of shell's like noctalia, mostly for the way how noctalia handels
settings, and menu's. Everything is in one big control settings menu with no
popups for simple stuff like changing your current pipewire output node, which
just irks me so much. They also implement a lot of stuff that already have good
practically preinstalled tools like nmtui, htop, or other such good tools that
are either preinstalled or plainly better than what you can create inside of a
quickshell shell.

## Current state of the config

The shell is still growing, slowly adding in stuff I have missed from when I
used plasma like osd for volume changing or my power profile. Or just generally
wanted to replace a tool like my notification daemon or fuzzel.

I plan on adding quite a bit more stuff like managing wallpaper directly from
using quickshell as the damon so that I can change them from inside of swayimg
(No need to recreate a wallpaper picker when swayimg support and can just use
ipc with quickshell to change on demand), and replace hyprlock and maybe even
tuigreet with my own quickshell greetd greeter.

### Current Features

This here is a list of current features of the shell

- Bar | Simple bar with next features
    - Hyprland workspaces
    - Current window name
    - Mpris current playing with toggling on right click
    - Cpu usage
    - Cpu temp
    - Memory usage
    - Nvidia gpu usage and temp
    - Volume and popup to change default output node on left click
    - Number of connected bt devices, power off bluetooth with right click
    - Current date and time
    - System tray icons
- Notification daemon with sinmple notificaton center
- Volume osd that shows on volume change
- Power profile osd that shows on power profile changing
- App launcher that mimics fuzzel in looks
