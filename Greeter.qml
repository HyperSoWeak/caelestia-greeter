import Quickshell
import Quickshell.Io
import Quickshell.Services.Greetd
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import M3Shapes

// Mirrors the caelestia lock screen: blurred wallpaper, one translucent surface card,
// split primary/secondary clock, ClamShell avatar and a pill password field.
Item {
    id: root

    required property var shell
    property bool showForm: true

    readonly property color cSurface: shell.colour("surface", "#0a0f0f")
    readonly property color cSurfaceContainer: shell.colour("surfaceContainer", "#131b1a")
    readonly property color cSurfaceContainerHigh: shell.colour("surfaceContainerHigh", "#192120")
    readonly property color cSurfaceContainerHighest: shell.colour("surfaceContainerHighest", "#1d2827")
    readonly property color cOnSurface: shell.colour("onSurface", "#dce8e6")
    readonly property color cOnSurfaceVariant: shell.colour("onSurfaceVariant", "#a2adac")
    readonly property color cPrimary: shell.colour("primary", "#9bd0cc")
    readonly property color cOnPrimary: shell.colour("onPrimary", "#0d4845")
    readonly property color cSecondary: shell.colour("secondary", "#b0ccc9")
    readonly property color cError: shell.colour("error", "#fa746f")

    // Same sizing rule as the lock: designed for 1440px tall screens, scaled down below that.
    readonly property real s: Math.min(1, height / 1440)
    readonly property int centerWidth: 600 * s

    readonly property string font: "Rubik"
    readonly property string iconFont: "Material Symbols Rounded"

    readonly property var sessions: shell.config.sessions ?? [{ name: "Hyprland", command: ["start-hyprland"] }]
    property int sessionIndex: 0
    property bool busy: false
    property bool responded: false
    property string message: ""

    function login(): void {
        if (busy || password.text === "")
            return;
        if (username.text.trim() === "") {
            fail("Enter a username");
            username.forceActiveFocus();
            return;
        }
        message = "";
        busy = true;
        responded = false;

        if (shell.testMode) {
            testTimer.restart();
            return;
        }
        Greetd.createSession(username.text.trim());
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

    Shortcut {
        sequence: "Escape"
        enabled: root.shell.testMode
        onActivated: Qt.quit()
    }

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
        color: root.cSurface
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
        autoPaddingEnabled: false
        blurEnabled: true
        blur: 0.6
        blurMax: 64
        brightness: -0.12
    }

    // Card
    Rectangle {
        id: card

        visible: root.showForm
        anchors.centerIn: parent
        implicitWidth: root.centerWidth + 64 * root.s
        implicitHeight: content.implicitHeight + 96 * root.s
        radius: 42
        color: Qt.alpha(root.cSurface, 0.85)

        opacity: 0
        scale: 0.92
        Component.onCompleted: {
            opacity = 1;
            scale = 1;
        }

        Behavior on opacity {
            NumberAnimation { duration: 400; easing.type: Easing.OutCubic }
        }
        Behavior on scale {
            NumberAnimation { duration: 500; easing.type: Easing.OutBack; easing.overshoot: 1.2 }
        }

        SequentialAnimation {
            id: shake
            loops: 2
            NumberAnimation { target: card; property: "anchors.horizontalCenterOffset"; to: 10; duration: 50 }
            NumberAnimation { target: card; property: "anchors.horizontalCenterOffset"; to: -10; duration: 50 }
            NumberAnimation { target: card; property: "anchors.horizontalCenterOffset"; to: 0; duration: 50 }
        }

        ColumnLayout {
            id: content

            anchors.centerIn: parent
            width: root.centerWidth
            spacing: 20 * root.s

            // Clock
            Row {
                id: clock

                property date now: new Date()

                Layout.alignment: Qt.AlignHCenter
                spacing: 8

                Timer {
                    interval: 1000
                    running: true
                    repeat: true
                    onTriggered: clock.now = new Date()
                }

                Text {
                    text: Qt.formatTime(clock.now, "HH")
                    color: root.cPrimary
                    font.family: root.font
                    font.pixelSize: 168 * root.s
                    font.weight: Font.Medium
                }

                Text {
                    text: Qt.formatTime(clock.now, "mm")
                    color: root.cSecondary
                    font.family: root.font
                    font.pixelSize: 168 * root.s
                    font.weight: Font.Medium
                }
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: -20 * root.s
                text: clock.now.toLocaleDateString(Qt.locale("en_US"), "dddd • d MMM").toUpperCase()
                color: root.cOnSurface
                font.family: root.font
                font.pixelSize: 16
                font.weight: Font.DemiBold
                font.letterSpacing: 0.5
            }

            // Avatar
            Item {
                id: avatar

                readonly property int size: root.centerWidth * 0.3

                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 20 * root.s
                implicitWidth: size
                implicitHeight: size

                MaterialShape {
                    anchors.centerIn: parent
                    implicitSize: avatar.size
                    shape: MaterialShape.ClamShell
                    color: root.cSurfaceContainerHighest
                }

                Text {
                    anchors.centerIn: parent
                    visible: face.status !== Image.Ready
                    text: "person"
                    color: root.cOnSurfaceVariant
                    font.family: root.iconFont
                    font.pixelSize: avatar.size / 3
                }

                Image {
                    id: face
                    anchors.fill: parent
                    source: root.shell.config.face ? Qt.resolvedUrl(root.shell.config.face) : ""
                    sourceSize: Qt.size(avatar.size * 2, avatar.size * 2)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    visible: false
                }

                MaterialShape {
                    id: faceMask
                    anchors.centerIn: parent
                    implicitSize: avatar.size
                    shape: MaterialShape.ClamShell
                    color: "white"
                    layer.enabled: true
                    visible: false
                }

                MultiEffect {
                    anchors.fill: parent
                    visible: face.status === Image.Ready
                    source: face
                    maskEnabled: true
                    maskSource: faceMask
                    maskThresholdMin: 0.5
                    maskSpreadAtMin: 1
                }
            }

            // Username, editable in place
            TextInput {
                id: username

                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 4 * root.s
                text: root.shell.config.defaultUser ?? ""
                color: activeFocus ? root.cPrimary : root.cOnSurface
                selectionColor: root.cPrimary
                selectedTextColor: root.cOnPrimary
                horizontalAlignment: TextInput.AlignHCenter
                font.family: root.font
                font.pixelSize: 20
                font.weight: Font.Medium
                KeyNavigation.tab: password
                onAccepted: password.forceActiveFocus()

                // Hint that the name is editable
                HoverHandler {
                    cursorShape: Qt.IBeamCursor
                }

                Behavior on color {
                    ColorAnimation { duration: 200 }
                }
            }

            // Password pill
            Rectangle {
                id: field

                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 4 * root.s
                implicitWidth: root.centerWidth * 0.8
                implicitHeight: 52
                radius: height / 2
                color: root.cSurfaceContainer

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.IBeamCursor
                    onClicked: password.forceActiveFocus()
                }

                Text {
                    id: lockIcon

                    anchors.left: parent.left
                    anchors.leftMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.busy ? "progress_activity" : "lock"
                    color: root.message !== "" && !root.busy ? root.cError : root.cOnSurfaceVariant
                    font.family: root.iconFont
                    font.pixelSize: 22

                    RotationAnimator on rotation {
                        running: root.busy
                        loops: Animation.Infinite
                        from: 0
                        to: 360
                        duration: 900
                        onStopped: lockIcon.rotation = 0
                    }
                }

                TextInput {
                    id: password

                    anchors.left: lockIcon.right
                    anchors.right: enter.left
                    anchors.leftMargin: 12
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    color: root.cOnSurface
                    selectionColor: root.cPrimary
                    font.family: root.font
                    font.pixelSize: 16
                    font.letterSpacing: text ? 2 : 0
                    echoMode: TextInput.Password
                    passwordCharacter: "●"
                    enabled: !root.busy
                    clip: true
                    focus: true
                    KeyNavigation.backtab: username
                    onAccepted: root.login()
                    onTextChanged: if (text) root.message = ""
                    Component.onCompleted: forceActiveFocus()

                    Text {
                        anchors.fill: parent
                        verticalAlignment: Text.AlignVCenter
                        visible: !password.text
                        text: root.shell.testMode ? "Enter your password (test)" : "Enter your password"
                        color: root.cOnSurfaceVariant
                        font.family: root.font
                        font.pixelSize: 16
                    }
                }

                Item {
                    id: enter

                    anchors.right: parent.right
                    anchors.rightMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    width: 40
                    height: 40

                    MaterialShape {
                        anchors.fill: parent
                        rotation: 90
                        shape: password.text ? MaterialShape.Arrow : MaterialShape.Circle
                        color: password.text ? root.cPrimary : root.cSurfaceContainerHigh
                        scale: !password.text ? 1 : enterArea.pressed ? 0.75 : enterArea.containsMouse ? 0.95 : 0.85

                        Behavior on color {
                            ColorAnimation { duration: 200 }
                        }
                        Behavior on scale {
                            NumberAnimation { duration: 250; easing.type: Easing.OutBack }
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: "arrow_forward"
                        color: root.cOnSurfaceVariant
                        font.family: root.iconFont
                        font.pixelSize: 22
                        opacity: password.text ? 0 : 1

                        Behavior on opacity {
                            NumberAnimation { duration: 200 }
                        }
                    }

                    MouseArea {
                        id: enterArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: password.text ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: root.login()
                    }
                }
            }

            // Fixed height so the layout doesn't jump when a message appears
            Text {
                Layout.fillWidth: true
                Layout.preferredHeight: 20
                text: root.message
                color: root.cError
                opacity: root.message ? 1 : 0
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                font.family: root.font
                font.pixelSize: 14

                Behavior on opacity {
                    NumberAnimation { duration: 200 }
                }
            }
        }
    }

    // Session and power
    Row {
        visible: root.showForm
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottomMargin: 28
        spacing: 8

        Pill {
            visible: root.sessions.length > 1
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

    Rectangle {
        visible: root.showForm && root.shell.testMode
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: 24
        implicitWidth: testLabel.implicitWidth + 32
        implicitHeight: testLabel.implicitHeight + 16
        radius: height / 2
        color: Qt.alpha(root.cSurface, 0.85)

        Text {
            id: testLabel
            anchors.centerIn: parent
            text: "Test mode (no greetd connection) — press Esc to exit"
            color: root.cOnSurfaceVariant
            font.family: root.font
            font.pixelSize: 14
        }
    }
}
