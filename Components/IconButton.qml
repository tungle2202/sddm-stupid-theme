import QtQuick

Item {
    id: root

    property url source: ""
    property int iconSize: 14
    property real normalOpacity: 0.56
    property real hoverOpacity: 0.94
    property string tooltipText: ""

    signal clicked()

    width: 26
    height: 26

    Rectangle {
        anchors.fill: parent
        radius: 7
        color: mouseArea.containsMouse ? "#1affffff" : "transparent"

        Behavior on color {
            ColorAnimation { duration: 150 }
        }
    }

    Image {
        anchors.centerIn: parent
        width: root.iconSize
        height: root.iconSize
        source: root.source
        sourceSize: Qt.size(root.iconSize * 2, root.iconSize * 2)
        fillMode: Image.PreserveAspectFit
        smooth: true
        opacity: mouseArea.containsMouse ? root.hoverOpacity : root.normalOpacity
        scale: mouseArea.pressed ? 0.9 : 1.0

        Behavior on opacity {
            NumberAnimation { duration: 150 }
        }
        Behavior on scale {
            NumberAnimation { duration: 100 }
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
