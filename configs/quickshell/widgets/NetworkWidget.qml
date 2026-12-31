import QtQuick
import "../components"
import "../data"
import "../theme"

DashboardCard {
    id: networkCard
    height: 205

    Column {
        anchors.fill: parent
        spacing: 2

        Text {
            text: "Network"
            color: Theme.textPrimary
            font.pixelSize: 12
        }

        Item {
            width: parent.width
            height: 16
            Text {
                anchors.left: parent.left
                text: "Upload"
                color: Theme.textPrimary
                font.pixelSize: 9
            }
            Text {
                anchors.right: parent.right
                text: SystemData.txRate
                color: Theme.textSecondary
                font.pixelSize: 8
            }
        }

        Graph {
            mode: "waveform"
            values: SystemData.uploadHist
            width: parent.width
            height: 48
        }

        Item {
            width: parent.width
            height: 16
            Text {
                anchors.left: parent.left
                text: "Download"
                color: Theme.textPrimary
                font.pixelSize: 9
            }
            Text {
                anchors.right: parent.right
                text: SystemData.rxRate
                color: Theme.textSecondary
                font.pixelSize: 8
            }
        }

        Graph {
            mode: "waveform"
            values: SystemData.downloadHist
            width: parent.width
            height: 48
        }
    }
}
