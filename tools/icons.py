"""Pastas do tema de ícones, com as proporções da FolderIcon.qml do Fine."""
from tokens import FOLDER_BOTTOM, FOLDER_TOP

# Símbolos em uma grade de 24, brancos, no painel da frente
STROKE = 'fill="none" stroke="#fff" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"'
GLYPHS = {
    "": "",
    "documents": '<path d="M7 3h7l4 4v14H7ZM10 11h5M10 15h5"/>',
    "download": '<path d="M12 4v11M7.5 11 12 15.5 16.5 11M6 20h12"/>',
    "music": '<path d="M9 17V5l9-2v12"/><circle cx="6.8" cy="17" r="2.3"/><circle cx="15.8" cy="15" r="2.3"/>',
    "pictures": '<rect x="4" y="5" width="16" height="14" rx="2.5"/><circle cx="9" cy="10" r="1.4"/><path d="m5 17 5-4 3 2.5 3-3 4 3.5"/>',
    "videos": '<rect x="3" y="6" width="12.5" height="12" rx="2.5"/><path d="m15.5 11 5-3v8l-5-3"/>',
    "home": '<path d="m4 12 8-7 8 7M6.5 10.5V19h11v-8.5"/>',
    "desktop": '<rect x="4" y="5" width="16" height="11" rx="2"/><path d="M9 20h6M12 16v4"/>',
    "templates": '<path d="M7 3h10v18H7Z" stroke-dasharray="3 3"/>',
    "publicshare": '<circle cx="12" cy="8" r="3"/><path d="M6 19c0-3.5 2.5-5.5 6-5.5s6 2 6 5.5"/>',
    "network": '<circle cx="12" cy="12" r="8"/><path d="M4 12h16M12 4c3 3 3 13 0 16M12 4c-3 3-3 13 0 16"/>',
}
NAMES = {
    "": ["folder", "inode-directory", "folder-blue", "folder-open", "folder-new-open"],
    "documents": ["folder-documents", "folder-document", "folder-text"],
    "download": ["folder-download", "folder-downloads"],
    "music": ["folder-music", "folder-sound"],
    "pictures": ["folder-pictures", "folder-image", "folder-images", "folder-image-people"],
    "videos": ["folder-videos", "folder-video"],
    "home": ["user-home", "folder-home"],
    "desktop": ["user-desktop", "folder-desktop"],
    "templates": ["folder-templates"],
    "publicshare": ["folder-publicshare", "folder-public"],
    "network": ["folder-remote", "folder-network", "folder-html"],
}


def rounded(x, y, w, h, tl, tr, br, bl):
    return (f"M{x + tl:g} {y:g}H{x + w - tr:g}a{tr:g} {tr:g} 0 0 1 {tr:g} {tr:g}V{y + h - br:g}a{br:g} {br:g} 0 0 1 {-br:g} {br:g}"
            f"H{x + bl:g}a{bl:g} {bl:g} 0 0 1 {-bl:g} {-bl:g}V{y + tl:g}a{tl:g} {tl:g} 0 0 1 {tl:g} {-tl:g}Z")


def folder(kind, back):
    # Coordenadas = frações da FolderIcon.qml x 100
    glyph = f'<g transform="translate(33 42) scale(1.4167)" opacity=".92" {STROKE}>{GLYPHS[kind]}</g>' if kind else ""
    return ('<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 100 100">'
            f'<defs><linearGradient id="f" x1="0" y1="32" x2="0" y2="86" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="{FOLDER_TOP}"/>'
            f'<stop offset="1" stop-color="{FOLDER_BOTTOM}"/></linearGradient></defs>'
            f'<path fill="{back}" d="{rounded(4, 13, 42, 22, 6, 12, 6, 6)}{rounded(4, 22, 92, 64, 0, 7, 7, 7)}"/>'
            f'<path fill="url(#f)" d="{rounded(4, 32, 92, 54, 7, 7, 7, 7)}"/>'
            f'<path fill="none" stroke="#fff" stroke-opacity=".3" d="{rounded(4.5, 32.5, 91, 53, 6.5, 6.5, 6.5, 6.5)}"/>{glyph}</svg>\n')


def index(title, title_pt, parent):
    return (f"[Icon Theme]\nName={title}\nName[pt_BR]={title_pt}\nComment=Perspicio OS\nInherits={parent},hicolor\n"
            "Example=folder\nDirectories=places/scalable\nDisplayDepth=32\nFollowsColorScheme=true\n\n"
            "[places/scalable]\nContext=Places\nType=Scalable\nSize=64\nMinSize=16\nMaxSize=512\n")
