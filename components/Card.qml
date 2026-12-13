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
