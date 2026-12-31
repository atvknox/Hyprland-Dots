// ~/.config/quickshell/components/LoginCard.qml
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import "../theme"

Rectangle {
    id: root
    signal unlocked()

    readonly property string username: Quickshell.env("USER") || Quickshell.env("LOGNAME") || "user"

    property string realName: ""
    property string hostname: ""
    property string pendingPassword: ""
    property bool authInProgress: false

    Process {
        id: getentProc
        command: ["getent", "passwd", root.username]
        running: root.username !== "user"
        stdout: StdioCollector {
            onStreamFinished: {
                let parts = text.trim().split(":")
                if (parts.length >= 5 && parts[4].length > 0) {
                    root.realName = parts[4].split(",")[0]
                }
            }
        }
    }

    Process {
        id: hostProc
        command: ["cat", "/etc/hostname"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: root.hostname = text.trim()
        }
    }

    // Safety timeout — reset auth state if PAM process hangs
    Timer {
        id: authTimeout
        interval: 15000
        running: root.authInProgress
        onTriggered: {
            root.authInProgress = false
            root.pendingPassword = ""
            errorText.text = "Authentication timed out"
            errorText.visible = true
        }
    }

    PamContext {
        id: pam
        config: "login"

        onPamMessage: {
            if (message === "" || message.trim() === "") return;
            if (pam.responseRequired) return;
            errorText.text = message;
            errorText.visible = true;
        }

        onResponseRequiredChanged: {
            if (responseRequired && root.pendingPassword !== "") {
                pam.respond(root.pendingPassword);
                root.pendingPassword = "";
            }
        }

        onCompleted: (result) => {
            root.authInProgress = false;
            if (result === PamResult.Success) {
                root.unlocked();
            } else {
                errorText.text = "Authentication failed";
                errorText.visible = true;
                passwordInput.text = "";
                root.pendingPassword = "";
            }
        }
    }

    function attemptLogin() {
        let pw = passwordInput.text;
        if (pw === "" || root.authInProgress) return;

        errorText.visible = false;
        root.authInProgress = true;

        if (pam.responseRequired) {
            pam.respond(pw);
        } else {
            root.pendingPassword = pw;
            pam.start();
        }
    }

    // ========================================================
    // System actions
    // Session is already locked by WlSessionLock, so no need
    // to chain loginctl. Just fire the action directly.
    // ========================================================
    Process { id: suspendProc;  command: ["systemctl", "suspend"] }
    Process { id: rebootProc;   command: ["systemctl", "reboot"] }
    Process { id: poweroffProc; command: ["systemctl", "poweroff"] }

    color: Theme.transparentBlack
    radius: Theme.radiusCard
    border.color: Theme.white
    border.width: 1

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 30
        spacing: 20

        RowLayout {
            Layout.fillWidth: true
            Text {
                text: "[ AUTHENTICATION ]"
                color: Theme.white
                font.family: Theme.fontFamily
                font.pixelSize: 12
            }
            Item { Layout.fillWidth: true }
            Rectangle {
                color: "transparent"
                border.color: Theme.white
                border.width: 1
                radius: 12
                width: 60; height: 20
                Text {
                    anchors.centerIn: parent
                    text: root.authInProgress ? "..." : "LOCKED"
                    color: Theme.white
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                }
            }
        }

        Item {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 20
            Layout.bottomMargin: 10
            width: 100; height: 100

            Rectangle {
                anchors.fill: parent
                radius: width / 2
                color: "transparent"
                border.color: Theme.white
                border.width: 2
            }
            Rectangle {
                anchors.centerIn: parent
                width: 80; height: 80
                radius: width / 2
                color: Theme.black
                border.color: Theme.white
                border.width: 1
                Text {
                    anchors.centerIn: parent
                    text: (root.realName || root.username || "?").charAt(0).toUpperCase()
                    color: Theme.white
                    font.family: Theme.fontFamily
                    font.pixelSize: 32
                }
            }
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: root.realName !== "" ? root.realName : root.username
            color: Theme.white
            font.family: Theme.fontFamily
            font.pixelSize: 24
            font.weight: Font.Medium
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: root.username + "@" + (root.hostname || "host") + " ~ ] login --session hyprland"
            color: Theme.white
            font.family: Theme.fontFamily
            font.pixelSize: 11
            opacity: 0.6
        }

        Rectangle {
            id: inputBox
            Layout.fillWidth: true
            Layout.topMargin: 20
            height: 50
            radius: Theme.radiusCard
            color: Theme.black
            border.color: passwordInput.activeFocus ? Theme.white : Qt.rgba(1, 1, 1, 0.3)
            border.width: 1
            clip: true

            RowLayout {
                anchors.fill: parent
                anchors.margins: 10
                anchors.leftMargin: 18
                spacing: 10

                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    TextInput {
                        id: passwordInput
                        anchors.fill: parent
                        anchors.rightMargin: 4
                        clip: true
                        echoMode: TextInput.Password
                        color: Theme.white
                        font.family: Theme.fontFamily
                        font.pixelSize: 14
                        font.letterSpacing: 4
                        focus: true
                        enabled: !root.authInProgress
                        verticalAlignment: TextInput.AlignVCenter
                        selectByMouse: false
                        onAccepted: root.attemptLogin()

                        // Polls until compositor grants input focus on screen lock
                        Timer {
                            id: focusRetryTimer
                            interval: 50
                            repeat: true
                            running: true
                            property int attempts: 0
                            onTriggered: {
                                attempts++
                                if (passwordInput.activeFocus) {
                                    stop()
                                } else {
                                    passwordInput.forceActiveFocus()
                                    if (attempts > 30) stop()
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.alignment: Qt.AlignVCenter
                    width: 30; height: 30
                    radius: 6
                    color: Theme.white
                    Text {
                        anchors.centerIn: parent
                        text: "→"
                        color: Theme.black
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.attemptLogin()
                    }
                }
            }
        }

        Text {
            id: errorText
            Layout.alignment: Qt.AlignHCenter
            color: Theme.white
            font.family: Theme.fontFamily
            font.pixelSize: 12
            visible: false
            opacity: 0.8
        }

        Item { Layout.fillHeight: true }

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Rectangle {
                Layout.fillWidth: true
                height: 40
                radius: 20
                color: "transparent"
                border.color: Theme.white
                border.width: 1
                Text {
                    anchors.centerIn: parent
                    text: "Hyprland"
                    color: Theme.white
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                }
            }

            Repeater {
                model: [
                    { icon: "⏾", action: "suspend"  },
                    { icon: "↻", action: "reboot"   },
                    { icon: "⏻", action: "poweroff" }
                ]
                delegate: Rectangle {
                    width: 40; height: 40
                    radius: 20
                    color: "transparent"
                    border.color: Theme.white
                    border.width: 1
                    Text {
                        anchors.centerIn: parent
                        text: modelData.icon
                        color: Theme.white
                        font.pixelSize: 16
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            if (modelData.action === "suspend")  suspendProc.running = true
                            if (modelData.action === "reboot")   rebootProc.running = true
                            if (modelData.action === "poweroff") poweroffProc.running = true
                        }
                    }
                }
            }
        }
    }
}
