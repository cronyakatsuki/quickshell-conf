// Umbriel workspaces - Dynamic workspaces with max number being 9 in japanese kanji (一 二 三…).
// The color is the whole point here: bright = focused, normal = exists,
// dark grey = empty slot. Click a numeral to jump there (the dispatch
// call goes through my Lua shim in hyprland.lua, hence the hl.dsp… text).
import Quickshell
import QtQuick
import qs.services

Repeater {
  id: root
  model: UmbrielState.workspaces

  readonly property var kanjiNumerals: ["一", "二", "三", "四", "五", "六", "七", "八", "九"]

  Text {
    // does this slot exist, and am I on it? Both recomputed on every
    // workspace change — nothing is cached here.
    property var ws: UmbrielState.workspaces.find(w => w.index === index + 1)
    text: kanjiNumerals[index]
    color: ws?.active ? Theme.rosewater : (ws?.occupied ? Theme.text : ws?.urgent ? Theme.red : Theme.surface1)

    font.family: Theme.fontCjk
    font.pixelSize: Theme.fontCjkSize
    font.bold: true

    MouseArea {
      anchors.fill: parent
      onClicked: Quickshell.execDetached(["umbriel", "msg", "workspace-switch", String(index + 1)])
    }
  }
}
