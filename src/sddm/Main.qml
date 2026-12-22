// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Perspicio OS
import QtQuick

// Tela de login do Perspicio OS. Usa só o Qt Quick, sem módulos do KDE.
Item {
    id: root

    readonly property bool dark: config.stringValue("scheme") !== "light"
    // Sem placa de vídeo (renderização por software) o desfoque não existe: cartões a 95%
    readonly property bool blur: config.stringValue("effects") !== "false" && GraphicsInfo.api !== GraphicsInfo.Software
    readonly property color ink: dark ? "#F2F3F5" : "#1C1D21"
    readonly property color subInk: dark ? "#A3A7B0" : "#6B6F78"
    readonly property bool main: typeof primaryScreen === "undefined" || primaryScreen
    property bool typedUser: userModel.count === 0      // digitar o nome em vez de escolher
    property bool busy: false
    property string message

    width: 1366
    height: 768
    LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft
    LayoutMirroring.childrenInherit: true

    function submit() {
        const name = typedUser ? userField.text : users.currentName
        if (busy || name === "")
            return
        busy = true
        message = ""
        sddm.login(name, passwordField.text, sessions.currentIndex)
    }
    function focusField() {
        if (typedUser && userField.text === "") userField.forceActiveFocus()
        else passwordField.forceActiveFocus()
    }
    Component.onCompleted: if (main) focusField()

    Strings { id: strings }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.busy = false
            root.message = strings.wrong
            passwordField.text = ""
            shake.restart()
            passwordField.forceActiveFocus()
        }
        function onInformationMessage(text) { root.message = text }
    }

    Rectangle { anchors.fill: parent; color: "#06132E" }
    Image {
        id: wallpaper
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        asynchronous: false
        cache: false
        sourceSize: Qt.size(root.width, root.height)
        readonly property string official: "/usr/share/wallpapers/Perspicio-" + (root.dark ? "Dark" : "Light") + "/contents/images/"
                                           + (root.width > 1920 || root.height > 1200 ? "3840x2160.png" : "1920x1080.png")
        source: "file://" + (config.stringValue("background") || official)
        onStatusChanged: if (status === Image.Error && source != "file://" + official) source = "file://" + official
    }
    MouseArea {
        anchors.fill: parent
        onClicked: { sessions.close(); layouts.close(); root.focusField() }
    }

    // ---------- Relógio ----------
    Column {
        id: clock
        visible: root.main && root.height >= 600 && !virtualKeyboard.shown
        anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: root.height * 0.09 }
        property date now: new Date()
        Timer { interval: 1000; running: clock.visible; repeat: true; onTriggered: {
            const d = new Date()
            if (d.getMinutes() !== clock.now.getMinutes()) clock.now = d
        } }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(clock.now, Qt.locale().timeFormat(Locale.ShortFormat).replace(/[:.]s+/, ""))
            color: root.dark ? "#F5F9FF" : "#06132E"
            font { pixelSize: Math.round(root.height * 0.095); weight: Font.Light }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.locale().toString(clock.now, strings.pt ? "dddd, d 'de' MMMM" : "dddd, MMMM d")
            color: root.dark ? "#F5F9FF" : "#06132E"
            opacity: 0.85
            font.pixelSize: Math.max(15, Math.round(root.height * 0.022))
        }
    }

    // ---------- Cartão ----------
    Glass {
        id: card
        visible: root.main
        backdrop: wallpaper
        dark: root.dark
        blur: root.blur
        width: 340
        height: form.height + 44
        x: Math.round((root.width - width) / 2)
        y: virtualKeyboard.shown ? Math.max(8, Math.round((root.height - virtualKeyboard.height - height) / 2))
                                 : Math.round(Math.min(root.height * 0.42, root.height - height - 90))

        SequentialAnimation {
            id: shake
            NumberAnimation { target: form; property: "shift"; to: 8; duration: 50 }
            NumberAnimation { target: form; property: "shift"; to: -8; duration: 80 }
            NumberAnimation { target: form; property: "shift"; to: 0; duration: 60 }
        }

        Column {
            id: form
            property real shift: 0
            x: 22 + shift
            y: 22
            width: parent.width - 44
            spacing: 12

            // Usuários: um por vez, com setas quando há mais de um
            ListView {
                id: users
                property string currentName: currentItem ? currentItem.login : ""
                visible: !root.typedUser
                width: parent.width
                height: 116
                orientation: ListView.Horizontal
                snapMode: ListView.SnapOneItem
                highlightRangeMode: ListView.StrictlyEnforceRange
                highlightMoveDuration: 180
                clip: true
                model: userModel
                currentIndex: Math.max(0, userModel.lastIndex)
                onCurrentIndexChanged: { root.message = ""; passwordField.text = "" }
                delegate: Item {
                    id: person
                    required property var model
                    readonly property string login: model.name
                    readonly property string shown: model.realName || model.name
                    width: ListView.view.width
                    height: ListView.view.height
                    Avatar {
                        id: avatar
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 80
                        height: 80
                        picture: person.model.icon || ""
                        name: person.shown
                        effects: root.blur
                    }
                    Text {
                        anchors { top: avatar.bottom; topMargin: 10; horizontalCenter: parent.horizontalCenter }
                        width: parent.width - 80
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        text: person.shown
                        textFormat: Text.PlainText
                        color: root.ink
                        font { pixelSize: 17; weight: Font.DemiBold }
                    }
                }
                IconButton {
                    visible: users.count > 1
                    enabled: users.currentIndex > 0
                    anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                    icon: "previous"; dark: root.dark
                    onClicked: { users.decrementCurrentIndex(); root.focusField() }
                }
                IconButton {
                    visible: users.count > 1
                    enabled: users.currentIndex < users.count - 1
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    icon: "next"; dark: root.dark
                    onClicked: { users.incrementCurrentIndex(); root.focusField() }
                }
            }

            Field {
                id: userField
                visible: root.typedUser
                width: parent.width
                dark: root.dark
                placeholder: strings.user
                enabled: !root.busy
                KeyNavigation.tab: passwordField
                onAccepted: passwordField.forceActiveFocus()
            }
            Item {
                width: parent.width
                height: passwordField.height
                Field {
                    id: passwordField
                    width: parent.width - 50
                    dark: root.dark
                    placeholder: strings.password
                    secret: true
                    enabled: !root.busy
                    onAccepted: root.submit()
                    // Com o campo vazio, as setas trocam de usuário
                    onMoveUser: step => {
                        if (!root.typedUser) step < 0 ? users.decrementCurrentIndex() : users.incrementCurrentIndex()
                    }
                }
                IconButton {
                    anchors.right: parent.right
                    width: 42
                    height: 42
                    radius: 14
                    filled: true
                    icon: "next"
                    text: strings.login
                    enabled: !root.busy
                    onClicked: root.submit()
                }
            }
            Text {
                width: parent.width
                height: 18
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                textFormat: Text.PlainText
                text: root.busy ? strings.wait : root.message ? root.message : keyboard.capsLock ? strings.caps : ""
                color: root.message && !root.busy ? (root.dark ? "#FF8A8D" : "#C4262B") : root.subInk
                font.pixelSize: 13
                Accessible.role: Accessible.AlertMessage
                Accessible.name: text
            }
            IconButton {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: userModel.count > 0
                dark: root.dark
                showText: true
                text: root.typedUser ? strings.back : strings.otherUser
                onClicked: { root.typedUser = !root.typedUser; root.message = ""; passwordField.text = ""; root.focusField() }
            }
        }
    }

    // ---------- Rodapé ----------
    Glass {
        id: choices
        visible: root.main
        backdrop: wallpaper
        dark: root.dark
        blur: root.blur
        radius: 18
        x: 24
        y: root.height - height - 24
        width: choiceRow.width + 12
        height: 46
        Row {
            id: choiceRow
            x: 6; y: 6
            spacing: 4
            Chooser {
                id: sessions
                model: sessionModel
                currentIndex: Math.max(0, sessionModel.lastIndex)
                icon: "session"
                label: strings.session
                dark: root.dark
                onChosen: index => { currentIndex = index; root.focusField() }
            }
            Chooser {
                id: layouts
                visible: keyboard.layouts.length > 1
                model: keyboard.layouts
                textRole: "longName"
                currentIndex: keyboard.currentLayout
                icon: "keyboard"
                label: strings.layout
                dark: root.dark
                onChosen: index => { keyboard.currentLayout = index; root.focusField() }
            }
            IconButton {
                visible: virtualKeyboard.status === Loader.Ready
                icon: "touch"
                text: strings.touchKeyboard
                dark: root.dark
                onClicked: { virtualKeyboard.shown = !virtualKeyboard.shown; root.focusField() }
            }
        }
    }
    Image {
        visible: root.main && root.dark && root.width >= 900
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 33 }
        source: "images/logo-horizontal.svg"
        sourceSize.height: 28
    }
    Glass {
        visible: root.main && (sddm.canSuspend || sddm.canReboot || sddm.canPowerOff)
        backdrop: wallpaper
        dark: root.dark
        blur: root.blur
        radius: 18
        x: root.width - width - 24
        y: root.height - height - 24
        width: powerRow.width + 12
        height: 46
        Row {
            id: powerRow
            x: 6; y: 6
            spacing: 4
            IconButton { visible: sddm.canSuspend; icon: "suspend"; text: strings.suspend; showText: true; dark: root.dark; onClicked: sddm.suspend() }
            IconButton { visible: sddm.canReboot; icon: "restart"; text: strings.restart; showText: true; dark: root.dark; onClicked: sddm.reboot() }
            IconButton { visible: sddm.canPowerOff; icon: "shutdown"; text: strings.shutdown; showText: true; dark: root.dark; onClicked: sddm.powerOff() }
        }
    }

    // A tecla "esconder" do próprio teclado também o fecha
    Connections {
        target: virtualKeyboard.item
        function onActiveChanged() { if (!virtualKeyboard.item.active) virtualKeyboard.shown = false }
    }
    // Teclado virtual, se o módulo do Qt estiver instalado. Carregá-lo aqui também impede que o Qt
    // abra sozinho uma janela de teclado quando o campo de senha recebe o foco.
    Loader {
        id: virtualKeyboard
        property bool shown: false
        source: root.main ? "VirtualKeyboard.qml" : ""
        width: Math.min(root.width, 900)
        x: (root.width - width) / 2
        y: root.height - height
        z: 20
        visible: shown && status === Loader.Ready
    }
}
