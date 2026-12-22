// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Perspicio OS
import QtQuick

// Botão discreto com ícone e, se houver, texto. Funciona com mouse e teclado.
Rectangle {
    id: button

    property string icon
    property string text
    property bool showText: false
    property bool filled: false
    property bool dark: true
    property color ink: filled ? "#F5F9FF" : dark ? "#F2F3F5" : "#1C1D21"
    signal clicked()

    implicitWidth: showText ? row.width + 24 : 34
    implicitHeight: 34
    radius: 10
    activeFocusOnTab: true
    color: filled ? (area.pressed ? "#0047B8" : area.containsMouse ? "#1A66DF" : "#0055D9")
         : area.pressed || area.containsMouse ? (dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.10)) : "transparent"
    border.width: activeFocus ? 2 : 0
    border.color: dark ? "#32C5F4" : "#0055D9"
    opacity: enabled ? 1 : 0.35

    Accessible.role: Accessible.Button
    Accessible.name: text
    Accessible.onPressAction: clicked()
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
            button.clicked()
            event.accepted = true
        }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 8
        Image {
            anchors.verticalCenter: parent.verticalCenter
            visible: button.icon !== ""
            source: button.icon ? "icons/" + button.icon + (button.ink.hslLightness > 0.5 ? "-light.svg" : "-dark.svg") : ""
            sourceSize: Qt.size(18, 18)
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: button.showText
            text: button.text
            textFormat: Text.PlainText
            color: button.ink
            font.pixelSize: 13
        }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        onClicked: button.clicked()
    }
}
