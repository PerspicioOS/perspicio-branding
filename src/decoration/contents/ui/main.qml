// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Perspicio OS
import QtQuick
import org.kde.kwin.decoration

// Moldura das janelas que não são nativas do Perspicio. Medidas do Theme.qml da Perspicio UI.
// As cores vêm do esquema em uso, então ela acompanha a troca entre claro e escuro.
// A barra é opaca de propósito: o conteúdo dessas janelas também é.
Decoration {
    id: root

    readonly property bool maximized: decoration.client.maximized
    readonly property int titleHeight: Math.max(36, Math.ceil(metrics.height) + 14)
    readonly property int shadowSize: 24
    readonly property int cornerRadius: maximized ? 0 : 18
    // Não usa options.titleBarColor: o KWin 6.3 não a relê quando o esquema de cores muda
    readonly property color barColor: colors.window
    readonly property color textColor: Qt.rgba(colors.windowText.r, colors.windowText.g, colors.windowText.b,
                                               decoration.client.active ? 1 : 0.6)
    readonly property bool dark: barColor.hslLightness < 0.5

    alpha: true

    DecorationOptions {
        id: options
        deco: decoration
    }
    SystemPalette {
        id: colors
        colorGroup: SystemPalette.Active
    }
    FontMetrics {
        id: metrics
        font: options.titleFont
    }

    function readBorders() {
        borders.setBorders(0)
        borders.setTitle(titleHeight)
        maximizedBorders.setBorders(0)
        maximizedBorders.setTitle(titleHeight)
        extendedBorders.setAllBorders(6)    // área invisível para redimensionar
        padding.setAllBorders(shadowSize)
    }
    Component.onCompleted: readBorders()
    onTitleHeightChanged: readBorders()

    BorderImage {
        anchors.fill: parent
        visible: !root.maximized
        source: "shadow.png"
        border { left: 43; right: 43; top: 43; bottom: 43 }
        opacity: decoration.client.active ? 1 : 0.6
    }

    Item {
        id: frame
        anchors.fill: parent
        anchors.margins: root.maximized ? 0 : root.shadowSize

        // Borda de 1 px por fora da janela
        Rectangle {
            anchors.fill: parent
            anchors.margins: -1
            visible: !root.maximized
            topLeftRadius: root.cornerRadius + 1
            topRightRadius: root.cornerRadius + 1
            color: "transparent"
            border.color: root.dark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.10)
        }
        Rectangle {
            id: bar
            width: parent.width
            height: root.titleHeight
            topLeftRadius: root.cornerRadius
            topRightRadius: root.cornerRadius
            color: root.barColor
        }
        Item {
            id: titleRow
            anchors.fill: bar

            ButtonGroup {
                id: leftButtons
                spacing: 8
                explicitSpacer: 8
                width: childrenRect.width
                height: 14
                anchors { left: parent.left; leftMargin: 16; top: parent.top; topMargin: Math.round((root.titleHeight - 14) / 2) }
                buttons: options.titleButtonsLeft
                closeButton: closeComponent
                maximizeButton: maximizeComponent
                minimizeButton: minimizeComponent
                menuButton: menuComponent
                appMenuButton: appMenuComponent
                allDesktopsButton: allDesktopsComponent
                helpButton: helpComponent
                keepAboveButton: keepAboveComponent
                keepBelowButton: keepBelowComponent
                shadeButton: shadeComponent
            }
            Text {
                // Centralizado na janela, sem passar por cima dos botões
                readonly property real side: Math.max(leftButtons.width, rightButtons.width) + 28
                anchors.centerIn: parent
                width: Math.max(0, parent.width - 2 * side)
                horizontalAlignment: Text.AlignHCenter
                text: decoration.client.caption
                textFormat: Text.PlainText
                elide: Text.ElideRight
                font: options.titleFont
                color: root.textColor
                renderType: Text.NativeRendering
            }
            ButtonGroup {
                id: rightButtons
                spacing: 8
                explicitSpacer: 8
                width: childrenRect.width
                height: 14
                anchors { right: parent.right; rightMargin: 16; top: parent.top; topMargin: Math.round((root.titleHeight - 14) / 2) }
                buttons: options.titleButtonsRight
                closeButton: closeComponent
                maximizeButton: maximizeComponent
                minimizeButton: minimizeComponent
                menuButton: menuComponent
                appMenuButton: appMenuComponent
                allDesktopsButton: allDesktopsComponent
                helpButton: helpComponent
                keepAboveButton: keepAboveComponent
                keepBelowButton: keepBelowComponent
                shadeButton: shadeComponent
            }
            Component.onCompleted: decoration.installTitleItem(titleRow)
        }
    }

    Component { id: minimizeComponent; ControlButton { buttonType: DecorationOptions.DecorationButtonMinimize; dotColor: "#FEBC2E" } }
    Component { id: maximizeComponent; ControlButton { objectName: "maximizeButton"; buttonType: DecorationOptions.DecorationButtonMaximizeRestore; dotColor: "#28C840" } }
    Component { id: closeComponent; ControlButton { buttonType: DecorationOptions.DecorationButtonClose; dotColor: "#FF5F57" } }
    // Só aparecem se o usuário os acrescentar nas configurações
    Component { id: helpComponent; ControlButton { buttonType: DecorationOptions.DecorationButtonQuickHelp; glyph: "?"; glyphColor: root.textColor } }
    Component { id: allDesktopsComponent; ControlButton { buttonType: DecorationOptions.DecorationButtonOnAllDesktops; glyph: "•"; glyphColor: root.textColor } }
    Component { id: keepAboveComponent; ControlButton { buttonType: DecorationOptions.DecorationButtonKeepAbove; glyph: "▴"; glyphColor: root.textColor } }
    Component { id: keepBelowComponent; ControlButton { buttonType: DecorationOptions.DecorationButtonKeepBelow; glyph: "▾"; glyphColor: root.textColor } }
    Component { id: shadeComponent; ControlButton { buttonType: DecorationOptions.DecorationButtonShade; glyph: "–"; glyphColor: root.textColor } }
    Component { id: appMenuComponent; ControlButton { buttonType: DecorationOptions.DecorationButtonApplicationMenu; glyph: "≡"; glyphColor: root.textColor } }
    Component { id: menuComponent; MenuButton { width: 16; height: 16 } }
}
