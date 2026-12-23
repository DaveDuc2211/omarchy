import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import Quickshell.Networking

ShellRoot {
  id: root
  property string home: Quickshell.env("HOME")
  property string bin: home + "/.local/bin/"
  property color background: "#16161a"
  property color foreground: "#dddddd"
  property color accent: "#7aa2f7"
  FileView {
    id: palette
    path: Quickshell.shellDir + "/palette.json"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: {
      try {
        const p = JSON.parse(text());
        root.background = p.background;
        root.foreground = p.foreground;
        root.accent = p.accent;
      } catch (e) { console.warn("Invalid palette:", e); }
    }
  }
  SystemClock { id: clock; precision: SystemClock.Minutes }
  PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
  function launch(args) { Quickshell.execDetached(args); }
  component BarButton: Rectangle {
    id: button
    property string label
    property bool selected: false
    signal clicked()
    implicitWidth: labelText.implicitWidth + 12
    implicitHeight: 28
    radius: 5
    color: selected || mouse.containsMouse ? root.accent : "transparent"
    Text {
      id: labelText
      anchors.centerIn: parent
      color: button.selected || mouse.containsMouse ? root.background : root.foreground
      text: button.label
      font.pixelSize: 13
      font.family: "sans-serif"
    }
    MouseArea { id: mouse; anchors.fill: parent; hoverEnabled: true; onClicked: button.clicked() }
  }
  Variants {
    model: Quickshell.screens
    PanelWindow {
      id: bar
      required property var modelData
      screen: modelData
      anchors { top: true; left: true; right: true }
      implicitHeight: 34
      color: root.background
      RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        spacing: 4
        BarButton { label: "Apps"; onClicked: root.launch(["rofi", "-show", "drun"]) }
        Repeater {
          model: 10
          BarButton {
            required property int index
            label: String(index + 1)
            selected: Hyprland.focusedWorkspace?.id === index + 1
            onClicked: root.launch(["hyprctl", "dispatch", "hl.dsp.focus({ workspace = " + (index + 1) + " })"])
          }
        }
        Item { Layout.fillWidth: true }
        Text {
          color: root.foreground
          text: Qt.formatDateTime(clock.date, "ddd d MMM  HH:mm")
          font.pixelSize: 13
        }
        Item { Layout.fillWidth: true }
        Repeater {
          model: SystemTray.items
          Item {
            id: tray
            required property var modelData
            implicitWidth: 22
            implicitHeight: 24
            Image { anchors.fill: parent; source: tray.modelData.icon; fillMode: Image.PreserveAspectFit }
            MouseArea {
              anchors.fill: parent
              acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
              onClicked: mouse => {
                if (mouse.button === Qt.MiddleButton) tray.modelData.secondaryActivate();
                else if (mouse.button === Qt.RightButton || tray.modelData.onlyMenu) {
                  const pos = tray.mapToItem(null, 0, tray.height);
                  if (tray.modelData.hasMenu) tray.modelData.display(bar, pos.x, pos.y);
                } else tray.modelData.activate();
              }
              onWheel: wheel => tray.modelData.scroll(wheel.angleDelta.y, false)
            }
          }
        }
        BarButton { label: "BT"; onClicked: root.launch(["blueman-manager"]) }
        BarButton {
          label: Pipewire.defaultAudioSink?.audio ? (Pipewire.defaultAudioSink.audio.muted ? "Muted" : Math.round(Pipewire.defaultAudioSink.audio.volume * 100) + "%") : "Audio"
          onClicked: root.launch(["pavucontrol"])
        }
        BarButton { label: Networking.wifiEnabled ? "Network" : "Wi-Fi off"; onClicked: root.launch(["kitty", "-e", "nmtui"]) }
        BarButton {
          visible: UPower.displayDevice.ready && UPower.displayDevice.isLaptopBattery
          label: Math.round(UPower.displayDevice.percentage * 100) + "%"
          onClicked: root.launch(["kitty", "-e", "sh", "-c", "upower -d; read -r _"])
        }
        BarButton { label: "Power"; onClicked: root.launch([root.bin + "oligarchy-power"]) }
      }
    }
  }
}
