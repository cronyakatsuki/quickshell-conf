// components/PickerMenu.qml — the reusable "dmenu-style" menu.
//
// This is the generic half of the old app launcher, pulled out so every
// future menu (power menu, volume picker, ...) can reuse it: window,
// list, typing to filter, arrow keys. A menu only says WHAT the entries
// are and what to DO when one gets picked.
//
// What a menu sets up (this is the whole API):
//   entries       [{ label, icon, payload }] — label/icon get drawn,
//                 payload is whatever the menu wants to carry along (an
//                 app, a command, a device id). This file never looks
//                 inside it — that is what makes it reusable.
//   matchFn(e,q)  what counts as a match when typing (default: the label)
//   sortFn(a,b)   list order (default: the order entries came in)
//   filterEnabled false for tiny menus where searching makes no sense
//   ipcTarget     its own `qs ipc call <target> toggle` name
//   charWidth     panel width in avg chars (default: 40)
//   itemCount     rows sized for; height stays fixed even when fewer
//                 match (default: 10)
//   fontSize      font pixel size for prompt + rows (default:
//                 Theme.fontSizeLauncher)
//   chosen(entry) Enter/click ends up here — the menu decides what
//                 "picked" means (launch, power off, switch device...)
//
// Sanity check: a new menu type should work WITHOUT editing anything
// below this comment block.

import Quickshell
import Quickshell.Io       // IpcHandler lives here, not in base Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts     // RowLayout / Layout.fillWidth in the prompt row
import qs.services

