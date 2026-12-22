// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Perspicio OS
//
// Painel inferior flutuante do Perspicio OS. O Plasma usa este arquivo só ao criar a área de
// trabalho de um usuário novo ou quando a pessoa pede para restaurar o painel.

// Aplicativo nativo ou, se ele não estiver instalado, o equivalente do KDE
function pick(names) {
    for (const name of names) {
        if (applicationExists(name)) {
            return name;
        }
    }
    return "";
}
const apps = [
    pick(["fine.desktop", "org.kde.dolphin.desktop"]),
    pick(["vox.desktop", "org.kde.konsole.desktop"]),
    pick(["pstore.desktop", "org.kde.discover.desktop"]),
    pick(["pconfig.desktop", "systemsettings.desktop"])
].filter(name => name !== "");

const panel = new Panel;
panel.location = "bottom";
panel.alignment = "center";
panel.lengthMode = "fit";
panel.floating = true;
panel.height = 2 * Math.round(gridUnit * 2.9 / 2);

const menu = panel.addWidget("org.kde.plasma.kickoff");
menu.currentConfigGroup = ["General"];
menu.writeConfig("icon", "perspicio-os");
menu.writeConfig("systemFavorites", ["lock-screen", "logout", "suspend", "reboot", "shutdown"]);

const tasks = panel.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", apps.map(name => "applications:" + name));

panel.addWidget("org.kde.plasma.marginsseparator");

// Métodos de entrada, só para os idiomas que precisam (mesma lista do Plasma, resumida)
if (["as", "bn", "gu", "hi", "ja", "kn", "ko", "ml", "mr", "ne", "or", "pa", "ta", "te", "th", "ur", "vi", "zh_CN", "zh_TW"].indexOf(languageId) !== -1) {
    panel.addWidget("org.kde.plasma.kimpanel");
}
panel.addWidget("org.kde.plasma.systemtray");
panel.addWidget("org.kde.plasma.digitalclock");

for (const desktop of desktopsForActivity(currentActivity())) {
    desktop.wallpaperPlugin = "org.kde.image";
}
