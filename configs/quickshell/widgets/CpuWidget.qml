import QtQuick
import "../components"
import "../data"
import "../theme"

DashboardCard {
    id: cpuCard
    height: 220

    Column {
        anchors.fill: parent
        spacing: 6

        Text {
            text: "CPU usage"
            color: Theme.textPrimary
            font.pixelSize: 12
        }

        Graph {
            mode: "bars"
            values: SystemData.coreUsages
            width: parent.width
            height: 92
        }

        Row {
            width: parent.width
            spacing: 18

            Column {
                width: (parent.width - 18) / 2
                spacing: 2

                Repeater {
                    model: SystemData.coreUsages.slice(0, Math.min(4, SystemData.coreUsages.length))
                    delegate: Item {
                        width: parent.width
                        height: 13
                        Text {
                            anchors.left: parent.left
                            text: modelData.name
                            color: Theme.textSecondary
                            font.pixelSize: 9
                        }
                        Text {
                            anchors.right: parent.right
                            text: modelData.text
                            color: Theme.textPrimary
                            font.pixelSize: 9
                        }
                    }
                }
            }

            Column {
                width: (parent.width - 18) / 2
                spacing: 2

                Repeater {
                    model: SystemData.coreUsages.slice(4, 8)
                    delegate: Item {
                        width: parent.width
                        height: 13
                        Text {
                            anchors.left: parent.left
                            text: modelData.name
                            color: Theme.textSecondary
                            font.pixelSize: 9
                        }
                        Text {
                            anchors.right: parent.right
                            text: modelData.text
                            color: Theme.textPrimary
                            font.pixelSize: 9
                        }
                    }
                }
            }
        }
    }
}
