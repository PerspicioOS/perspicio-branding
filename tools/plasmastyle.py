"""Estilo do Plasma: painel, janelinhas, dicas e itens.

Um só estilo serve ao claro e ao escuro: as cores vêm do esquema em uso (classes ColorScheme-*).
O Plasma escolhe a pasta pela situação: translucent/ com desfoque, a raiz sem desfoque,
opaque/ sem composição e solid/ quando o painel é opaco. O que não existe aqui vem do Breeze.
"""
import gzip

from tokens import DIALOG_RADIUS, GLASS, GLASS_NO_BLUR, ITEM_RADIUS, MENU_RADIUS, RADIUS

CORNERS = ("topleft", "topright", "bottomleft", "bottomright")


class Svg:
    def __init__(self):
        self.items, self.defs, self.y, self.width = [], [], 0, 0

    def place(self, w, h):
        """Reserva um espaço na folha e devolve sua posição."""
        y, self.y, self.width = self.y, self.y + h + 4, max(self.width, w)
        return 0, y

    def hint(self, name, w, h):
        x, y = self.place(w, h)
        self.items.append(f'<rect id="{name}" x="{x}" y="{y}" width="{w}" height="{h}" fill="#f0f" fill-opacity="0"/>')

    def text(self):
        style = ('<style type="text/css" id="current-color-scheme">.ColorScheme-Text{color:#1c1d21;stop-color:#1c1d21}'
                 '.ColorScheme-Background{color:#f7f7fa;stop-color:#f7f7fa}'
                 '.ColorScheme-Highlight{color:#0055d9;stop-color:#0055d9}'
                 '.ColorScheme-NeutralText{color:#9a5b00;stop-color:#9a5b00}</style>')
        return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{self.width}" height="{self.y}" '
                f'viewBox="0 0 {self.width} {self.y}"><defs>{style}{"".join(self.defs)}</defs>{"".join(self.items)}</svg>\n')


def paint(role, opacity):
    if role.startswith("#"):
        return f'fill="{role}" fill-opacity="{opacity}"'
    return f'class="ColorScheme-{role}" fill="currentColor" fill-opacity="{opacity}"'


def flip(corner, x, y, r):
    """Transforma o desenho do canto superior esquerdo nos outros cantos."""
    sx, sy = (-1 if "right" in corner else 1), (-1 if "bottom" in corner else 1)
    return f'translate({x + (r if sx < 0 else 0)} {y + (r if sy < 0 else 0)}) scale({sx} {sy})'


def frame(svg, prefix, r, role, opacity, border=0.0, square=(), sheen=0.0, bar=None):
    """Moldura de 9 partes. border: opacidade da linha de 1 px. bar: cor da linha inferior."""
    p = f"{prefix}-" if prefix else ""
    for corner in CORNERS:
        x, y = svg.place(r, r)
        t = flip(corner, x, y, r)
        if corner in square:
            shapes = f'<path d="M0 0H{r}V{r}H0Z" {paint(role, opacity)}/>'
        else:
            shapes = f'<path d="M0 {r}A{r} {r} 0 0 1 {r} 0V{r}Z" {paint(role, opacity)}/>'
            if border:
                i = r - 1
                shapes += f'<path d="M0 {r}A{r} {r} 0 0 1 {r} 0V1A{i} {i} 0 0 0 1 {r}Z" {paint("Text", border)}/>'
        # O retângulo invisível mantém o tamanho exato da peça
        svg.items.append(f'<g id="{p}{corner}"><rect x="{x}" y="{y}" width="{r}" height="{r}" fill="#000" fill-opacity="0"/>'
                         f'<g transform="{t}">{shapes}</g></g>')
    long = 16
    for side in ("top", "bottom", "left", "right"):
        w, h = (long, r) if side in ("top", "bottom") else (r, long)
        x, y = svg.place(w, h)
        shapes = f'<rect x="{x}" y="{y}" width="{w}" height="{h}" {paint(role, opacity)}/>'
        lx, ly, lw, lh = {"top": (x, y, w, 1), "bottom": (x, y + h - 1, w, 1),
                          "left": (x, y, 1, h), "right": (x + w - 1, y, 1, h)}[side]
        if border:
            shapes += f'<rect x="{lx}" y="{ly}" width="{lw}" height="{lh}" {paint("Text", border)}/>'
        if sheen and side == "top":     # fio de luz do vidro, logo abaixo da borda
            shapes += f'<rect x="{x}" y="{y + 1}" width="{w}" height="1" fill="#fff" fill-opacity="{sheen}"/>'
        svg.items.append(f'<g id="{p}{side}">{shapes}</g>')
    x, y = svg.place(long, long)
    svg.items.append(f'<rect id="{p}center" x="{x}" y="{y}" width="{long}" height="{long}" {paint(role, opacity)}/>')


