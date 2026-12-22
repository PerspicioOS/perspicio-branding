// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Perspicio OS
import QtQuick

// Escolha em lista (sessão, teclado): botão que abre um menu para cima.
Item {
    id: chooser

    property alias model: list.model
    property string textRole: "name"
    property int currentIndex: 0
    property string icon
    property string label
    property bool dark: true
    property string currentText
    readonly property alias open: popup.visible
    signal chosen(int index)

    implicitWidth: button.implicitWidth
    implicitHeight: button.implicitHeight

    function close() { popup.visible = false }

    IconButton {
        id: button
        icon: chooser.icon
        text: chooser.currentText
        showText: true
        dark: chooser.dark
        Accessible.name: chooser.label + ": " + chooser.currentText
        onClicked: {
            popup.visible = !popup.visible
            if (popup.visible) { list.currentIndex = chooser.currentIndex; list.forceActiveFocus() }
        }
    }
    Rectangle {
        id: popup
        visible: false
        z: 10
        width: Math.max(230, button.width)
        height: list.height + 12
        anchors { bottom: button.top; bottomMargin: 8; left: button.left }
        radius: 14
        color: chooser.dark ? Qt.rgba(0.13, 0.14, 0.17, 0.98) : Qt.rgba(0.99, 0.99, 1, 0.98)
        border.color: chooser.dark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.10)

        ListView {
            id: list
            x: 6; y: 6
            width: parent.width - 12
            height: Math.min(contentHeight, 36 * 6)
            clip: true
            keyNavigationEnabled: true
            delegate: Rectangle {
                id: item
                required property int index
                required property var model
                readonly property string label: String(model[chooser.textRole] ?? "")
                width: ListView.view.width
                height: 36
                radius: 9
                color: hover.containsMouse || (ListView.isCurrentItem && list.activeFocus)
                       ? (chooser.dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.06)) : "transparent"
                Text {
                    anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                    text: item.label
                    textFormat: Text.PlainText
                    color: chooser.dark ? "#F2F3F5" : "#1C1D21"
                    font { pixelSize: 14; weight: item.index === chooser.currentIndex ? Font.DemiBold : Font.Normal }
                }
                MouseArea {
                    id: hover
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: { chooser.chosen(item.index); chooser.close() }
                }
            }
            Keys.onReturnPressed: { chooser.chosen(currentIndex); chooser.close(); button.forceActiveFocus() }
            Keys.onEnterPressed: { chooser.chosen(currentIndex); chooser.close(); button.forceActiveFocus() }
            Keys.onEscapePressed: { chooser.close(); button.forceActiveFocus() }
        }
    }
    // O texto atual vem do modelo; o Instantiator evita depender do nome interno dos papéis
    Instantiator {
        model: chooser.model
        delegate: QtObject {
            required property int index
            required property var model
            readonly property string label: String(model[chooser.textRole] ?? "")
            readonly property bool current: index === chooser.currentIndex
            onCurrentChanged: if (current) chooser.currentText = label
            Component.onCompleted: if (current) chooser.currentText = label
        }
    }
}
