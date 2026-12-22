// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Perspicio OS
import QtQuick

// Textos da tela de login. O SDDM só carrega catálogos próprios; uma tabela é mais simples.
QtObject {
    readonly property bool pt: Qt.locale().name.startsWith("pt")
    readonly property string user: pt ? "Usuário" : "User name"
    readonly property string password: pt ? "Senha" : "Password"
    readonly property string login: pt ? "Entrar" : "Log in"
    readonly property string wrong: pt ? "Senha incorreta. Tente de novo." : "Wrong password. Try again."
    readonly property string wait: pt ? "Entrando…" : "Logging in…"
    readonly property string caps: pt ? "Caps Lock ligado" : "Caps Lock is on"
    readonly property string otherUser: pt ? "Outro usuário" : "Other user"
    readonly property string back: pt ? "Voltar" : "Back"
    readonly property string session: pt ? "Sessão" : "Session"
    readonly property string layout: pt ? "Teclado" : "Keyboard"
    readonly property string touchKeyboard: pt ? "Teclado virtual" : "Virtual keyboard"
    readonly property string suspend: pt ? "Suspender" : "Sleep"
    readonly property string restart: pt ? "Reiniciar" : "Restart"
    readonly property string shutdown: pt ? "Desligar" : "Shut down"
}