def shadow(svg, r, size, strength):
    """Sombra discreta fora da moldura, só com gradientes (o KWin desenha uma vez)."""
    stops = [(i / 8, strength * (1 - i / 8) ** 2.2) for i in range(9)]
    total, inner = r + size, r / (r + size)
    n = len(svg.defs)
    side = "".join(f'<stop offset="{o:.3f}" stop-color="#000" stop-opacity="{a:.4f}"/>' for o, a in stops)
    ring = (f'<stop offset="{inner - 0.001:.4f}" stop-color="#000" stop-opacity="0"/>' +
            "".join(f'<stop offset="{inner + o * (1 - inner):.4f}" stop-color="#000" stop-opacity="{a:.4f}"/>' for o, a in stops))
    for corner in CORNERS:
        x, y = svg.place(total, total)
        cx = x if "right" in corner else x + total
        cy = y if "bottom" in corner else y + total
        svg.defs.append(f'<radialGradient id="r{n}{corner}" gradientUnits="userSpaceOnUse" cx="{cx}" cy="{cy}" r="{total}">{ring}</radialGradient>')
        svg.items.append(f'<rect id="shadow-{corner}" x="{x}" y="{y}" width="{total}" height="{total}" fill="url(#r{n}{corner})"/>')
    for name in ("top", "bottom", "left", "right"):
        w, h = (8, size) if name in ("top", "bottom") else (size, 8)
        x, y = svg.place(w, h)
        x1, y1, x2, y2 = {"top": (0, y + h, 0, y), "bottom": (0, y, 0, y + h),
                          "left": (x + w, 0, x, 0), "right": (x, 0, x + w, 0)}[name]
        svg.defs.append(f'<linearGradient id="l{n}{name}" gradientUnits="userSpaceOnUse" x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}">{side}</linearGradient>')
        svg.items.append(f'<rect id="shadow-{name}" x="{x}" y="{y}" width="{w}" height="{h}" fill="url(#l{n}{name})"/>')
        svg.hint(f"shadow-hint-{name}-margin", w, h)
    x, y = svg.place(8, 8)
    svg.items.append(f'<rect id="shadow-center" x="{x}" y="{y}" width="8" height="8" fill="#000" fill-opacity="0"/>')


def margins(svg, prefix, top, right, bottom, left):
    p = f"{prefix}-" if prefix else ""
    svg.hint(f"{p}hint-top-margin", 8, top)
    svg.hint(f"{p}hint-bottom-margin", 8, bottom)
    svg.hint(f"{p}hint-left-margin", left, 8)
    svg.hint(f"{p}hint-right-margin", right, 8)


def surface(r, opacity, pad, size, strength=0.22):
    svg = Svg()
    frame(svg, "", r, "Background", opacity, border=0.12, sheen=0.0 if opacity == 1 else 0.14)
    frame(svg, "mask", r, "#000000", 1)
    shadow(svg, r, size, strength)
    margins(svg, "", *pad)
    svg.hint("hint-stretch-borders", 8, 8)
    return svg


def panel(opacity):
    svg = surface(RADIUS, opacity, (4, 10, 4, 10), 14)
    margins(svg, "thick", 6, 12, 6, 12)
    return svg.text()


def heading():
    """Cabeçalho e rodapé do menu: um véu leve, com os cantos da janelinha."""
    svg = Svg()
    r = DIALOG_RADIUS - 1
    frame(svg, "header", r, "Text", 0.035, square=("bottomleft", "bottomright"))
    frame(svg, "footer", r, "Text", 0.035, square=("topleft", "topright"))
    margins(svg, "", 7, 7, 7, 7)
    svg.hint("hint-stretch-borders", 8, 8)
    return svg.text()


def items():
    svg = Svg()
    for name, role, opacity, border in (("normal", "Text", 0, 0), ("hover", "Text", 0.08, 0),
                                        ("selected", "Highlight", 0.30, 0), ("selected+hover", "Highlight", 0.38, 0)):
        frame(svg, name, ITEM_RADIUS, role, opacity, border)
    svg.hint("hint-stretch-borders", 8, 8)
    return svg.text()


def tasks():
    """Tarefas do painel: o estado aparece como um véu de intensidade diferente sob o ícone."""
    states = (("normal", "Text", 0.06), ("hover", "Text", 0.12), ("focus", "Highlight", 0.30),
              ("minimized", "Text", 0.03), ("attention", "NeutralText", 0.35), ("progress", "Highlight", 0.45))
    svg = Svg()
    for direction in ("", "north-", "west-", "east-"):
        for name, role, opacity in states:
            frame(svg, direction + name, ITEM_RADIUS, role, opacity)
    margins(svg, "normal", 4, 4, 4, 4)
    svg.hint("hint-stretch-borders", 8, 8)
    arrows = {"top": "M2 5.5 5 2.5 8 5.5", "bottom": "M2 2.5 5 5.5 8 2.5", "left": "M5.5 2 2.5 5 5.5 8", "right": "M2.5 2 5.5 5 2.5 8"}
    for name, d in arrows.items():
        x, y = svg.place(10, 10)
        svg.items.append(f'<g id="group-expander-{name}"><rect x="{x}" y="{y}" width="10" height="10" fill="#000" fill-opacity="0"/>'
                         f'<path transform="translate({x} {y})" d="{d}" class="ColorScheme-Text" fill="none" stroke="currentColor" '
                         'stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round"/></g>')
    return svg.text()


def files(solid=False):
    """Caminho relativo -> conteúdo. solid=True gera a versão sem nenhuma transparência."""
    out = {}
    for folder, opacity in (("", GLASS_NO_BLUR), ("translucent/", GLASS), ("opaque/", 1), ("solid/", 1)):
        a = 1 if solid else opacity
        out[folder + "widgets/panel-background.svgz"] = panel(a)
        out[folder + "dialogs/background.svgz"] = surface(DIALOG_RADIUS, a, (6, 6, 6, 6), 22, 0.26).text()
        out[folder + "widgets/tooltip.svgz"] = surface(MENU_RADIUS, a, (6, 6, 6, 6), 10).text()
        out[folder + "widgets/background.svgz"] = surface(DIALOG_RADIUS, a, (12, 12, 12, 12), 14).text()
    out["widgets/plasmoidheading.svgz"] = heading()
    out["widgets/viewitem.svgz"] = items()
    out["widgets/tasks.svgz"] = tasks()
    return {name: gzip.compress(text.encode(), mtime=0) for name, text in out.items()}
