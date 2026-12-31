import QtQuick
import "../components"
import "../data"
import "../theme"

DashboardCard {
    id: ramCard
    height: 175

    Text {
        anchors { top: parent.top; left: parent.left }
        text: "RAM Usage"
        color: Theme.textPrimary
        font.pixelSize: 12
    }

    Graph {
        id: ramRing
        mode: "ring"
        ringParts: SystemData.ramParts
        anchors {
            left: parent.left
            verticalCenter: parent.verticalCenter
            leftMargin: 18
        }
        width: 125
        height: 125
    }

    Column {
        anchors {
            left: ramRing.right
            right: parent.right
            verticalCenter: parent.verticalCenter
            leftMargin: 12
            rightMargin: 10
        }
        spacing: 9

        Repeater {
            model: SystemData.ramParts
            delegate: Row {
                width: parent.width
                height: 15
                spacing: 7

                Rectangle {
                    width: 8
                    height: 8
                    radius: 2
                    color: modelData.color
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    text: modelData.label.padEnd(7) + " " + modelData.text
                    color: modelData.textColor
                    font.pixelSize: 10
                }
            }
        }
    }
}
