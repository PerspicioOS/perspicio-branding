"""Esquemas de cores do KDE (PerspicioLight.colors e PerspicioDark.colors).

Os nomes terminam em Light e Dark porque o PConfig encontra o par claro/escuro por eles.
"""
from tokens import CRYSTAL, DANGER, DEEP, ICE, SCHEMES, rgb


def group(name, background, alternate, c, text=None, subtext=None, accent=None):
    text, subtext, accent = text or c["text"], subtext or c["subtext"], accent or c["focus"]
    values = dict(
        BackgroundAlternate=alternate, BackgroundNormal=background, DecorationFocus=accent, DecorationHover=accent,
        ForegroundActive=accent, ForegroundInactive=subtext, ForegroundLink=accent, ForegroundNegative=DANGER,
        ForegroundNeutral=c["neutral"], ForegroundNormal=text, ForegroundPositive=c["positive"], ForegroundVisited=subtext)
    return f"[{name}]\n" + "".join(f"{k}={rgb(v)}\n" for k, v in values.items())


def scheme(key):
    c = SCHEMES[key]
    window, raised, alternate = c["window"], c["raised"], c["alternate"]
    view = raised if key == "Light" else window
    parts = [
        "# SPDX-License-Identifier: MIT\n# Copyright (c) 2026 Perspicio OS\n",
        f"[ColorEffects:Disabled]\nColor={rgb(window)}\nColorAmount=0\nColorEffect=0\nContrastAmount=0.65\n"
        "ContrastEffect=1\nIntensityAmount=0.1\nIntensityEffect=2\n",
        f"[ColorEffects:Inactive]\nChangeSelectionColor=true\nColor={rgb(c['subtext'])}\nColorAmount=0.025\nColorEffect=2\n"
        "ContrastAmount=0.1\nContrastEffect=2\nEnable=false\nIntensityAmount=0\nIntensityEffect=0\n",
        group("Colors:Button", raised, alternate, c),
        # Telas imersivas (bloqueio, sair): sempre no azul profundo da marca
        group("Colors:Complementary", DEEP, "#0B1C40", SCHEMES["Dark"], ICE, "#A3A7B0", CRYSTAL),
        group("Colors:Header", window, alternate, c),
        group("Colors:Header][Inactive", window, alternate, c),
        group("Colors:Selection", c["selection"], c["selection"], c, ICE, "#C9DBF7", ICE),
        group("Colors:Tooltip", raised, alternate, c),
        group("Colors:View", view, alternate, c),
        group("Colors:Window", window, alternate, c),
        f"[General]\nColorScheme=Perspicio{key}\nName={c['label']}\nName[pt_BR]={c['label_pt']}\nshadeSortColumn=true\n",
        "[KDE]\ncontrast=2\n",
        f"[WM]\nactiveBackground={rgb(window)}\nactiveBlend={rgb(c['text'])}\nactiveForeground={rgb(c['text'])}\n"
        f"inactiveBackground={rgb(window)}\ninactiveBlend={rgb(c['subtext'])}\ninactiveForeground={rgb(c['subtext'])}\n",
    ]
    return "\n".join(parts)
