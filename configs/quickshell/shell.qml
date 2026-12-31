import Quickshell.Wayland
import QtQuick
import Quickshell
import "widgets"
import "theme"
import "./components"

ShellRoot {

    PanelWindow {
        id: systemDashboard
        WlrLayershell.layer: WlrLayer.Bottom
        anchors { left: true; top: true }
        margins { left: 6; top: 20 }
        implicitWidth: Theme.dashboardWidth
        implicitHeight: Theme.dashboardHeight
        color: "transparent"

        Rectangle {
            anchors.fill: parent
            radius: Theme.radiusPanel
            color: Theme.bg
            border { width: 1; color: Theme.border }

            Column {
                anchors { fill: parent; margins: 8 }
                spacing: 7

                Text {
                    width: parent.width
                    height: 26
                    verticalAlignment: Text.AlignVCenter
                    text: "System Dashboard"
                    color: Theme.textPrimary
                    font.pixelSize: 13
                }

                CpuWidget { width: parent.width }
                RamWidget { width: parent.width }
                NetworkWidget { width: parent.width }
            }
        }
    }

    QuickActions {}
    CalendarClock {}
}
