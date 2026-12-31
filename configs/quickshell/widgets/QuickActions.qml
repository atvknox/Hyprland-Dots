import Quickshell.Wayland
import QtQuick
import Quickshell
import Quickshell.Io
import "../components"
import "../theme"

PanelWindow {
    id: quickActions
    WlrLayershell.layer: WlrLayer.Bottom
    anchors { left: true; top: true }
    margins { left: 314; top: 20 }
    implicitWidth: Theme.quickActionsWidth
    implicitHeight: Theme.quickActionsHeight
    color: "transparent"

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusPanel
        color: Theme.bgTranslucent
        border { width: 1; color: Theme.border }

        Column {
            anchors { fill: parent; margins: 14 }
            spacing: 6

            Text {
                text: "Quick Apps"
                color: Theme.textPrimary
                font.pixelSize: 13
                font.bold: true
                height: 28
                verticalAlignment: Text.AlignVCenter
            }

            Repeater {
                model: [
                    { icon: "󰖟", label: "Web Browser", proc: zenProcess },
                    { icon: "", label: "Terminal", proc: kittyProcess },
                    { icon: "󰉋", label: "File Manager", proc: thunarProcess },
                    { icon: "", label: "Telegram", proc: telegramProcess },
                    { icon: "󰺵", label: "Lutris", proc: lutrisProcess },
                    { icon: "󰨞", label: "Code", proc: codeProcess },
                    { icon: "󰇆", label: "Tor Browser", proc: torProcess }
                ]

                delegate: AppButton {
                    width: parent.width
                    icon: modelData.icon
                    label: modelData.label
                    onClicked: {
                        if (!modelData.proc.running)
                            modelData.proc.running = true
                    }
                }
            }
        }
    }

    Process { id: zenProcess; command: ["zen-browser"] }
    Process { id: kittyProcess; command: ["kitty"] }
    Process { id: thunarProcess; command: ["thunar"] }
    Process { id: telegramProcess; command: ["Telegram"] }
    Process { id: lutrisProcess; command: ["lutris"] }
    Process { id: codeProcess; command: ["code"] }
    Process { id: torProcess; command: ["tor-browser"] }
}
