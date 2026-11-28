import QtQuick
import QtQuick.Window
import QtQuick.Controls.Basic
import QtQuick.Effects

Rectangle {
    id: root
    width: Screen.width
    height: Screen.height
    color: "#eff1f5"

    readonly property color textColor: "#4c4f69"
    readonly property color subtextColor: "#5c5f77"
    readonly property color accentColor: "#7287fd"
    readonly property string loginUser: manualUser.text.trim() || String(userSelect.currentValue || userModel.lastUser || "")
    property bool authenticating: false
    property string errorMessage: ""
    property date now: new Date()

    function login() {
        if (authenticating)
            return;
        if (!loginUser) {
            accountPopup.open();
            manualUser.forceActiveFocus();
            return;
        }
        if (password.text.length === 0) {
            password.forceActiveFocus();
            return;
        }
        if (sessionSelect.currentIndex < 0) {
            errorMessage = "セッションを選択してください";
            return;
        }
        errorMessage = "";
        authenticating = true;
        sddm.login(loginUser, password.text, sessionSelect.currentIndex);
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.authenticating = false;
            password.clear();
            root.errorMessage = "パスワードを確認してください";
            password.forceActiveFocus();
        }
        function onLoginSucceeded() {
            password.clear();
        }
    }

    Image {
        anchors.fill: parent
        source: Qt.resolvedUrl(config.Background || "assets/background-fhd.jpg")
        fillMode: Image.PreserveAspectCrop
        sourceSize.width: 1920
        sourceSize.height: 1080
        asynchronous: false
        cache: true
    }

    Rectangle {
        id: card
        x: Math.max(24, Math.min(parent.width * 160 / 1920, (parent.width - width) / 2))
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(460, parent.width - 48)
        height: 396
        radius: 28
        color: "#99ffffff"
        border.width: 1
        border.color: "#bfffffff"
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "#1a1a1a"
            shadowOpacity: 0.18
            shadowBlur: 0.7
            shadowVerticalOffset: 6
        }

        Text {
            x: 38
            y: 40
            text: "LOGIN"
            font.family: "JetBrains Mono Medium"
            font.pixelSize: 15
            font.letterSpacing: 3
            color: root.subtextColor
            renderType: Text.NativeRendering
        }
        Text {
            x: 30
            y: 59
            text: Qt.formatTime(root.now, "HH:mm")
            font.family: "JetBrains Mono Medium"
            font.pixelSize: 96
            color: root.textColor
            renderType: Text.NativeRendering
        }
        Text {
            x: 38
            y: 186
            text: Qt.formatDate(root.now, "yyyy年MM月dd日")
            font.family: "Noto Sans CJK JP"
            font.pixelSize: 20
            color: root.subtextColor
            renderType: Text.NativeRendering
        }
        TextField {
            id: password
            objectName: "password"
            x: 38
            y: 244
            width: parent.width - 76
            height: 54
            focus: true
            enabled: !root.authenticating
            echoMode: TextInput.Password
            passwordCharacter: "●"
            passwordMaskDelay: 0
            placeholderText: ""
            placeholderTextColor: root.subtextColor
            font.family: "Noto Sans CJK JP"
            font.pixelSize: 20
            color: root.textColor
            selectionColor: "#ccd3fc"
            selectedTextColor: root.textColor
            horizontalAlignment: TextInput.AlignHCenter
            verticalAlignment: TextInput.AlignVCenter
            Accessible.name: "パスワード"
            Text {
                anchors.fill: parent
                visible: password.text.length === 0
                text: root.authenticating ? "確認中…" : "パスワード"
                color: root.subtextColor
                font: password.font
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
            background: Rectangle {
                radius: 16
                color: "#70ffffff"
                border.width: 1
                border.color: root.errorMessage ? "#d20f39" : "#d9ffffff"
            }
            onAccepted: root.login()
            onTextEdited: root.errorMessage = ""
        }
        Text {
            x: 38
            y: 305
            width: parent.width - 76
            text: root.errorMessage
            font.family: "Noto Sans CJK JP"
            font.pixelSize: 13
            color: "#d20f39"
            elide: Text.ElideRight
        }
        GlassButton {
            objectName: "loginButton"
            x: 28
            y: 328
            width: parent.width - 56
            height: 36
            text: root.authenticating ? "確認中…" : "Enterでログイン  →"
            enabled: !root.authenticating
            flat: true
            onClicked: root.login()
        }
    }

    Row {
        x: card.x
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 30
        spacing: 10
        enabled: !root.authenticating

        GlassCombo {
            id: sessionSelect
            objectName: "sessionSelect"
            model: sessionModel
            textRole: "name"
            currentIndex: Math.max(0, sessionModel.lastIndex)
            Accessible.name: "デスクトップセッション"
        }
        GlassButton {
            text: "ユーザー切替"
            onClicked: accountPopup.open()
        }
    }

    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 30
        spacing: 10
        enabled: !root.authenticating
        GlassButton {
            text: "再起動"
            visible: sddm.canReboot
            onClicked: sddm.reboot()
        }
        GlassButton {
            text: "電源オフ"
            visible: sddm.canPowerOff
            onClicked: sddm.powerOff()
        }
    }

    Popup {
        id: accountPopup
        parent: root
        x: card.x
        y: Math.max(24, root.height - height - 90)
        width: 300
        padding: 18
        modal: true
        focus: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        background: Rectangle {
            color: "#f2f4f8"
            radius: 18
            border.color: "#bfffffff"
        }
        contentItem: Column {
            spacing: 12
            Text {
                text: "ログインするユーザー"
                color: root.textColor
                font.family: "Noto Sans CJK JP"
                font.pixelSize: 15
            }
            GlassCombo {
                id: userSelect
                objectName: "userSelect"
                width: parent.width
                model: userModel
                textRole: "name"
                valueRole: "name"
                currentIndex: Math.max(0, userModel.lastIndex)
                onActivated: manualUser.clear()
                Accessible.name: "ユーザー"
            }
            TextField {
                id: manualUser
                objectName: "manualUser"
                width: parent.width
                height: 40
                placeholderText: "別のユーザー名を入力"
                color: root.textColor
                placeholderTextColor: root.subtextColor
                font.family: "Noto Sans CJK JP"
                font.pixelSize: 14
                leftPadding: 12
                rightPadding: 12
                Accessible.name: "別のユーザー名"
                background: Rectangle {
                    color: "#ffffff"
                    radius: 10
                    border.color: "#ccd0da"
                }
                onAccepted: {
                    accountPopup.close();
                    password.forceActiveFocus();
                }
            }
            GlassButton {
                width: parent.width
                text: "戻る"
                onClicked: {
                    accountPopup.close();
                    password.forceActiveFocus();
                }
            }
        }
        onClosed: password.forceActiveFocus()
    }

    component GlassButton: Button {
        id: control
        implicitHeight: 40
        implicitWidth: Math.max(90, contentItem.implicitWidth + 24)
        hoverEnabled: true
        contentItem: Text {
            text: control.text
            color: root.subtextColor
            font.family: "Noto Sans CJK JP"
            font.pixelSize: 14
            horizontalAlignment: Text.AlignLeft
            verticalAlignment: Text.AlignVCenter
        }
        background: Rectangle {
            radius: 12
            color: control.down ? "#b3dce0fa" : control.hovered ? "#b3ffffff" : control.flat ? "transparent" : "#99ffffff"
            border.width: control.activeFocus ? 1 : 0
            border.color: root.accentColor
        }
    }

    component GlassCombo: ComboBox {
        id: control
        implicitWidth: 220
        implicitHeight: 40
        font.family: "Noto Sans CJK JP"
        font.pixelSize: 14
        palette.text: root.textColor
        palette.buttonText: root.textColor
        palette.window: "#f2f4f8"
        palette.base: "#f2f4f8"
        palette.highlight: "#d9dffd"
        palette.highlightedText: root.textColor
        background: Rectangle {
            radius: 12
            color: control.hovered ? "#b3ffffff" : "#99ffffff"
            border.width: control.activeFocus ? 1 : 0
            border.color: root.accentColor
        }
    }

    Component.onCompleted: password.forceActiveFocus()
}
