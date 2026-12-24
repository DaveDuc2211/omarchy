import QtQuick

Item {
  id: bar
  required property color paper
  required property color ink
  required property string clockText
  required property string logoFamily
  required property int current
  required property var workspaces
  required property var trayItems
  required property string audioIcon
  required property string networkIcon
  required property int battery
  signal launch(string action)
  signal focusWorkspace(int number)
  signal trayClick(var item, int button, real x, real y)
  implicitHeight: 26

  // Keep the clock on the physical center line even when tray items change.
  Rectangle {
    anchors.fill: parent
    gradient: Gradient {
      GradientStop { position: 0; color: Qt.rgba(bar.paper.r, bar.paper.g, bar.paper.b, 0.65) }
      GradientStop { position: 1; color: Qt.rgba(bar.paper.r, bar.paper.g, bar.paper.b, 0.28) }
    }
  }
  Row {
    id: left
    anchors.left: parent.left
    anchors.leftMargin: 8
    spacing: 1
    BarButton {
      ink: bar.ink
      label: "\ue900"
      face: bar.logoFamily
      pixels: 16
      onPressed: button => bar.launch(button === Qt.RightButton ? "terminal" : "apps")
    }
    Repeater {
      model: bar.workspaces
      BarButton {
        required property var modelData
        width: 20
        ink: bar.ink
        pixels: 12
        label: bar.current === modelData.id ? "󱓻" : String(modelData.id % 10)
        dim: bar.current !== modelData.id && !modelData.occupied
        onPressed: bar.focusWorkspace(modelData.id)
        onScrolled: delta => bar.launch(delta > 0 ? "previous" : "next")
      }
    }
  }
  Text {
    anchors.centerIn: parent
    visible: Math.max(left.width + 8, right.width + 8) + implicitWidth / 2 + 8 < bar.width / 2
    text: bar.clockText
    font.family: "JetBrainsMono Nerd Font"
    font.pixelSize: 12
    color: bar.ink
  }
  Row {
    id: right
    anchors.right: parent.right
    anchors.rightMargin: 8
    Item {
      width: Math.max(0, Math.min(tray.width, bar.width - left.width - controls.width - 24))
      height: 26
      clip: true
      Row {
        id: tray
        anchors.right: parent.right
        Repeater {
          model: bar.trayItems
          Item {
            id: entry
            required property var modelData
            width: 25
            height: 26
            Image {
              anchors.centerIn: parent
              source: entry.modelData.icon
              width: 16
              height: 16
              fillMode: Image.PreserveAspectFit
            }
            MouseArea {
              anchors.fill: parent
              acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
              onClicked: event => {
                const p = entry.mapToItem(bar, 0, entry.height)
                bar.trayClick(entry.modelData, event.button, p.x, p.y)
              }
              onWheel: event => entry.modelData.scroll(event.angleDelta.y, false)
            }
          }
        }
      }
    }
    Row {
      id: controls
      BarButton { ink: bar.ink; label: ""; onPressed: bar.launch("bluetooth") }
      BarButton {
        ink: bar.ink
        label: bar.audioIcon
        onPressed: button => bar.launch(button === Qt.MiddleButton ? "mute" : "audio")
        onScrolled: delta => bar.launch(delta > 0 ? "louder" : "quieter")
      }
      BarButton { ink: bar.ink; label: bar.networkIcon; onPressed: bar.launch("network") }
      BarButton {
        visible: bar.battery >= 0
        ink: bar.ink
        label: ["", "", "", "", ""][Math.max(0, Math.min(4, Math.round(bar.battery / 25)))]
        onPressed: bar.launch("battery")
      }
      BarButton { ink: bar.ink; label: ""; onPressed: bar.launch("power") }
    }
  }
}
