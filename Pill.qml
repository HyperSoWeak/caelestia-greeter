import QtQuick

Rectangle {
    id: root

    required property var colours
    property string icon
    property string label

    signal clicked

    width: row.implicitWidth + 32
    height: 44
    radius: 22
    color: area.containsMouse ? colours.cSurfaceHigh : Qt.alpha(colours.cSurface, 0.85)

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 8

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            color: root.colours.cOnSurface
            font.family: "Material Symbols Outlined"
            font.pixelSize: 22
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.label !== ""
            text: root.label
            color: root.colours.cOnSurface
            font.family: "Rubik"
            font.pixelSize: 15
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
