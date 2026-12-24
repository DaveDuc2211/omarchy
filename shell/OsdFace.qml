import QtQuick

Rectangle {
  id: card
  required property color paper
  required property color ink
  required property color edge
  required property string icon
  required property int value
  implicitWidth: 278
  implicitHeight: 60
  color: paper
  border.color: edge
  border.width: 2
  Text {
    x: 18
    width: 24
    anchors.verticalCenter: parent.verticalCenter
    horizontalAlignment: Text.AlignHCenter
    color: card.ink
    text: card.icon
    font.family: "JetBrainsMono Nerd Font"
    font.pixelSize: 22
  }
  Rectangle {
    anchors.verticalCenter: parent.verticalCenter
    x: 58
    width: 142
    height: 6
    color: Qt.rgba(card.ink.r, card.ink.g, card.ink.b, 0.22)
    Rectangle {
      color: card.ink
      height: parent.height
      width: parent.width * Math.min(1, Math.max(0, card.value / 100))
      Behavior on width { NumberAnimation { duration: 90 } }
    }
  }
  Text {
    anchors.verticalCenter: parent.verticalCenter
    anchors.right: parent.right
    anchors.rightMargin: 18
    color: card.ink
    text: card.value + "%"
    font.family: "JetBrainsMono Nerd Font"
    font.pixelSize: 14
  }
}
