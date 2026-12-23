#!/bin/bash
# Testa ativação, efeitos e reversão dentro de uma sessão do Plasma.
# Muda e restaura o visual do usuário atual: use um usuário de testes.
set -euo pipefail

if [ "${PERSPICIO_DESCARTAVEL-}" != 1 ] ||
   [ "$(id -u)" -eq 0 ] ||
   [ "$(hostname)" != perspicio-teste ] ||
   [ "$(id -un)" != perspicio ] ||
   ! systemd-detect-virt --vm --quiet ||
   [ ! -f /etc/perspicio-auditoria-descartavel ]; then
    echo "ABORTADO: sessão descartável obrigatória."
    exit 2
fi

if [ -z "${WAYLAND_DISPLAY-}${DISPLAY-}" ] ||
   [ "${XDG_CURRENT_DESKTOP-}" != KDE ]; then
    echo "ABORTADO: execute dentro da sessão gráfica do KDE."
    exit 2
fi

work=$(umask 077; mktemp -d /tmp/perspicio-branding-session.XXXXXXXX)
ok=0
bad=0
n=0

echo "Registros: $work"

check() {
    n=$((n + 1))
    local name=$1 log="$work/test-$n.log"
    shift
    if "$@" >"$log" 2>&1; then
        ok=$((ok + 1))
        echo "  ok      $name"
    else
        bad=$((bad + 1))
        echo "  FALHOU  $name"
        cat "$log"
        echo "Registros preservados em: $work"
        exit 1
    fi
}
is() {
    local actual
    actual=$(kreadconfig6 --file "$1" --group "$2" --key "$3") || return 1
    printf 'Atual: %s | Esperado: %s\n' "$actual" "$4"
    [ "$actual" = "$4" ]
}

panel_matches() {
    grep -E '^(plugin|launchers|icon)=' "$work/before-applets" |
        sort > "$work/panel-before" || return 1

    grep -E '^(plugin|launchers|icon)=' "$applets" |
        sort > "$work/panel-after" || return 1

    diff "$work/panel-before" "$work/panel-after"
}

panel_running() {
    dbus-send --session --print-reply \
        --dest=org.freedesktop.DBus / \
        org.freedesktop.DBus.NameHasOwner \
        string:org.kde.plasmashell |
        grep 'boolean true'
}

no_residues() {
    local rc=0
    grep -rliE 'perspicio' "$HOME/.config" \
        --include='*rc' --include=kdeglobals || rc=$?
    [ "$rc" -eq 1 ]
}

blur() { dbus-send --session --print-reply --dest=org.kde.KWin /Effects org.kde.kwin.Effects.isEffectLoaded string:blur | grep "boolean $1"; }
applets=~/.config/plasma-org.kde.plasma.desktop-appletsrc
state=~/.local/state/perspicio-branding
[ ! -e "$state/before" ] || { echo "Rode antes: perspicio-branding revert"; exit 2; }
export XDG_CONFIG_DIRS=$HOME/.config/kdedefaults:${XDG_CONFIG_DIRS:-/etc/xdg}

echo "Preferências anteriores do usuário (não são as do Breeze)"
plasma-apply-colorscheme BreezeDark >/dev/null
kwriteconfig6 --notify --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnLeft XIA
kwriteconfig6 --notify --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnRight H
kwriteconfig6 --file kwinrc --group Desktops --key Number 3
sleep 2
cp "$applets" "$work/before-applets"

theme0=$(kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage --default org.kde.breeze.desktop)
style0=$(kreadconfig6 --file plasmarc --group Theme --key name)
decoration0=$(kreadconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme)
colors0=$(kreadconfig6 --file kdeglobals --group General --key ColorScheme)

printf '%s\n' "$theme0" "$style0" "$decoration0" "$colors0" > "$work/preferences-before"


echo "Ativação"
perspicio-branding apply light >/dev/null; sleep 5
check "tema global" is kdeglobals KDE LookAndFeelPackage org.perspicio.light.desktop
check "cores claras" is kdeglobals General ColorScheme PerspicioLight
check "ícones" is kdeglobals Icons Theme Perspicio
check "estilo do Plasma" is plasmarc Theme name perspicio
check "decoração" is kwinrc org.kde.kdecoration2 theme kwin4_decoration_qml_perspicio
check "ordem dos botões" is kwinrc org.kde.kdecoration2 ButtonsOnRight IAX
check "painel com o símbolo oficial" grep -q '^icon=perspicio-os' "$applets"
check "painel com os aplicativos" grep -q '^launchers=applications:fine.desktop,applications:vox.desktop,applications:pstore.desktop,applications:pconfig.desktop' "$applets"
check "configuração alheia intacta" is kwinrc Desktops Number 3
perspicio-branding apply dark >/dev/null; sleep 4
check "troca para o escuro" is kdeglobals General ColorScheme PerspicioDark
check "o estado anterior não foi trocado" grep -q 'ColorScheme|BreezeDark' "$state/before"

echo "Efeitos"

animation0=$(kreadconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor)
blur0=$(kreadconfig6 --file kwinrc --group Plugins --key blurEnabled)

perspicio-branding effects off >/dev/null; sleep 2
check "estilo sem transparência" is plasmarc Theme name perspicio-solid
check "desfoque desligado" is kwinrc Plugins blurEnabled false
check "desfoque descarregado" blur false
check "animações desligadas" is kdeglobals KDE AnimationDurationFactor 0
perspicio-branding effects on >/dev/null; sleep 2
check "estilo de vidro de volta" is plasmarc Theme name perspicio
check "animações de volta" is kdeglobals KDE AnimationDurationFactor "$animation0"
check "preferência de desfoque restaurada" is kwinrc Plugins blurEnabled "$blur0"

echo "Reversão"
kwriteconfig6 --notify --file kdeglobals --group Icons --key Theme breeze-dark    # escolha feita depois de aplicar
perspicio-branding revert >/dev/null; sleep 7
check "tema global anterior" test "$(kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage --default org.kde.breeze.desktop)" = "$theme0"
check "cores anteriores" is kdeglobals General ColorScheme "$colors0"
check "escolha feita depois é mantida" is kdeglobals Icons Theme breeze-dark
check "estilo anterior" is plasmarc Theme name "$style0"
check "decoração anterior" is kwinrc org.kde.kdecoration2 theme "$decoration0"
check "botões anteriores (esquerda)" is kwinrc org.kde.kdecoration2 ButtonsOnLeft XIA
check "botões anteriores (direita)" is kwinrc org.kde.kdecoration2 ButtonsOnRight H
check "configuração alheia intacta" is kwinrc Desktops Number 3
check "painel anterior" panel_matches
check "painel em execução" panel_running
check "nenhum resíduo de estado" test ! -e "$state"
check "nenhuma menção restante" no_residues
echo; echo "$ok verificações passaram, $bad falharam"
[ "$bad" -eq 0 ]
