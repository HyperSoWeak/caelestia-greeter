import Quickshell
import Quickshell.Io
import Quickshell.Services.Greetd
import QtQuick
import QtQuick.Effects

Item {
    id: root

    required property var shell
    property bool showForm: true

    readonly property color cBackground: shell.colour("background", "#0a0f0f")
    readonly property color cSurface: shell.colour("surfaceContainer", "#131b1a")
    readonly property color cSurfaceHigh: shell.colour("surfaceContainerHighest", "#1d2827")
    readonly property color cOnSurface: shell.colour("onSurface", "#dce8e6")
    readonly property color cOnSurfaceVariant: shell.colour("onSurfaceVariant", "#a2adac")
    readonly property color cPrimary: shell.colour("primary", "#9bd0cc")
    readonly property color cOnPrimary: shell.colour("onPrimary", "#0d4845")
    readonly property color cError: shell.colour("error", "#fa746f")

    readonly property var sessions: shell.config.sessions ?? [{ name: "Hyprland", command: ["start-hyprland"] }]
    property int sessionIndex: 0
    property bool busy: false
    property bool responded: false
    property string message: ""

    function login(): void {
        if (busy || password.text === "")
            return;
        message = "";
        busy = true;
        responded = false;

        if (shell.testMode) {
            testTimer.restart();
            return;
        }
        Greetd.createSession(username.text);
    }

    function fail(msg: string): void {
        message = msg;
        busy = false;
        password.text = "";
        password.forceActiveFocus();
        shake.restart();
    }

    function power(action: string): void {
        if (shell.testMode) {
            message = `Test mode: ${action} skipped`;
            return;
        }
        powerProc.command = ["systemctl", action];
        powerProc.running = true;
    }

    Keys.onEscapePressed: if (shell.testMode) Qt.quit()

    Connections {
        target: Greetd
        enabled: root.showForm

        function onAuthMessage(message: string, error: bool, responseRequired: bool, echoResponse: bool): void {
            if (responseRequired && !root.responded) {
                root.responded = true;
                Greetd.respond(password.text);
            } else if (responseRequired) {
                // A second prompt (e.g. OTP) is not supported here.
                Greetd.cancelSession();
                root.fail(message);
            } else if (error) {
                root.message = message;
            }
        }

        function onAuthFailure(message: string): void {
            Greetd.cancelSession();
            root.fail("Incorrect password");
        }

        function onReadyToLaunch(): void {
            Greetd.launch(root.sessions[root.sessionIndex].command, [], true);
        }

        function onError(error: string): void {
            Greetd.cancelSession();
            root.fail(error);
        }
    }

    Timer {
        id: testTimer
        interval: 600
        onTriggered: password.text === "test" ? Qt.quit() : root.fail("Incorrect password (test mode password: test)")
    }

    Process {
        id: powerProc
    }

    // Background
    Rectangle {
        anchors.fill: parent
        color: root.cBackground
    }

    Image {
        id: wallpaper
        anchors.fill: parent
        source: root.shell.config.wallpaper ? Qt.resolvedUrl(root.shell.config.wallpaper) : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        visible: false
    }

    MultiEffect {
        anchors.fill: parent
        source: wallpaper
        blurEnabled: root.showForm
        blur: 1
        blurMax: 64
        brightness: root.showForm ? -0.15 : 0
    }

    // Clock
    Column {
        visible: root.showForm
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: card.top
        anchors.bottomMargin: 48
        spacing: 4

        Text {
            id: clock
            anchors.horizontalCenter: parent.horizontalCenter
            color: root.cOnSurface
            font.family: "Rubik"
            font.pixelSize: 96
            font.weight: Font.Medium
        }

        Text {
            id: date
            anchors.horizontalCenter: parent.horizontalCenter
            color: root.cOnSurfaceVariant
            font.family: "Rubik"
            font.pixelSize: 22
        }

        Timer {
            interval: 1000
            running: true
            repeat: true
            triggeredOnStart: true
            onTriggered: {
                const now = new Date();
                clock.text = Qt.formatTime(now, "HH:mm");
                date.text = now.toLocaleDateString(Qt.locale("en_US"), "dddd, MMMM d");
            }
        }
    }

    // Login card
    Rectangle {
        id: card

        visible: root.showForm
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 60
        width: 360
        height: form.implicitHeight + 48
        radius: 28
        color: Qt.alpha(root.cSurface, 0.85)

        SequentialAnimation {
            id: shake
            loops: 2
            NumberAnimation { target: card; property: "anchors.horizontalCenterOffset"; to: 12; duration: 50 }
            NumberAnimation { target: card; property: "anchors.horizontalCenterOffset"; to: -12; duration: 50 }
            NumberAnimation { target: card; property: "anchors.horizontalCenterOffset"; to: 0; duration: 50 }
        }

        Column {
            id: form

            anchors.centerIn: parent
            width: parent.width - 48
            spacing: 14

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 72
                height: 72
                radius: 36
                color: root.cPrimary

                Text {
                    anchors.centerIn: parent
                    text: username.text.charAt(0).toUpperCase()
                    color: root.cOnPrimary
                    font.family: "Rubik"
                    font.pixelSize: 32
                    font.weight: Font.Medium
                }
            }

            Field {
                id: username
                width: parent.width
                icon: "person"
                placeholder: "Username"
                text: root.shell.config.defaultUser ?? ""
                colours: root
                onAccepted: password.forceActiveFocus()
            }

            Field {
                id: password
                width: parent.width
                icon: "lock"
                placeholder: root.shell.testMode ? "Password (test mode: test)" : "Password"
                secret: true
                enabled: !root.busy
                colours: root
                focus: true
                onAccepted: root.login()
                Component.onCompleted: forceActiveFocus()
            }

            Text {
                width: parent.width
                visible: root.message !== ""
                text: root.message
                color: root.cError
                wrapMode: Text.Wrap
                horizontalAlignment: Text.AlignHCenter
                font.family: "Rubik"
                font.pixelSize: 14
            }

            Rectangle {
                width: parent.width
                height: 48
                radius: 24
                color: loginArea.containsMouse ? Qt.lighter(root.cPrimary, 1.1) : root.cPrimary
                opacity: root.busy ? 0.6 : 1

                Text {
                    anchors.centerIn: parent
                    text: root.busy ? "Signing in…" : "Sign in"
                    color: root.cOnPrimary
                    font.family: "Rubik"
                    font.pixelSize: 16
                    font.weight: Font.Medium
                }

                MouseArea {
                    id: loginArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.login()
                }
            }
        }
    }

    // Bottom bar: session picker and power buttons
    Row {
        visible: root.showForm
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottomMargin: 32
        spacing: 12

        Pill {
            colours: root
            icon: "desktop_windows"
            label: root.sessions[root.sessionIndex]?.name ?? ""
            onClicked: root.sessionIndex = (root.sessionIndex + 1) % root.sessions.length
        }

        Pill {
            colours: root
            icon: "restart_alt"
            onClicked: root.power("reboot")
        }

        Pill {
            colours: root
            icon: "power_settings_new"
            onClicked: root.power("poweroff")
        }
    }

    Text {
        visible: root.showForm && root.shell.testMode
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: 24
        text: "Test mode (no greetd connection) — press Esc to exit"
        color: root.cOnSurfaceVariant
        font.family: "Rubik"
        font.pixelSize: 14
    }
}
