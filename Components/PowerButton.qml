import QtQuick

FocusScope {
    id: root

    property url source: ""
    property string label: ""
    property string fontFamily: "Inter"
    property bool danger: false

    signal clicked()

    implicitWidth: contentRow.implicitWidth + 24
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight

    readonly property bool isHighlighted: mouseArea.containsMouse || root.activeFocus

    Keys.onReturnPressed: root.clicked()
    Keys.onEnterPressed: root.clicked()
    Keys.onSpacePressed: root.clicked()

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: root.isHighlighted
               ? (root.danger ? "#29eb6969" : "#1fffffff")
               : "#0fffffff"
        border.width: 1
        border.color: root.isHighlighted
                      ? (root.danger ? "#57f08282" : "#33ffffff")
                      : "#17ffffff"
        scale: mouseArea.pressed ? 0.96 : 1.0

        Behavior on color {
            ColorAnimation { duration: 160 }
        }
        Behavior on border.color {
            ColorAnimation { duration: 160 }
        }
        Behavior on scale {
            NumberAnimation { duration: 100 }
        }

        Row {
            id: contentRow
            anchors.centerIn: parent
            spacing: 6

            Image {
                anchors.verticalCenter: parent.verticalCenter
                width: 14
                height: 14
                source: root.source
                sourceSize: Qt.size(28, 28)
                fillMode: Image.PreserveAspectFit
                smooth: true
                opacity: root.isHighlighted ? 0.96 : 0.68

                Behavior on opacity {
                    NumberAnimation { duration: 160 }
                }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.label
                font.family: root.fontFamily
                font.pixelSize: 12
                font.weight: Font.Normal
                color: root.isHighlighted
                       ? (root.danger ? "#f5ffe0e0" : "#ebf2f7fa")
                       : "#ade2eef5"

                Behavior on color {
                    ColorAnimation { duration: 160 }
                }
            }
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
