import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.Commons

// Neutral fullscreen fade for logout/reboot; no boot-splash branding.
Item {
  id: root

  property bool active: false
  property bool fadeStarted: false
  property real coverOpacity: 0

  function show() {
    Hyprland.refreshMonitors()
    if (!active) {
      fadeIn.stop()
      coverOpacity = 0
      fadeStarted = false
      active = true
      safetyTimer.restart()
      Qt.callLater(startFadeIfReady)
    }
    return String(fadeIn.duration)
  }

  // Snap straight back to the desktop when an exit is rejected so the failure
  // notification is immediately visible.
  function hide() {
    safetyTimer.stop()
    fadeIn.stop()
    active = false
    fadeStarted = false
    coverOpacity = 0
  }

  function startFadeIfReady() {
    if (!active || fadeStarted) return
    if (Quickshell.screens.length > 0 && covers.instances.length < Quickshell.screens.length) return
    fadeStarted = true
    if (fadeIn.duration > 0) fadeIn.restart()
    else coverOpacity = 1
  }

  // Full-screen transition rather than a repeated UI control; matches
  // startup-cover.qml's 420 ms fade-out (agents/skills/motion.md).
  NumberAnimation {
    id: fadeIn
    target: root
    property: "coverOpacity"
    from: 0
    to: 1
    duration: Style.duration(400)
    easing.type: Easing.OutCubic
  }

  // Never leave the desktop permanently covered if the exit request is aborted.
  Timer {
    id: safetyTimer
    interval: 15000
    onTriggered: root.hide()
  }

  Variants {
    id: covers
    model: root.active ? Quickshell.screens : []

    PanelWindow {
      id: panel
      required property var modelData
      screen: modelData
      // Keep the window surface transparent and animate opacity on the inner
      // rectangle so mapping the window cannot flash black before the fade.
      color: "transparent"
      anchors { top: true; bottom: true; left: true; right: true }
      exclusionMode: ExclusionMode.Ignore
      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
      WlrLayershell.namespace: "omarchy-shutdown"

      MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        cursorShape: Qt.BlankCursor
      }

      Component.onCompleted: {
        if ("cursorShape" in WlrLayershell) WlrLayershell.cursorShape = Qt.BlankCursor
        root.startFadeIfReady()
      }

      Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: root.coverOpacity
        clip: true


      }
    }
  }
}

