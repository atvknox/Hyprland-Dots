import QtQuick
import "../theme"

// One row in the Quick Apps list: icon + label + hover highlight + click signal.
Rectangle {
    id: btn

    property string icon: ""
    property string label: ""
    signal clicked()

    height: 48
    radius: Theme.radiusCard
    color: mouse.containsMouse ? "#20ffffff" : "transparent"

    Behavior on color {
        ColorAnimation { duration: 100 }
    }

    Row {
        anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
        spacing: 14

        Text {
            width: 22
            height: parent.height
            text: btn.icon
            color: Theme.textPrimary
            font { family: Theme.fontFamily; pixelSize: 18 }
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            height: parent.height
            text: btn.label
            color: "#eeeeee"
            font.pixelSize: 12
            verticalAlignment: Text.AlignVCenter
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: btn.clicked()
    }
}
