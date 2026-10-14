import QtQuick

Rectangle {
    id: root

    required property var colours
    property string icon
    property string placeholder
    property bool secret: false
    property alias text: input.text

    signal accepted

    function forceActiveFocus(): void {
        input.forceActiveFocus();
    }

    height: 48
    radius: 24
    color: colours.cSurfaceHigh
    border.width: input.activeFocus ? 2 : 0
    border.color: colours.cPrimary

    Text {
        id: iconText
        anchors.left: parent.left
        anchors.leftMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        text: root.icon
        color: root.colours.cOnSurfaceVariant
        font.family: "Material Symbols Outlined"
        font.pixelSize: 22
    }

    TextInput {
        id: input
        anchors.left: iconText.right
        anchors.right: parent.right
        anchors.leftMargin: 12
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        color: root.colours.cOnSurface
        selectionColor: root.colours.cPrimary
        font.family: "Rubik"
        font.pixelSize: 16
        echoMode: root.secret ? TextInput.Password : TextInput.Normal
        passwordCharacter: "•"
        clip: true
        onAccepted: root.accepted()

        Text {
            anchors.fill: parent
            verticalAlignment: Text.AlignVCenter
            visible: input.text === ""
            text: root.placeholder
            color: root.colours.cOnSurfaceVariant
            font: input.font
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.IBeamCursor
        onClicked: input.forceActiveFocus()
    }
}
