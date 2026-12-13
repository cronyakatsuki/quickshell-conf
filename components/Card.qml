// components/Card.qml — the themed panel box (color + border + radius)
// that popups, OSDs and the notification center are built from. The
// radiusValue/borderColor/borderWidth properties exist so a consumer can
// restyle the card without this file knowing about any specific use.

import QtQuick
import qs.services

Rectangle {
  id: root

  // Panel geometry
  property real radiusValue: Theme.radius
  property color borderColor: Theme.lavender
  property real borderWidth: Theme.borderWidth

  radius: root.radiusValue
  color: Theme.base
  border.width: root.borderWidth
  border.color: root.borderColor
}
