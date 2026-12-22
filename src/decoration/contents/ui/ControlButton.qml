// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Perspicio OS
import QtQuick
import org.kde.kwin.decoration

// Botão redondo de 14 px. Os principais usam uma cor cheia; os opcionais, um sinal sobre um véu.
DecorationButton {
    id: button

    property color dotColor: "transparent"
    property string glyph
    property color glyphColor: "gray"

    width: 14
    height: 14

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: button.glyph ? Qt.rgba(button.glyphColor.r, button.glyphColor.g, button.glyphColor.b, button.toggled ? 0.35 : 0.12)
                            : button.dotColor
        opacity: !button.enabled ? 0.35 : button.pressed ? 0.7 : button.hovered ? 1 : 0.85

        Text {
            anchors.centerIn: parent
            visible: button.glyph !== ""
            text: button.glyph
            color: button.glyphColor
            font.pixelSize: 10
        }
    }
}
