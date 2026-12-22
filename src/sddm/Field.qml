// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Perspicio OS
import QtQuick

// Campo de texto da Perspicio UI (42 px, cantos de 14, borda de destaque com o foco).
Rectangle {
    id: field

    property alias text: input.text
    property string placeholder
    property bool secret: false
    property bool dark: true
    signal accepted()
    signal moveUser(int step)

    height: 42
    radius: 14
    color: dark ? Qt.rgba(1, 1, 1, 0.07) : Qt.rgba(0, 0, 0, 0.05)
    border.width: 2
    border.color: input.activeFocus ? (dark ? "#32C5F4" : "#0055D9") : "transparent"
    opacity: enabled ? 1 : 0.6

    // O foco pedido ao campo vai para a caixa de texto
    onActiveFocusChanged: if (activeFocus && !input.activeFocus) input.forceActiveFocus()

    TextInput {
        id: input
        focus: true
        activeFocusOnTab: true
        anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
        verticalAlignment: TextInput.AlignVCenter
        clip: true
        color: field.dark ? "#F2F3F5" : "#1C1D21"
        selectionColor: "#0055D9"
        selectedTextColor: "#F5F9FF"
        selectByMouse: true
        echoMode: field.secret ? TextInput.Password : TextInput.Normal
        inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText
        font.pixelSize: 14
        Accessible.name: field.placeholder
        onAccepted: field.accepted()
        Keys.onPressed: event => {
            if (text === "" && (event.key === Qt.Key_Left || event.key === Qt.Key_Right)) {
                field.moveUser(event.key === Qt.Key_Left ? -1 : 1)
                event.accepted = true
            }
        }
    }
    Text {
        anchors.fill: input
        verticalAlignment: Text.AlignVCenter
        visible: input.text === ""
        text: field.placeholder
        color: field.dark ? "#A3A7B0" : "#6B6F78"
        font.pixelSize: 14
    }
}
