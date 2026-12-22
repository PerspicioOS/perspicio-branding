// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Perspicio OS
import QtQuick
import QtQuick.Effects

// Foto do usuário em círculo. Sem foto própria, a inicial do nome.
Item {
    id: avatar

    property string picture
    property string name
    property bool effects: true
    readonly property bool generic: picture === "" || picture.indexOf("/sddm/faces/.face.icon") !== -1
    readonly property bool usePhoto: effects && !generic && photo.status === Image.Ready

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        visible: !avatar.usePhoto
        gradient: Gradient {
            GradientStop { position: 0; color: "#32C5F4" }
            GradientStop { position: 1; color: "#0055D9" }
        }
        Text {
            anchors.centerIn: parent
            text: avatar.name.charAt(0).toUpperCase()
            color: "#F5F9FF"
            font { pixelSize: avatar.height * 0.42; weight: Font.DemiBold }
        }
    }
    Image {
        id: photo
        anchors.fill: parent
        visible: false
        source: avatar.generic ? "" : avatar.picture
        sourceSize: Qt.size(width * 2, height * 2)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
    Rectangle {
        id: circle
        anchors.fill: parent
        radius: width / 2
        visible: false
        layer.enabled: avatar.usePhoto
    }
    MultiEffect {
        anchors.fill: parent
        visible: avatar.usePhoto
        source: photo
        maskEnabled: true
        maskSource: circle
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1
    }
}
