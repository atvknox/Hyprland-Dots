import Quickshell.Wayland
import QtQuick
import Quickshell
import "../theme"

PanelWindow {
    id: calendarClockPanel
    WlrLayershell.layer: WlrLayer.Bottom
    anchors { left: true; top: true }
    margins { left: 314; top: 472 }
    implicitWidth: Theme.calendarWidth
    implicitHeight: Theme.calendarHeight
    color: "transparent"

    property int currentPage: 0
    property var currentDate: new Date()
    property var calendarDays: []
    property string timeText: "00:00"
    property string secondsText: "00"
    property int lastDate: -1

    function monthName(m) {
        return ["January", "February", "March", "April", "May", "June",
                "July", "August", "September", "October", "November", "December"][m]
    }

    function weekdayName(d) {
        return ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"][d]
    }

    function buildCalendar() {
        var date = currentDate
        var year = date.getFullYear()
        var month = date.getMonth()
        var today = date.getDate()

        var firstDay = new Date(year, month, 1).getDay()
        var daysInMonth = new Date(year, month + 1, 0).getDate()
        var prevMonthDays = new Date(year, month, 0).getDate()

        var result = new Array(42)

        for (var i = 0; i < 42; i++) {
            var dayNum, actualMonth = month, actualYear = year
            var isCurrent = true

            if (i < firstDay) {
                dayNum = prevMonthDays - firstDay + i + 1
                actualMonth--
                if (actualMonth < 0) { actualMonth = 11; actualYear-- }
                isCurrent = false
            } else if (i >= firstDay + daysInMonth) {
                dayNum = i - firstDay - daysInMonth + 1
                actualMonth++
                if (actualMonth > 11) { actualMonth = 0; actualYear++ }
                isCurrent = false
            } else {
                dayNum = i - firstDay + 1
            }

            result[i] = {
                day: dayNum,
                current: isCurrent,
                today: isCurrent && dayNum === today
            }
        }

        return result
    }

    function updateClock() {
        var now = new Date()
        var h = now.getHours()
        var m = now.getMinutes()
        var s = now.getSeconds()

        timeText = (h < 10 ? "0" : "") + h + ":" + (m < 10 ? "0" : "") + m
        secondsText = (s < 10 ? "0" : "") + s
    }

    function updateSeconds() {
        var s = new Date().getSeconds()
        secondsText = (s < 10 ? "0" : "") + s
    }

    Component.onCompleted: {
        calendarDays = buildCalendar()
        lastDate = currentDate.getDate()
        updateClock()
    }

    // Ticks the clock every second
    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            calendarClockPanel.updateClock()
            calendarClockPanel.updateSeconds()
        }
    }

    // Rebuilds the calendar grid once a day rolls over
    Timer {
        interval: 60000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            var now = new Date()
            if (calendarClockPanel.lastDate !== now.getDate()) {
                calendarClockPanel.currentDate = now
                calendarClockPanel.calendarDays = calendarClockPanel.buildCalendar()
                calendarClockPanel.lastDate = now.getDate()
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusPanel
        color: Theme.bgTranslucent
        border { width: 1; color: Theme.border }
        clip: true

        Row {
            id: pages
            width: calendarClockPanel.width * 2
            height: calendarClockPanel.height
            x: -calendarClockPanel.currentPage * calendarClockPanel.width

            Behavior on x {
                NumberAnimation {
                    duration: 280
                    easing.type: Easing.OutCubic
                }
            }

            // Calendar Page
            Item {
                width: calendarClockPanel.width
                height: calendarClockPanel.height

                Column {
                    anchors { fill: parent; margins: 10 }
                    spacing: 6

                    Item {
                        width: parent.width
                        height: 24
                        Text {
                            anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                            text: calendarClockPanel.monthName(calendarClockPanel.currentDate.getMonth()) + " " + calendarClockPanel.currentDate.getFullYear()
                            color: Theme.textPrimary
                            font.pixelSize: 13
                            font.bold: true
                        }
                    }

                    Row {
                        width: parent.width
                        height: 36
                        spacing: 0
                        Repeater {
                            model: 7
                            Text {
                                width: parent.width / 7
                                horizontalAlignment: Text.AlignHCenter
                                text: calendarClockPanel.weekdayName(index)
                                color: Theme.textSecondary
                                font.pixelSize: 8
                            }
                        }
                    }

                    Grid {
                        width: parent.width
                        height: 102
                        columns: 7
                        rows: 6

                        Repeater {
                            model: calendarClockPanel.calendarDays
                            delegate: Item {
                                width: parent.width / 7
                                height: parent.height / 6

                                Rectangle {
                                    visible: modelData.today
                                    anchors.centerIn: parent
                                    width: 22
                                    height: 22
                                    radius: 11
                                    color: "#eeeeee"
                                }

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.day
                                    color: modelData.today ? "#111111" : (modelData.current ? "#eeeeee" : Theme.textMuted)
                                    font.pixelSize: 9
                                    z: 1
                                }
                            }
                        }
                    }
                }
            }

            // Clock Page
            Item {
                width: calendarClockPanel.width
                height: calendarClockPanel.height

                Column {
                    anchors.centerIn: parent
                    spacing: 2

                    Text {
                        width: 220
                        horizontalAlignment: Text.AlignHCenter
                        text: calendarClockPanel.timeText
                        color: Theme.textPrimary
                        font.pixelSize: 48
                        font.weight: Font.Light
                    }

                    Text {
                        width: 220
                        horizontalAlignment: Text.AlignHCenter
                        text: ":" + calendarClockPanel.secondsText
                        color: "#888888"
                        font.pixelSize: 13
                    }

                    Text {
                        width: 220
                        horizontalAlignment: Text.AlignHCenter
                        text: {
                            var d = calendarClockPanel.currentDate
                            return ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"][d.getDay()] + ", " + d.getDate() + " " + calendarClockPanel.monthName(d.getMonth())
                        }
                        color: "#cccccc"
                        font.pixelSize: 10
                    }
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            property real startX: 0
            onPressed: function(mouse) { startX = mouse.x }
            onReleased: function(mouse) {
                var delta = mouse.x - startX
                if (delta < -40 && calendarClockPanel.currentPage === 0) {
                    calendarClockPanel.currentPage = 1
                } else if (delta > 40 && calendarClockPanel.currentPage === 1) {
                    calendarClockPanel.currentPage = 0
                }
            }
        }

        Rectangle {
            anchors { right: parent.right; top: parent.top; margins: 8 }
            width: 22
            height: 22
            radius: 11
            color: "#25ffffff"
            border { width: 1; color: Theme.border }
            z: 20

            Text {
                anchors.centerIn: parent
                text: calendarClockPanel.currentPage === 0 ? "→" : "←"
                color: "#dddddd"
                font.pixelSize: 12
                font.bold: true
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    calendarClockPanel.currentPage = calendarClockPanel.currentPage === 0 ? 1 : 0
                }
            }
        }
    }
}
