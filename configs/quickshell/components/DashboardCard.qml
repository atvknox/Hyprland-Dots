import QtQuick
import "../theme"

// Styled panel used by CpuWidget / RamWidget / NetworkWidget.
// Children are placed inside automatically (with a 9px margin),
// matching the original inline Rectangle+margins pattern.
//
// Usage:
//   DashboardCard {
//       width: parent.width
//       height: 220
//       Column { anchors.fill: parent; ... }
//   }
Rectangle {
    id: card
    default property alias content: inner.data

    radius: Theme.radiusCard
    color: Theme.bgAlt
    border { width: 1; color: Theme.border }

    Item {
        id: inner
        anchors { fill: parent; margins: 9 }
    }
}
