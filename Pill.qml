import QtQuick

Rectangle {
    id: root

    required property var colours
    property string icon
    property string label

    signal clicked

    width: label ? row.implicitWidth + 32 : height
    height: 44
    radius: height / 2
    color: area.containsMouse ? colours.cSurfaceContainerHigh : Qt.alpha(colours.cSurface, 0.85)

    Behavior on color {
        ColorAnimation { duration: 150 }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 8

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            color: root.colours.cOnSurfaceVariant
            font.family: root.colours.iconFont
            font.pixelSize: 20
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.label !== ""
            text: root.label
            color: root.colours.cOnSurface
            font.family: root.colours.font
            font.pixelSize: 14
            font.weight: Font.Medium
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
