// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Perspicio OS
import QtQuick
import QtQuick.Effects

// Superfície de vidro da Perspicio UI: 74% com desfoque, 95% sem ele. O desfoque é de uma cópia
// parada e reduzida do fundo, então não custa nada enquanto a tela está quieta.
Item {
    id: glass

    property Item backdrop
    property bool dark: true
    property bool blur: true
    property real radius: 20

    ShaderEffectSource {
        id: copy
        visible: false
        live: true
        sourceItem: glass.blur ? glass.backdrop : null
        sourceRect: Qt.rect(glass.x, glass.y, glass.width, glass.height)
        textureSize: Qt.size(Math.max(1, Math.round(glass.width / 4)), Math.max(1, Math.round(glass.height / 4)))
    }
    Rectangle {
        id: shape
        anchors.fill: parent
        radius: glass.radius
        visible: false
        layer.enabled: glass.blur
        layer.smooth: true
    }
    MultiEffect {
        anchors.fill: parent
        visible: glass.blur
        source: copy
        autoPaddingEnabled: false
        blurEnabled: true
        blurMax: 48
        blur: 1
        maskEnabled: true
        maskSource: shape
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1
    }
    Rectangle {
        anchors.fill: parent
        radius: glass.radius
        color: glass.dark ? Qt.rgba(0.09, 0.10, 0.12, glass.blur ? 0.74 : 0.95) : Qt.rgba(0.97, 0.97, 0.98, glass.blur ? 0.74 : 0.95)
        border.color: glass.dark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.10)
    }
}
