"""Valores visuais do Perspicio Branding.

As medidas e cores de interface são as do Theme.qml da Perspicio UI 0.1.1; a paleta da marca é a
dos logotipos oficiais. Não invente valores aqui: mude primeiro na Perspicio UI.
"""

# Paleta oficial da marca
DEEP, INTENSE, CRYSTAL, ICE = "#06132E", "#0055D9", "#32C5F4", "#F5F9FF"

# Perspicio UI: Theme.qml
RADIUS = 18            # janela e painel
DIALOG_RADIUS = 20     # janelinhas do Plasma (menu de aplicativos, calendário...)
MENU_RADIUS = 14       # dicas
ITEM_RADIUS = 10       # itens, tarefas
GLASS = 0.74           # vidro com desfoque
GLASS_NO_BLUR = 0.95   # sem desfoque
MINIMIZE, MAXIMIZE, CLOSE = "#FEBC2E", "#28C840", "#FF5F57"
DANGER = "#E5484D"
FOLDER_TOP, FOLDER_BOTTOM = "#7AD0FF", "#3DA6F7"

SCHEMES = {
    "Light": dict(
        label="Perspicio Light", label_pt="Perspicio Claro",
        window="#F7F7FA", raised="#FCFCFF", alternate="#F1F1F4", text="#1C1D21", subtext="#6B6F78",
        focus=INTENSE, link=INTENSE, neutral="#9A5B00", positive="#187A33",
        selection=INTENSE, folder_back="#3189DB", breeze="breeze", wallpaper="Perspicio-Light"),
    "Dark": dict(
        label="Perspicio Dark", label_pt="Perspicio Escuro",
        window="#171A1F", raised="#21242B", alternate="#1D2026", text="#F2F3F5", subtext="#A3A7B0",
        focus=CRYSTAL, link=CRYSTAL, neutral=MINIMIZE, positive=MAXIMIZE,
        selection=INTENSE, folder_back="#2A78C4", breeze="breeze-dark", wallpaper="Perspicio-Dark"),
}


def rgb(color):
    return ",".join(str(int(color[i:i + 2], 16)) for i in (1, 3, 5))
