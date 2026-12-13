// Hyprland workspaces — 9 fixed slots drawn as kanji numerals (一 二 三…).
// The color is the whole point here: bright = focused, normal = exists,
// dark grey = empty slot. Click a numeral to jump there (the dispatch
// call goes through my Lua shim in hyprland.lua, hence the hl.dsp… text).
import Quickshell.Hyprland
import QtQuick
import qs.services

Repeater {
  id: root
  model: 9

  readonly property var kanjiNumerals: ["一", "二", "三", "四", "五", "六", "七", "八", "九"]

  Text {
    // does this slot exist, and am I on it? Both recomputed on every
    // workspace change — nothing is cached here.
    property var ws: Hyprland.workspaces.values.find(w => w.id === index + 1)
    property bool isActive: Hyprland.focusedWorkspace?.id === (index + 1)
    text: kanjiNumerals[index]
    color: isActive ? Theme.rosewater : (ws ? Theme.text : Theme.surface1)

    font.family: Theme.fontCjk
    font.pixelSize: Theme.fontCjkSize
    font.bold: true

    MouseArea {
      anchors.fill: parent
      onClicked: Hyprland.dispatch("hl.dsp.focus({ workspace = " + (index + 1) + " })")
    }
  }
}
