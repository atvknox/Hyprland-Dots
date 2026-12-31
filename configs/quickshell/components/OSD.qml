import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Services.Pipewire
import "../theme"

PanelWindow {
    id: root

    // ─── Window setup ──────────────────────────────────────────────
    WlrLayershell.layer: WlrLayer.Overlay
    exclusiveZone: 0

    anchors {
        right: true
        top: true
        bottom: true
    }

    implicitWidth: 90
    color: "transparent"

    // ─── State ────────────────────────────────────────────────────
    property bool osdShown: false
    property real brightness: 0.5
    property real volume: 0.5
    property bool muted: false

    // Layout constants for the panel (tweak these to change the look)
    readonly property int panelWidth: 64
    readonly property int panelHeight: 260
    readonly property int panelRadius: 16
    readonly property int sectionRadius: 10

    // ─── Show / hide logic ──────────────────────────────────────
    function show() {
        osdShown = true
        hideTimer.restart()
    }

    function scheduleHide() {
        hideTimer.restart()
    }

    Timer {
        id: hideTimer
        interval: 1200
        onTriggered: {
            if (!edgeZone.containsMouse &&
                !brightnessArea.containsMouse &&
                !volumeArea.containsMouse) {
                root.osdShown = false
            }
        }
    }

    // ─── Brightness ──────────────────────────────────────────────
    Process {
        id: brightnessProbe
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.trim().split(",")
                if (parts.length >= 5) {
                    const cur = parseFloat(parts[2])
                    const max = parseFloat(parts[4])
                    if (max > 0) {
                        const newVal = Math.max(0, Math.min(1, cur / max))
                        if (Math.round(newVal * 100) !== Math.round(root.brightness * 100)) {
                            root.brightness = newVal
                            root.show()
                        }
                    }
                }
            }
        }
    }

    function refreshBrightness() {
        if (!brightnessProbe.running)
            brightnessProbe.running = true
    }

    function setBrightness(val) {
        val = Math.max(0, Math.min(1, val))
        root.brightness = val
        Quickshell.execDetached(["brightnessctl", "set", Math.round(val * 100) + "%"])
        show()
    }

    function changeBrightness(delta) {
        setBrightness(root.brightness + delta)
    }

    // ─── Volume ──────────────────────────────────────────────────
    PwObjectTracker {
        objects: [ Pipewire.defaultAudioSink ]
    }

    function refreshVolume() {
        if (Pipewire.defaultAudioSink) {
            root.volume = Pipewire.defaultAudioSink.audio.volume
            root.muted = Pipewire.defaultAudioSink.audio.muted
        }
    }

    function setVolume(val) {
        val = Math.max(0, Math.min(1, val))
        root.volume = val

        Quickshell.execDetached([
            "wpctl", "set-volume",
            "@DEFAULT_AUDIO_SINK@",
            Math.round(val * 100) + "%"
        ])

        show()
    }

    function changeVolume(delta) {
        setVolume(root.volume + delta)
    }

    function toggleMute() {
        Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"])
        show()
    }

    // ─── Pipewire event listeners (catches wpctl/pavucontrol/etc changes) ──
    Connections {
        target: Pipewire.defaultAudioSink ? Pipewire.defaultAudioSink.audio : null
        function onVolumeChanged() {
            const newPct = Math.round(Pipewire.defaultAudioSink.audio.volume * 100)
            const oldPct = Math.round(root.volume * 100)
            refreshVolume()
            if (newPct !== oldPct) root.show()
        }
        function onMutedChanged() {
            refreshVolume()
            root.show()
        }
    }

    // ─── Keyboard IPC (for your keybinds) ──────────────────────
    IpcHandler {
        target: "osd"

        // Keyboard brightness keys already change the hardware
        // through Brightness.sh. These functions ONLY refresh the OSD.
        function brightnessUp() {
            refreshBrightness()
            root.show()
        }

        function brightnessDown() {
            refreshBrightness()
            root.show()
        }

        // Volume is controlled by the OSD itself.
        function volumeUp() {
            changeVolume(0.05)
        }

        function volumeDown() {
            changeVolume(-0.05)
        }

        function volumeMuteToggle() {
            toggleMute()
        }
    }

    // ─── Periodic refresh (catches external brightness changes) ────
    Timer {
        id: pollTimer
        interval: 600
        repeat: true
        running: true
        onTriggered: refreshBrightness()
    }

    // ─── Startup ──────────────────────────────────────────────────
    Component.onCompleted: {
        refreshBrightness()
        refreshVolume()
    }

    // ─── Hover edge zone (right side) ──────────────────────────
    MouseArea {
        id: edgeZone
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: 16
        height: 300
        hoverEnabled: true

        onEntered: root.show()
        onExited: root.scheduleHide()
    }

    // ─── OSD content ──────────────────────────────────────────────
    Item {
        id: content
        width: root.panelWidth
        height: root.panelHeight
        anchors.verticalCenter: parent.verticalCenter

        x: root.osdShown ? (parent.width - width) : parent.width
        Behavior on x {
            NumberAnimation { duration: 280; easing.type: Easing.OutCubic }
        }

        Rectangle {
            id: panel
            anchors.fill: parent
            radius: root.panelRadius
            color: Theme.bg ?? "#181818"
            border { width: 1; color: Theme.border ?? "#45475a" }

            Column {
                anchors.fill: parent
                anchors.margins: 10
                spacing: 8

                // ── Brightness section ─────────────────────────
                // The whole rectangle IS the slider now: the fill spans
                // the entire plane you see, and clicks map straight
                // across that same plane (0 at top = 1.0, bottom = 0.0)
                // - no separate narrow "track" widget with dead space
                // around it.
                Rectangle {
                    id: brightnessSection
                    width: parent.width
                    // parent.height here is already margin-adjusted (Column
                    // has anchors.margins: 10), so only subtract the two
                    // gaps this row structure actually has: spacing appears
                    // twice (section->divider, divider->section) plus the
                    // divider's own 1px height.
                    height: (parent.height - parent.spacing * 2 - 1) / 2
                    radius: root.sectionRadius
                    color: "#3a3a3a"
                    clip: true

                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: parent.height * root.brightness
                        // Only round the bottom corners (to match the
                        // container). Rounding all four made the top edge
                        // curve too - since this rect's height changes with
                        // the value, that showed up as a floating rounded
                        // blob instead of a flat-topped fill bar.
                        topLeftRadius: 0
                        topRightRadius: 0
                        bottomLeftRadius: root.sectionRadius
                        bottomRightRadius: root.sectionRadius
                        color: Theme.accent ?? "#ffffff"
                        Behavior on height { NumberAnimation { duration: 120 } }
                    }

                    Text {
                        anchors.top: parent.top
                        anchors.topMargin: 8
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "󰃠"
                        color: Theme.textPrimary ?? "#cdd6f4"
                        font.pixelSize: 14
                        z: 10
                    }

                    MouseArea {
                        id: brightnessArea
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: { refreshBrightness(); root.show() }
                        onExited: root.scheduleHide()

                        onWheel: (wheel) => {
                            changeBrightness(wheel.angleDelta.y > 0 ? 0.05 : -0.05)
                        }

                        onPressed: (mouse) => {
                            setBrightness(1 - mouse.y / height)
                        }

                        onPositionChanged: (mouse) => {
                            if (pressed) setBrightness(1 - mouse.y / height)
                        }
                    }
                }

                // ── Divider ─────────────────────────────────────
                Rectangle {
                    width: parent.width
                    height: 1
                    color: Theme.border ?? "#45475a"
                }

                // ── Volume section ──────────────────────────────
                Rectangle {
                    id: volumeSection
                    width: parent.width
                    height: (parent.height - parent.spacing * 2 - 1) / 2
                    radius: root.sectionRadius
                    color: "#3a3a3a"
                    clip: true

                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: parent.height * root.volume
                        topLeftRadius: 0
                        topRightRadius: 0
                        bottomLeftRadius: root.sectionRadius
                        bottomRightRadius: root.sectionRadius
                        color: root.muted ? "#f38ba8" : (Theme.accent ?? "#ffffff")
                        Behavior on height { NumberAnimation { duration: 120 } }
                    }

                    Text {
                        anchors.top: parent.top
                        anchors.topMargin: 8
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.muted ? "󰝟" : "󰕾"
                        color: root.muted ? "#f38ba8" : (Theme.textPrimary ?? "#cdd6f4")
                        font.pixelSize: 14
                        z: 10
                    }

                    MouseArea {
                        id: volumeArea
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: { refreshVolume(); root.show() }
                        onExited: root.scheduleHide()

                        onWheel: (wheel) => {
                            changeVolume(wheel.angleDelta.y > 0 ? 0.05 : -0.05)
                        }

                        onPressed: (mouse) => {
                            setVolume(1 - mouse.y / height)
                        }

                        onPositionChanged: (mouse) => {
                            if (pressed) setVolume(1 - mouse.y / height)
                        }

                        onDoubleClicked: root.toggleMute()
                    }
                }
            }
        }
    }
}
