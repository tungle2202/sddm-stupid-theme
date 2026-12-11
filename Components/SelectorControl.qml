import QtQuick

FocusScope {
    id: root

    property alias model: listView.model
    property int initialIndex: 0
    property string fontFamily: "Inter"
    readonly property int currentIndex: listView.currentIndex
    readonly property string currentName: listView.currentItem ? listView.currentItem.itemName : ""
    readonly property bool currentNeedsPassword: listView.currentItem ? listView.currentItem.itemNeedsPassword : true

    signal activated()

    width: 248
    height: 38

    function step(delta) {
        if (listView.count <= 0)
            return;
        listView.currentIndex = (listView.currentIndex + delta + listView.count) % listView.count;
    }

    onInitialIndexChanged: {
        if (listView.count > 0) {
            listView.currentIndex = Math.max(0, Math.min(initialIndex, listView.count - 1));
        }
    }

    Keys.onLeftPressed: step(-1)
    Keys.onRightPressed: step(1)

    Rectangle {
        id: pill
        anchors.fill: parent
        radius: 10
        color: root.activeFocus
               ? "#24ffffff"
               : (hoverArea.containsMouse ? "#1fffffff" : "#14ffffff")
        border.width: 1
        border.color: root.activeFocus
                      ? "#57ffffff"
                      : (hoverArea.containsMouse ? "#33ffffff" : "#1cffffff")

        Behavior on color {
            ColorAnimation { duration: 180 }
        }
        Behavior on border.color {
            ColorAnimation { duration: 180 }
        }
    }

    MouseArea {
        id: hoverArea
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.NoButton
    }

    IconButton {
        id: prevButton
        anchors.left: parent.left
        anchors.leftMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        source: Qt.resolvedUrl("../assets/chevron-left.svg")
        onClicked: root.step(-1)
    }

    ListView {
        id: listView
        anchors.left: prevButton.right
        anchors.right: nextButton.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.leftMargin: 4
        anchors.rightMargin: 4
        clip: true
        interactive: false
        orientation: ListView.Horizontal
        snapMode: ListView.SnapOneItem
        highlightRangeMode: ListView.StrictlyEnforceRange
        highlightMoveDuration: 180
        preferredHighlightBegin: 0
        preferredHighlightEnd: width

        onCountChanged: {
            if (count > 0 && (currentIndex < 0 || currentIndex >= count)) {
                currentIndex = Math.max(0, Math.min(root.initialIndex, count - 1));
            }
        }

        Component.onCompleted: {
            if (count > 0) {
                currentIndex = Math.max(0, Math.min(root.initialIndex, count - 1));
            }
        }

        delegate: Item {
            width: listView.width
            height: listView.height

            readonly property string itemName: model.name !== undefined ? model.name : ""
            readonly property bool itemNeedsPassword: model.needsPassword !== undefined ? model.needsPassword : true

            Text {
                anchors.fill: parent
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
                text: parent.itemName
                color: "#ebf2f7fa"
                font.family: root.fontFamily
                font.pixelSize: 13
                font.weight: Font.Normal
            }
        }
    }

    IconButton {
        id: nextButton
        anchors.right: parent.right
        anchors.rightMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        source: Qt.resolvedUrl("../assets/chevron-right.svg")
        onClicked: root.step(1)
    }
}