Scope {
  id: menu

  // ─── what a menu sets up (the API) ───

  property var entries: []
  property bool filterEnabled: true
  property var matchFn: (e, q) => e.label.toLowerCase().includes(q.toLowerCase())
  property var sortFn: null
  property string ipcTarget: "picker"
  property string prompt: ">"
  property real charWidth: 40
  property int itemCount: 10
  property real fontSize: Theme.fontSizeLauncher

  signal chosen(var entry)

  // ─── shared menu state ───
  // This lives HERE, not in the per-screen windows below: I only have
  // one keyboard, so two screens must show the SAME cursor and the SAME
  // query. The windows just mirror this.

  property bool visible: false
  property string query: ""
  property int selectedIndex: 0

  function show() {
    visible = true;
  }
  function hide() {
    visible = false;
  }

  // The list on screen: entries minus the filtered-out ones, in sortFn
  // order. This is a QML binding, so every keystroke re-runs it and the
  // ListView below updates by itself — there is no manual "refresh()"
  // anywhere, and that is on purpose.
  readonly property var shown: {
    var q = query.trim().toLowerCase();
    var list = entries.slice();

    if (filterEnabled && q !== "")
      list = list.filter(e => matchFn(e, q));

    if (sortFn)
      list.sort(sortFn);

    return list;
  }

  // typing resets the cursor back to the top of the new result list
  onShownChanged: selectedIndex = 0

  // moving the cursor with the keyboard. This only touches shared state;
  // each window scrolls its own list into view further down (the
  // Connections block). That is also why this function can live out here
  // without knowing about any window.
  function navigate(delta) {
    if (shown.length === 0)
      return;
    selectedIndex = (selectedIndex + delta + shown.length) % shown.length;
  }

  // when the menu opens: wipe query + cursor. Each window clears its own
  // input box and grabs focus — see its onVisibleChanged further down.
  onVisibleChanged: if (visible)
    resetUi()

  function resetUi() {
    query = "";
    selectedIndex = 0;
  }

  // The ipc toggle lives HERE, not in the per-screen windows: qs ipc
  // names must be registered exactly once, and the Variants below makes
  // one window per screen — inside there, two screens would both claim
  // the same name and fight. The `: void` bit is required: qs ipc only
  // sees functions that declare what they return. ipcTarget comes from
  // the menu, so each one gets its own name and my existing hyprland
  // binds (e.g. `qs ipc call applauncher toggle`) keep working as-is.
  IpcHandler {
    target: menu.ipcTarget

    function toggle(): void {
      menu.visible = !menu.visible;
    }
  }

  // one window per screen, same as Bar.qml — Variants hands each copy
  // its screen through modelData
  Variants {
    model: Quickshell.screens

    PanelWindow {
      id: root
      required property var modelData
      screen: modelData

      visible: menu.visible
      color: "transparent"
      // let clicks through everywhere except our own panel — this window
      // covers the whole screen so it must not eat clicks on other apps
      exclusionMode: ExclusionMode.Ignore

      WlrLayershell.layer: WlrLayer.Overlay
      // while the menu is open the keyboard is OURS (Exclusive) — typing
      // must go to the search field, not to the focused window underneath
      WlrLayershell.keyboardFocus: menu.visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
      WlrLayershell.namespace: menu.ipcTarget

      anchors {
        top: true
        bottom: true
        left: true
        right: true
      }

      // font measuring (came over from the launcher): size the panel by
      // measuring the actual font instead of hardcoding pixels, so a
      // font change in Theme never breaks the layout
      TextMetrics {
        id: fontMetrics
        font.family: Theme.fontText
        font.pixelSize: menu.fontSize
        text: "W"
      }

      TextMetrics {
        id: widthSample
        font.family: fontMetrics.font.family
        font.pixelSize: menu.fontSize
        text: "0123456789abcdefghij" // 20 chars → /20 ≈ avg char width
      }

      // panel size — FIXED height, sized for maxVisible rows even when
      // fewer match. That is the trick that keeps the panel from jumping
      // around while typing.
      readonly property int maxVisible: menu.itemCount
      readonly property int itemHeight: fontMetrics.height + 8
      // width = 40 chars of text + the ">" prompt glyph + paddings
      readonly property int panelW: Math.round(widthSample.width / 20 * menu.charWidth) + menu.fontSize + 4 + 45
      readonly property int panelH: 5 + (fontMetrics.height + 10) + maxVisible * itemHeight + 12

      // click-away: this fills the whole screen behind the panel, so any
      // click that is not on the panel closes the menu
      MouseArea {
        anchors.fill: parent
        enabled: menu.visible
        onClicked: menu.hide()
      }

      // The panel itself (the only visible thing in the window)
      Rectangle {
        id: panel
        width: root.panelW
        height: root.panelH

        // dead center of the screen
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter

        radius: Theme.radiumMedium
        border.color: Theme.lavender
        border.width: Theme.borderWidth
        color: Theme.base

        Column {
          anchors {
            top: parent.top
            topMargin: 5
            left: parent.left
            leftMargin: 15
            right: parent.right
            rightMargin: 15
          }
          spacing: 0

          // prompt row: ">" + the search input
          RowLayout {
            width: parent.width
            height: fontMetrics.height + 10
            spacing: 5

            Text {
              text: menu.prompt
              color: Theme.text
              font {
                pixelSize: menu.fontSize
                family: Theme.fontText
              }
            }

            TextInput {
              id: searchInput
              Layout.fillWidth: true
              color: Theme.text

              font {
                pixelSize: menu.fontSize
                family: Theme.fontText
              }

              // every keystroke lands in the shared query → shown re-filters
              onTextChanged: menu.query = text

              // key handling. IMPORTANT: only the keys this switch uses
              // get event.accepted — everything else (the letters I type)
              // must keep flowing into this TextInput. Accepting all
              // events here would make the menu impossible to type into.
              Keys.onPressed: function (event) {
                switch (event.key) {
                case Qt.Key_Up:
                  menu.navigate(-1);
                  event.accepted = true;
                  break;
                case Qt.Key_Down:
                  menu.navigate(1);
                  event.accepted = true;
                  break;
                case Qt.Key_Return:
                case Qt.Key_Enter:
                  if (menu.shown.length > 0)
                    menu.chosen(menu.shown[menu.selectedIndex]);
                  event.accepted = true;
                  break;
                case Qt.Key_Escape:
                  menu.hide();
                  event.accepted = true;
                  break;
                }
              }
            }
          }

          ListView {
            id: listView
            width: parent.width
            // height follows the MATCH COUNT (capped at maxVisible) while
            // panelH stays fixed — that is the trick that stops the panel
            // from resizing as I type
            height: Math.min(menu.shown.length, root.maxVisible) * root.itemHeight
            model: menu.shown
            clip: true
            // no wheel scrolling: this is a keyboard-first menu, arrows
            // are the interface (mouse still works via hover/click below)
            interactive: false

            delegate: Item {
              id: row
              width: listView.width
              height: root.itemHeight

              // injected by the ListView for each row of `menu.shown`
              required property var modelData
              required property int index

              // one cursor for both inputs: keyboard arrows AND mouse
              // hover write the same selectedIndex
              readonly property bool sel: menu.selectedIndex === index

              Rectangle {
                anchors.fill: parent
                color: row.sel ? Theme.overlay0 : "transparent"
              }

              // entry icon (works for apps AND anything else with an icon
              // name — power menu entries included)
              Image {
                id: entryIcon
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                width: menu.fontSize + 4
                height: width
                source: modelData.icon !== "" ? "image://icon/" + modelData.icon : ""
                smooth: true
                mipmap: true
              }

              Text {
                x: entryIcon.x + entryIcon.width + 10
                anchors.verticalCenter: parent.verticalCenter
                text: modelData.label
                color: Theme.text
                font {
                  pixelSize: menu.fontSize
                  family: Theme.fontText
                }
              }

              // modelData IS the entry — no need to look it up by index
              MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onEntered: menu.selectedIndex = index
                onClicked: menu.chosen(modelData)
              }
            }
          }

          // big icon preview when exactly one entry matches (kept from the
          // launcher — it falls out for free since every entry has icon)
          Item {
            width: parent.width
            height: root.panelH - 5 - (fontMetrics.height + 10) - listView.height - 12
            visible: menu.shown.length === 1

            Image {
              anchors.centerIn: parent
              width: Math.min(parent.height - 16, parent.width - 40)
              height: width
              source: menu.shown.length === 1 && menu.shown[0].icon !== "" ? "image://icon/" + menu.shown[0].icon : ""
              smooth: true
              mipmap: true
            }
          }
        }
      }

      // when the shared cursor moves (arrows or hover), every screen
      // scrolls its own list so the selection stays visible. Kept out of
      // navigate() on purpose — in there it would need a handle on THIS
      // window's list.
      Connections {
        target: menu
        function onSelectedIndexChanged() {
          if (menu.shown.length > 0)
            listView.positionViewAtIndex(menu.selectedIndex, ListView.Contain);
        }
      }

      // the per-screen half of "menu opened" (menu.resetUi() above does
      // the shared half): wipe the input box and grab the keyboard.
      // forceActiveFocus() is instant here because this window is only
      // hidden/shown, never re-created — unlike the lockscreen, which
      // needs refocusSoon() because its surface is brand new every lock.
      onVisibleChanged: {
        if (visible) {
          searchInput.text = "";
          searchInput.forceActiveFocus();
        }
      }
    }
  }
}
