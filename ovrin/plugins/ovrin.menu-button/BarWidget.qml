import QtQuick
import Quickshell
import qs.Ui

BarWidget {
  id: root
  moduleName: "ovrin.menu-button"

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  WidgetButton {
    id: button
    objectName: "solitonMenuButton"
    anchors.fill: parent
    bar: root.bar

    text: ""
    labelVisible: false
    // WidgetButton otherwise equates empty text with "nothing to paint",
    // setting opacity to zero for this button AND its Image child.
    hasVisualContent: true

    fixedWidth: root.vertical ? root.barSize : 30
    fixedHeight: root.vertical ? 30 : -1
    tooltipText: "Soliton · Super+A (Right-click: Terminal · Middle-click: Menu)"

    Image {
      id: logo
      objectName: "solitonLogo"
      anchors.centerIn: parent
      width: Math.max(0, Math.min(24, parent.width - 2, parent.height - 2))
      height: width
      source: Qt.resolvedUrl("soliton-white-cutout-24px.png")
      fillMode: Image.PreserveAspectFit
      smooth: true
      mipmap: true
      cache: false
      asynchronous: false
    }

    onPressed: function(mouseButton) {
      if (!root.bar) return
      if (mouseButton === Qt.RightButton) {
        root.bar.run("xdg-terminal-exec")
      } else if (mouseButton === Qt.MiddleButton) {
        root.bar.run("omarchy-shell shell summon omarchy.menu")
      } else {
        // Launch Soliton if installed; otherwise fall back cleanly to Omarchy root menu.
        root.bar.run("bash -lc 'if [ -x \"$HOME/.local/bin/soliton\" ]; then exec \"$HOME/.local/bin/soliton\"; elif command -v soliton >/dev/null 2>&1; then exec soliton; else exec omarchy-shell shell summon omarchy.menu; fi'")
      }
    }
  }
}
