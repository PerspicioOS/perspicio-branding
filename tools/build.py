#!/usr/bin/env python3
"""Monta em build/root a árvore instalada pelo pacote. Uso: tools/build.py [pasta-de-saída]"""
import json
import shutil
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
sys.dont_write_bytecode = True
import colors    # noqa: E402
import icons     # noqa: E402
import plasmastyle    # noqa: E402
import png       # noqa: E402
from tokens import SCHEMES    # noqa: E402

TOP = Path(__file__).resolve().parent.parent
SRC, ASSETS = TOP / "src", TOP / "assets"
ROOT = Path(sys.argv[1] if len(sys.argv) > 1 else TOP / "build/root").resolve()
SHARE = ROOT / "usr/share"
VERSION = (TOP / "VERSION").read_text().strip()
AUTHORS = [{"Name": "Perspicio OS"}]


def put(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data) if isinstance(data, bytes) else path.write_text(data, encoding="utf-8")


def copy(source, target, mode=0o644):
    target.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(source, target)
    target.chmod(mode)


def tree(source, target):
    for f in sorted(source.rglob("*")):
        if f.is_file():
            copy(f, target / f.relative_to(source))


def link(path, target):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.symlink_to(target)


def metadata(**plugin):
    return json.dumps({"KPlugin": {"Authors": AUTHORS, "License": "MIT", "Version": VERSION, **plugin}}, indent=4, ensure_ascii=False) + "\n"


def wallpapers():
    for name, title_pt in (("Light", "Claro"), ("Dark", "Escuro"), ("Midnight", "Meia-noite"), ("Pure", "Puro")):
        base = SHARE / f"wallpapers/Perspicio-{name}"
        copy(ASSETS / f"wallpapers/Perspicio-{name}.png", base / "contents/images/3840x2160.png")
        # Cópia reduzida: o Plasma a escolhe em telas menores e gasta menos memória
        copy(ASSETS / f"wallpapers-1080/Perspicio-{name}.png", base / "contents/images/1920x1080.png")
        put(base / "metadata.json", metadata(Id=f"Perspicio-{name}", Name=f"Perspicio {name}", **{"Name[pt_BR]": f"Perspicio {title_pt}"}))


def brand_icons():
    hicolor = SHARE / "icons/hicolor"
    for size in (16, 24, 32, 48, 64, 128, 256, 512):
        copy(ASSETS / f"logos/png/symbol-{size}.png", hicolor / f"{size}x{size}/apps/perspicio-os.png")
    copy(ASSETS / "logos/svg/symbol.svg", hicolor / "scalable/apps/perspicio-os.svg")
    tree(ASSETS / "logos/svg", SHARE / "perspicio-branding/logos")


def icon_themes():
    for key, name in (("Light", "Perspicio"), ("Dark", "Perspicio-Dark")):
        c = SCHEMES[key]
        places = SHARE / f"icons/{name}/places/scalable"
        put(places.parent.parent / "index.theme", icons.index(c["label"], c["label_pt"], c["breeze"]))
        for kind, names in icons.NAMES.items():
            put(places / f"{names[0]}.svg", icons.folder(kind, c["folder_back"]))
            for alias in names[1:]:
                link(places / f"{alias}.svg", f"{names[0]}.svg")
        # O menu de aplicativos usa um destes nomes quando a pessoa não escolheu outro ícone
        for alias in ("start-here", "start-here-kde", "start-here-kde-plasma", "start-here-symbolic",
                      "start-here-kde-symbolic", "start-here-kde-plasma-symbolic", "distributor-logo"):
            link(places / f"{alias}.svg", "../../../hicolor/scalable/apps/perspicio-os.svg")


