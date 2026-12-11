import QtQuick
import Qt5Compat.GraphicalEffects
import SddmComponents 2.0
import "Components"

Item {
    id: root

    width: 1280
    height: 720

    LayoutMirroring.enabled: Qt.locale().textDirection === Qt.RightToLeft
    LayoutMirroring.childrenInherit: true

    property string statusMessage: ""
    property bool loginFailedState: false
    property date currentTime: new Date()

    readonly property string primaryTextColor: "#ebf2f7fa"
    readonly property string secondaryTextColor: "#ade2eef5"
    readonly property string mutedTextColor: "#75e2eef5"

    TextConstants {
        id: textConstants
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.currentTime = new Date()
    }

    Timer {
        id: clearFailedTimer
        interval: 2200
        onTriggered: {
            root.loginFailedState = false;
            root.statusMessage = "";
        }
    }

    Connections {
        target: sddm

        function onLoginSucceeded() {
            root.loginFailedState = false;
            root.statusMessage = "";
        }

        function onLoginFailed() {
            root.loginFailedState = true;
            root.statusMessage = textConstants.loginFailed;
            passwordInput.text = "";
            passwordInput.forceActiveFocus();
            shakeAnim.restart();
            clearFailedTimer.restart();
        }

        function onInformationMessage(message) {
            root.statusMessage = message;
        }
    }

    function performLogin() {
        var user = userSelector.currentName !== "" ? userSelector.currentName : userModel.lastUser;
        if (userSelector.currentNeedsPassword && passwordInput.text.length === 0) {
            root.loginFailedState = true;
            root.statusMessage = textConstants.emptyPassword;
            shakeAnim.restart();
            clearFailedTimer.restart();
            passwordInput.forceActiveFocus();
            return;
        }
        root.loginFailedState = false;
        root.statusMessage = "";
        sddm.login(user, passwordInput.text, sessionSelector.currentIndex);
    }

    // Fullscreen wallpaper
    Image {
        id: wallpaper
        anchors.fill: parent
        source: config.background ? Qt.resolvedUrl(config.background) : Qt.resolvedUrl("assets/background.png")
        fillMode: Image.PreserveAspectCrop
        smooth: true
        asynchronous: false

        onStatusChanged: {
            if (status === Image.Error && source !== Qt.resolvedUrl("assets/background.png")) {
                source = Qt.resolvedUrl("assets/background.png");
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: passwordInput.forceActiveFocus()
        }
    }

    // Left 50%: Clock & Date
    Item {
        id: leftSection
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: parent.width / 2

        Column {
            anchors.centerIn: parent
            spacing: 8

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatTime(root.currentTime, config.clockFormat || "HH:mm")
                color: root.primaryTextColor
                font.family: config.displayFont || "Oxygen"
                font.pixelSize: 76
                font.weight: Font.Light
                font.letterSpacing: -1.5
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDate(root.currentTime, config.dateFormat || "dddd, MMM d")
                color: root.secondaryTextColor
                font.family: config.displayFont || "Oxygen"
                font.pixelSize: 20
                font.weight: Font.Light
                font.letterSpacing: 0.4
            }
        }
    }

    // Right 50%: Soft frosted glass panel & login controls
    Item {
        id: rightSection
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: parent.width / 2
        clip: true

        ShaderEffectSource {
            id: rightBgSource
            anchors.fill: parent
            sourceItem: wallpaper
            sourceRect: Qt.rect(rightSection.x, rightSection.y, rightSection.width, rightSection.height)
            visible: false
        }

        FastBlur {
            anchors.fill: parent
            source: rightBgSource
            radius: config.panelBlurRadius !== undefined ? Number(config.panelBlurRadius) : 36
            transparentBorder: false
        }

        // Soft translucent overlay matching the HTML/CSS design
        Rectangle {
            anchors.fill: parent
            color: "#3d091824"
        }

        // Subtle left divider line
        Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 1
            color: "#0fffffff"
        }

        // Centered login form (exact vertical alignment with left clock)
        Item {
            id: formContainer
            width: 248
            height: formColumn.implicitHeight
            anchors.centerIn: parent

            Column {
                id: formColumn
                width: parent.width
                spacing: 12

                SelectorControl {
                    id: sessionSelector
                    width: parent.width
                    model: sessionModel
                    fontFamily: config.uiFont || "Inter"
                    initialIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
                    KeyNavigation.tab: userSelector
                    KeyNavigation.backtab: powerOffButton.visible ? powerOffButton : (rebootButton.visible ? rebootButton : passwordInput)
                }

                SelectorControl {
                    id: userSelector
                    width: parent.width
                    model: userModel
                    fontFamily: config.uiFont || "Inter"
                    initialIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
                    KeyNavigation.tab: passwordInput
                    KeyNavigation.backtab: sessionSelector
                }

                // Password pill
                Item {
                    id: passwordWrapper
                    width: parent.width
                    height: 38

                    SequentialAnimation {
                        id: shakeAnim
                        NumberAnimation { target: passwordWrapper; property: "x"; to: -6; duration: 45 }
                        NumberAnimation { target: passwordWrapper; property: "x"; to: 6; duration: 60 }
                        NumberAnimation { target: passwordWrapper; property: "x"; to: -4; duration: 50 }
                        NumberAnimation { target: passwordWrapper; property: "x"; to: 4; duration: 50 }
                        NumberAnimation { target: passwordWrapper; property: "x"; to: 0; duration: 45 }
                    }

                    // Soft focus halo
                    Rectangle {
                        anchors.fill: passwordBox
                        anchors.margins: -2
                        radius: 12
                        color: "transparent"
                        border.width: 2
                        border.color: root.loginFailedState
                                      ? "#33f07878"
                                      : (passwordInput.activeFocus ? "#14ffffff" : "transparent")

                        Behavior on border.color {
                            ColorAnimation { duration: 180 }
                        }
                    }

                    Rectangle {
                        id: passwordBox
                        anchors.fill: parent
                        radius: 10
                        color: passwordInput.activeFocus
                               ? "#24ffffff"
                               : (passwordHover.containsMouse ? "#1fffffff" : "#14ffffff")
                        border.width: 1
                        border.color: root.loginFailedState
                                      ? "#99f07878"
                                      : (passwordInput.activeFocus
                                         ? "#57ffffff"
                                         : (passwordHover.containsMouse ? "#33ffffff" : "#1cffffff"))

                        Behavior on color {
                            ColorAnimation { duration: 180 }
                        }
                        Behavior on border.color {
                            ColorAnimation { duration: 180 }
                        }
                    }

                    MouseArea {
                        id: passwordHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.IBeamCursor
                        onClicked: passwordInput.forceActiveFocus()
                    }

                    TextInput {
                        id: passwordInput
                        anchors.left: parent.left
                        anchors.right: submitButton.left
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        anchors.leftMargin: 12
                        anchors.rightMargin: 6
                        verticalAlignment: TextInput.AlignVCenter
                        echoMode: TextInput.Password
                        passwordCharacter: "•"
                        color: root.primaryTextColor
                        selectionColor: "#4dffffff"
                        selectedTextColor: "#ffffff"
                        font.family: config.uiFont || "Inter"
                        font.pixelSize: 13
                        clip: true
                        focus: true

                        KeyNavigation.tab: rebootButton.visible ? rebootButton : (powerOffButton.visible ? powerOffButton : sessionSelector)
                        KeyNavigation.backtab: userSelector

                        Keys.onReturnPressed: root.performLogin()
                        Keys.onEnterPressed: root.performLogin()

                        onTextChanged: {
                            if (root.loginFailedState) {
                                root.loginFailedState = false;
                                root.statusMessage = "";
                            }
                        }

                        Text {
                            anchors.fill: parent
                            verticalAlignment: Text.AlignVCenter
                            text: textConstants.password
                            color: root.mutedTextColor
                            font: parent.font
                            visible: parent.text.length === 0
                        }
                    }

                    IconButton {
                        id: submitButton
                        anchors.right: parent.right
                        anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        source: Qt.resolvedUrl("assets/arrow-right.svg")
                        onClicked: root.performLogin()
                    }
                }
            }

            // Status / CapsLock message below the centered form (never shifts form center)
            Text {
                anchors.top: formColumn.bottom
                anchors.topMargin: 12
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                font.family: config.uiFont || "Inter"
                font.pixelSize: 12
                color: root.loginFailedState ? "#e6f5a3a3" : "#d9c4e2f2"
                text: root.statusMessage !== ""
                      ? root.statusMessage
                      : (typeof keyboard !== "undefined" && keyboard.capsLock ? textConstants.capslockWarning : "")
                opacity: text !== "" ? 1.0 : 0.0

                Behavior on opacity {
                    NumberAnimation { duration: 180 }
                }
            }
        }

        // Bottom-right power controls
        Row {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 24
            spacing: 8
            visible: config.showPowerButtons !== false && config.showPowerButtons !== "false"

            PowerButton {
                id: rebootButton
                label: "Reboot"
                fontFamily: config.uiFont || "Inter"
                source: Qt.resolvedUrl("assets/reboot.svg")
                onClicked: {
                    if (sddm.canReboot) {
                        sddm.reboot();
                    } else {
                        root.loginFailedState = false;
                        root.statusMessage = "Reboot (preview mode)";
                        clearFailedTimer.restart();
                    }
                }
                KeyNavigation.tab: powerOffButton
                KeyNavigation.backtab: passwordInput
            }

            PowerButton {
                id: powerOffButton
                label: "Power Off"
                fontFamily: config.uiFont || "Inter"
                source: Qt.resolvedUrl("assets/power.svg")
                danger: true
                onClicked: {
                    if (sddm.canPowerOff) {
                        sddm.powerOff();
                    } else {
                        root.loginFailedState = false;
                        root.statusMessage = "Power Off (preview mode)";
                        clearFailedTimer.restart();
                    }
                }
                KeyNavigation.tab: sessionSelector
                KeyNavigation.backtab: rebootButton
            }
        }
    }

    Component.onCompleted: passwordInput.forceActiveFocus()
}
