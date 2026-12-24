import QtQuick

Rectangle {
  id: button
  required property string label
  required property color ink
  property string face: "JetBrainsMono Nerd Font"
  property int pixels: 14
  property bool dim: false
  signal pressed(int mouseButton)
  signal scrolled(int delta)
  implicitWidth: 30
  implicitHeight: 26
  color: Qt.rgba(ink.r, ink.g, ink.b, mouse.pressed ? 0.22 : mouse.containsMouse ? 0.08 : 0)
  Text {
    anchors.centerIn: parent
    text: button.label
    font.family: button.face
    font.pixelSize: button.pixels
    color: button.ink
    opacity: button.dim && !mouse.containsMouse ? 0.5 : 1
  }
  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
    onClicked: event => button.pressed(event.button)
    onWheel: event => button.scrolled(event.angleDelta.y)
  }
}
