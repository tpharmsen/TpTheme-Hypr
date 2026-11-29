import QtQuick 2.0

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "black"

    property string fontName: config.fontFamily ? config.fontFamily : "sans-serif"
    property bool failed: false
    property date now: new Date()
    readonly property string userName: users.currentItem ? users.currentItem.uname : userModel.lastUser

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    // Background picture + slight dimming for readability
    Image {
        anchors.fill: parent
        source: config.background
        fillMode: Image.PreserveAspectCrop
    }
    Rectangle {
        anchors.fill: parent
        color: "black"
        opacity: 0.2
    }

    // Hidden list used to read user names from the model
    ListView {
        id: users
        width: 1
        height: 1
        opacity: 0
        model: userModel
        currentIndex: userModel.lastIndex
        highlightMoveDuration: 0
        delegate: Item {
            width: 1
            height: 1
            property string uname: model.name
        }
    }

    // Clock and date
    Column {
        y: parent.height * 0.20
        width: parent.width
        spacing: 6

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: Qt.formatTime(root.now, "HH:mm")
            color: "#d9ffffff"
            font.family: root.fontName
            font.weight: Font.Light
            font.pixelSize: 110
        }
        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: Qt.formatDate(root.now, "dddd, d MMMM")
            color: "#99ffffff"
            font.family: root.fontName
            font.pixelSize: 20
        }
    }

    // User name (click to switch user if you have several)
    Text {
        id: userLabel
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.5 - 20
        text: root.userName
        color: "#b3ffffff"
        font.family: root.fontName
        font.pixelSize: 18

        MouseArea {
            anchors.fill: parent
            onClicked: users.currentIndex = (users.currentIndex + 1) % users.count
        }
    }

    // Password field (plain QtQuick, no Controls dependency)
    Rectangle {
        id: passwordBox
        width: 280
        height: 48
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.5 + 20
        radius: height / 2
        color: "#1fffffff"
        border.width: 1
        border.color: root.failed ? "#cce67878" : "#59ffffff"

        // Placeholder
        Text {
            anchors.centerIn: parent
            visible: password.text.length === 0
            text: "Password"
            color: "#99ffffff"
            font.family: root.fontName
            font.pixelSize: 16
            font.letterSpacing: 2
        }

        TextInput {
            id: password
            anchors.fill: parent
            anchors.leftMargin: 20
            anchors.rightMargin: 20
            echoMode: TextInput.Password
            passwordCharacter: "●"
            color: "#e6ffffff"
            horizontalAlignment: TextInput.AlignHCenter
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            focus: true
            font.family: root.fontName
            font.pixelSize: 16
            font.letterSpacing: 2

            onTextChanged: root.failed = false
            onAccepted: sddm.login(root.userName, text, sessionModel.lastIndex)
        }
    }

    // Error message
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: passwordBox.y + passwordBox.height + 14
        text: "Incorrect password"
        color: "#ccffffff"
        font.family: root.fontName
        font.pixelSize: 14
        opacity: root.failed ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 150 } }
    }

    // Power buttons (Nerd Font icons)
    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 30
        spacing: 24

        Text {
            text: "\uf021"   // reboot
            color: "#99ffffff"
            font.family: root.fontName
            font.pixelSize: 24
            MouseArea { anchors.fill: parent; onClicked: sddm.reboot() }
        }
        Text {
            text: "\uf011"   // power off
            color: "#99ffffff"
            font.family: root.fontName
            font.pixelSize: 24
            MouseArea { anchors.fill: parent; onClicked: sddm.powerOff() }
        }
    }

    Connections {
        target: sddm
        onLoginFailed: {
            root.failed = true
            password.text = ""
            password.forceActiveFocus()
        }
    }

    Component.onCompleted: password.forceActiveFocus()
}
