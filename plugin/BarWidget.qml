import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "daryn.ssh-profile"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  property bool popupOpen: false
  property string active: ""
  property var profiles: []
  readonly property string command: Quickshell.env("HOME") + "/.local/bin/ssh-switch"

  function close() { popupOpen = false }

  function read(text) {
    try {
      const data = JSON.parse(text)
      // Only names the command itself would accept are shown
      const valid = /^[A-Za-z0-9][A-Za-z0-9 ._-]{0,23}$/
      root.profiles = Object.keys(data.profiles).filter(n => valid.test(n)).sort()
      root.active = root.profiles.indexOf(data.active) >= 0 ? data.active : ""
    } catch (e) {
      root.profiles = []
      root.active = ""
    }
  }

  FileView {
    path: Quickshell.env("HOME") + "/.config/ssh-switch/profiles.json"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.read(text())
  }

  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.bar && root.bar.vertical ? "󰌆" : "󰌆 " + (root.active || strings.t("none"))
    centerFigures: false
    tooltipText: strings.t("tooltip")
    onPressed: function(mouseButton) { root.popupOpen = !root.popupOpen }
  }

  PopupCard {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.popupOpen
    contentWidth: popup.fittedContentWidth(Style.space(240))
    contentHeight: popup.fittedContentHeight(column.implicitHeight)

    Column {
      id: column
      width: parent.width
      spacing: Style.space(2)

      Repeater {
        model: root.profiles
        PopupMenuRow {
          required property string modelData
          text: modelData
          checked: modelData === root.active
          onTriggered: {
            root.close()
            Quickshell.execDetached([root.command, modelData])
          }
        }
      }

      PopupMenuRow {
        text: strings.t("add")
        onTriggered: {
          root.close()
          Quickshell.execDetached(["uwsm-app", "--", "xdg-terminal-exec", "--app-id=org.omarchy.terminal", "--title=SSH profiles",
            "-e", "bash", "-c", "\"$1\" add; read -rsn1 -p 'Press any key to close.'", "_", root.command])
        }
      }
    }
  }
}
