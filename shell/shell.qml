import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import Quickshell.Networking

ShellRoot {
  id: root
  readonly property string bin: Quickshell.env("HOME") + "/.local/bin/"
  property color paper: "#1a1b26"
  property color ink: "#a9b1d6"
  property color edge: "#7aa2f7"
  property string osdIcon: ""
  property int osdValue: 0
  FontLoader { id: logo; source: Qt.resolvedUrl("fonts/mark.ttf") }
  FileView {
    id: palette
    path: Quickshell.shellPath("palette.json")
    watchChanges: true
    onFileChanged: reload()
    onLoaded: {
      try {
        const p = JSON.parse(text())
        root.paper = p.background
        root.ink = p.foreground
        root.edge = p.border || p.accent
      } catch (e) { console.warn("Invalid palette:", e) }
    }
  }
  SystemClock { id: clock; precision: SystemClock.Minutes }
  PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
  readonly property var audio: Pipewire.defaultAudioSink?.audio
  readonly property var battery: UPower.displayDevice
  function launch(action) {
    const commands = {
      apps: [bin + "oligarchy-menu", "-show", "drun", "-show-icons"],
      terminal: ["kitty"], power: [bin + "oligarchy-power"],
      bluetooth: ["blueman-manager"], network: ["kitty", "-e", "nmtui"],
      audio: ["pavucontrol"], mute: [bin + "oligarchy-osd", "volume", "mute"],
      louder: [bin + "oligarchy-osd", "volume", "up"],
      quieter: [bin + "oligarchy-osd", "volume", "down"],
      battery: ["kitty", "-e", "sh", "-c", "upower -d; read -r _"]
    }
    if (action === "previous" || action === "next") {
      const step = action === "previous" ? "e-1" : "e+1"
      Hyprland.dispatch('hl.dsp.focus({ workspace = "' + step + '" })')
    } else if (commands[action]) Quickshell.execDetached(commands[action])
  }
  function workspaceList(active) {
    const result = []
    const all = Hyprland.workspaces.values
    for (let id = 1; id <= 10; ++id) {
      const ws = all.find(w => w.id === id)
      if (id <= 5 || ws || id === active)
        result.push({ id: id, occupied: !!ws && ws.toplevels.values.length > 0 })
    }
    return result
  }
  Variants {
    model: Quickshell.screens
    PanelWindow {
      id: panel
      required property var modelData
      screen: modelData
      readonly property var monitor: Hyprland.monitorFor(screen)
      anchors { top: true; left: true; right: true }
      implicitHeight: 26
      color: "transparent"
      WlrLayershell.namespace: "oligarchy-bar"
      BarFace {
        anchors.fill: parent
        paper: root.paper
        ink: root.ink
        logoFamily: logo.name
        clockText: Qt.formatDateTime(clock.date, "dddd HH:mm")
        current: panel.monitor?.activeWorkspace?.id ?? 1
        workspaces: root.workspaceList(current)
        trayItems: SystemTray.items
        networkIcon: Networking.wifiEnabled ? "" : "󰈀"
        audioIcon: !root.audio || root.audio.muted ? "󰝟" : root.audio.volume < 0.5 ? "" : ""
        battery: root.battery.ready && root.battery.isLaptopBattery ? Math.round(root.battery.percentage * 100) : -1
        onLaunch: action => root.launch(action)
        onFocusWorkspace: number => Hyprland.dispatch("hl.dsp.focus({ workspace = " + number + " })")
        onTrayClick: (item, button, x, y) => {
          if (button === Qt.MiddleButton) item.secondaryActivate()
          else if (button === Qt.RightButton || item.onlyMenu) {
            if (item.hasMenu) item.display(panel, x, y)
          } else item.activate()
        }
      }
    }
  }
  Timer { id: hideOsd; interval: 1200 }
  IpcHandler {
    target: "osd"
    function show(icon: string, value: int): void {
      root.osdIcon = icon
      root.osdValue = value
      hideOsd.restart()
    }
  }
  Variants {
    model: Quickshell.screens
    PanelWindow {
      required property var modelData
      screen: modelData
      visible: hideOsd.running && (!Hyprland.focusedMonitor || Hyprland.monitorFor(screen) === Hyprland.focusedMonitor)
      implicitWidth: 278
      implicitHeight: 60
      color: "transparent"
      exclusionMode: ExclusionMode.Ignore
      anchors.bottom: true
      margins.bottom: 67
      WlrLayershell.namespace: "oligarchy-osd"
      WlrLayershell.layer: WlrLayer.Overlay
      mask: Region {}
      OsdFace {
        anchors.fill: parent
        paper: root.paper
        ink: root.ink
        edge: root.edge
        icon: root.osdIcon
        value: root.osdValue
      }
    }
  }
}
