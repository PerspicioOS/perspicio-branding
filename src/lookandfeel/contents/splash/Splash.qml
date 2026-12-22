// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Perspicio OS
import QtQuick
import org.kde.kirigami as Kirigami

// Tela de abertura: continua o Plymouth (mesmo azul, mesmo monograma no mesmo lugar) até a área
// de trabalho ficar pronta. Só animações de opacidade e largura, feitas na placa de vídeo.
Rectangle {
    id: root

    property int stage      // 1 a 6, informado pelo ksplash

    readonly property bool animate: Kirigami.Units.longDuration > 1

    color: "#06132E"

    Image {
        id: symbol
        anchors.centerIn: parent
        readonly property int size: Math.round(Math.min(root.width, root.height) * 0.16)
        source: "images/symbol.svg"
        sourceSize: Qt.size(size, size)

        SequentialAnimation on opacity {
            running: root.animate && root.stage < 5
            loops: Animation.Infinite
            alwaysRunToEnd: true
            OpacityAnimator { from: 1; to: 0.72; duration: 1100; easing.type: Easing.InOutSine }
            OpacityAnimator { from: 0.72; to: 1; duration: 1100; easing.type: Easing.InOutSine }
        }
    }
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: symbol.y + symbol.height + symbol.size * 0.55
        width: symbol.size
        height: 3
        radius: 1.5
        color: Qt.rgba(1, 1, 1, 0.12)

        Rectangle {
            height: parent.height
            radius: parent.radius
            width: parent.width * Math.min(1, root.stage / 6)
            color: "#32C5F4"
            Behavior on width {
                enabled: root.animate
                NumberAnimation { duration: 250; easing.type: Easing.OutCubic }
            }
        }
    }
}
