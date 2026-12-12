import QtQuick
import qs.services

Rectangle {
  id: root

  // Panel geometry
  property real radiusValue: 12
  property color borderColor: Theme.lavender
  property real borderWidth: 2

  radius: root.radiusValue
  color: Theme.base
  border.width: root.borderWidth
  border.color: root.borderColor
}
