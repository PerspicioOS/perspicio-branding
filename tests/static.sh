#!/bin/sh
# Conferências rápidas da árvore montada (rodam a cada compilação do pacote).
set -e
cd "$(dirname "$0")/.."
fail() { echo "FALHOU: $*" >&2; exit 1; }
R=build/root

for f in src/command/perspicio-branding src/session/*.sh debian/*.postinst debian/*.prerm debian/*.postrm tests/*.sh build-deb.sh; do
    case "$(head -n 1 "$f")" in
        *bash*) bash -n "$f" ;;
        *) sh -n "$f" ;;
    esac || fail "sintaxe de $f"
done
[ "$(cat VERSION)" = "$(sed -n '1s/.*(\(.*\)).*/\1/p' debian/changelog)" ] || fail "VERSION e debian/changelog diferem"

# Os arquivos oficiais não podem mudar, nem no projeto nem no pacote
(cd assets && sha256sum --quiet -c SHA256SUMS) || fail "arquivo oficial alterado"
for w in Dark Light Midnight Pure; do
    cmp "assets/wallpapers/Perspicio-$w.png" "$R/usr/share/wallpapers/Perspicio-$w/contents/images/3840x2160.png" || fail "wallpaper $w"
done
for f in icons/hicolor/scalable/apps/perspicio-os.svg plasma/look-and-feel/org.perspicio.light.desktop/contents/splash/images/symbol.svg; do
    cmp assets/logos/svg/symbol.svg "$R/usr/share/$f" || fail "símbolo em $f"
done
cmp assets/logos/png/symbol-512.png "$R/usr/share/plymouth/themes/perspicio/symbol.png" || fail "símbolo do Plymouth"

python3 - "$R" <<'PY' || fail "arquivos do tema"
import gzip, json, re, sys
from pathlib import Path
from xml.etree import ElementTree
root = Path(sys.argv[1])
for f in root.rglob("metadata.json"):
    json.loads(f.read_text())
for f in [*root.rglob("*.svg"), *root.rglob("*.svgz")]:
    data = f.read_bytes()
    ElementTree.fromstring(gzip.decompress(data) if f.suffix == ".svgz" else data)
for f in root.rglob("*"):
    if f.is_symlink():
        assert f.resolve().exists(), f"link quebrado: {f}"
# Legibilidade: texto e texto secundário sobre os fundos (WCAG AA)
def light(c):
    v = [int(x) / 255 for x in c.split(",")]
    v = [x / 12.92 if x <= .03928 else ((x + .055) / 1.055) ** 2.4 for x in v]
    return .2126 * v[0] + .7152 * v[1] + .0722 * v[2]
def ratio(a, b):
    a, b = sorted((light(a), light(b)), reverse=True)
    return (a + .05) / (b + .05)
for f in root.rglob("*.colors"):
    for name, body in re.findall(r"^\[(Colors:[^\n]+)\]\n([^\[]*)", f.read_text(), re.M):
        k = dict(line.split("=", 1) for line in body.split() if "=" in line)
        for fg in ("ForegroundNormal", "ForegroundInactive", "ForegroundLink"):
            r = ratio(k[fg], k["BackgroundNormal"])
            assert r >= 4.5, f"{f.name} {name} {fg}: contraste {r:.1f}"
PY
echo "Conferências estáticas: OK"