def plasma_styles():
    for name, title, title_pt, solid in (("perspicio", "Perspicio", "Perspicio", False),
                                         ("perspicio-solid", "Perspicio (no transparency)", "Perspicio (sem transparência)", True)):
        base = SHARE / f"plasma/desktoptheme/{name}"
        put(base / "metadata.json", json.dumps({"KPlugin": {"Authors": AUTHORS, "Id": name, "License": "MIT", "Name": title,
            "Name[pt_BR]": title_pt, "Version": VERSION}, "X-Plasma-API": "5.0"}, indent=4, ensure_ascii=False) + "\n")
        put(base / "plasmarc", "[Wallpaper]\ndefaultWallpaperTheme=Perspicio-Light\ndefaultFileSuffix=.png\ndefaultWidth=1920\ndefaultHeight=1080\n\n"
            f"[ContrastEffect]\nenabled=false\n\n[AdaptiveTransparency]\nenabled={'false' if solid else 'true'}\n")
        for path, data in plasmastyle.files(solid).items():
            put(base / path, data)


def decoration():
    base = SHARE / "kwin/decorations/kwin4_decoration_qml_perspicio"
    tree(SRC / "decoration", base)
    png.window_shadow(base / "contents/ui/shadow.png", 24, 18, 0.30)


def global_themes():
    for key, c in SCHEMES.items():
        ident = f"org.perspicio.{key.lower()}.desktop"
        base = SHARE / f"plasma/look-and-feel/{ident}"
        tree(SRC / "lookandfeel/contents", base / "contents")
        copy(ASSETS / "logos/svg/symbol.svg", base / "contents/splash/images/symbol.svg")
        meta = json.loads(metadata(Id=ident, Name=c["label"], Description="Official look of Perspicio OS", **{
            "Name[pt_BR]": c["label_pt"], "Description[pt_BR]": "Visual oficial do Perspicio OS"}))
        put(base / "metadata.json", json.dumps({"KPackageStructure": "Plasma/LookAndFeel", **meta, "X-Plasma-APIVersion": "2"},
                                               indent=4, ensure_ascii=False) + "\n")
        put(base / "contents/defaults", (SRC / "lookandfeel/defaults.in").read_text()
            .replace("@SCHEME@", f"Perspicio{key}").replace("@ICONS@", "Perspicio" if key == "Light" else "Perspicio-Dark")
            .replace("@WALLPAPER@", c["wallpaper"]).replace("@ID@", ident))
        previews = SRC / "lookandfeel/previews"
        copy(previews / f"{key.lower()}-preview.png", base / "contents/previews/preview.png")
        copy(previews / f"{key.lower()}-fullscreenpreview.jpg", base / "contents/previews/fullscreenpreview.jpg")
        copy(previews / "splash.png", base / "contents/previews/splash.png")
        put(SHARE / f"color-schemes/Perspicio{key}.colors", colors.scheme(key))


def login_and_boot():
    sddm = SHARE / "sddm/themes/perspicio"
    tree(SRC / "sddm", sddm)
    put(sddm / "metadata.desktop", (SRC / "sddm/metadata.desktop").read_text().replace("@VERSION@", VERSION))
    copy(ASSETS / "logos/svg/logo-horizontal.svg", sddm / "images/logo-horizontal.svg")
    plymouth = SHARE / "plymouth/themes/perspicio"
    tree(SRC / "plymouth", plymouth)
    copy(ASSETS / "logos/png/symbol-512.png", plymouth / "symbol.png")
    png.pill(plymouth / "field.png", 340, 42, 14, (18, 36, 74, 255), (50, 197, 244, 255))
    png.pill(plymouth / "bullet.png", 10, 10, 5, (245, 249, 255, 255), (245, 249, 255, 255))


def command():
    put(ROOT / "usr/bin/perspicio-branding", (SRC / "command/perspicio-branding").read_text().replace("@VERSION@", VERSION))
    (ROOT / "usr/bin/perspicio-branding").chmod(0o755)
    copy(SRC / "session/perspicio-branding.sh", ROOT / "etc/xdg/plasma-workspace/env/perspicio-branding.sh")
    tree(SRC / "xdg", SHARE / "perspicio-branding/xdg")


shutil.rmtree(ROOT, ignore_errors=True)
for step in (wallpapers, brand_icons, icon_themes, plasma_styles, decoration, global_themes, login_and_boot, command):
    step()
print(f"Perspicio Branding {VERSION}: {sum(1 for f in ROOT.rglob('*') if f.is_file())} arquivos em {ROOT}")
