//@ pragma UseQApplication
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Greetd
import QtQuick

ShellRoot {
    id: root

    // Without a greetd socket we run in test mode: password "test" succeeds, Esc quits.
    readonly property bool testMode: !Greetd.available

    property var config: ({})
    property var colours: ({})

    function colour(name: string, fallback: string): color {
        return colours[name] ? `#${colours[name]}` : fallback;
    }

    FileView {
        path: Qt.resolvedUrl("config.json")
        onLoaded: root.config = JSON.parse(text())
    }

    FileView {
        path: Qt.resolvedUrl("scheme.json")
        onLoaded: root.colours = JSON.parse(text()).colours ?? {}
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win

            required property ShellScreen modelData
            readonly property bool primary: modelData === Quickshell.screens[0]

            screen: modelData
            color: "black"
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "greeter"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: primary ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            Greeter {
                anchors.fill: parent
                shell: root
                showForm: win.primary
            }
        }
    }
}
