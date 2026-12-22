#!/bin/bash
# Testa ativação, efeitos e reversão dentro de uma sessão do Plasma.
# Muda e restaura o visual do usuário atual: use um usuário de testes.
ok=0 bad=0
check() { local name=$1; shift; if "$@"; then ok=$((ok + 1)); echo "  ok      $name"; else bad=$((bad + 1)); echo "  FALHOU  $name"; fi; }
is() { [ "$(kreadconfig6 --file "$1" --group "$2" --key "$3")" = "$4" ] || { echo "          $1/$3 = $(kreadconfig6 --file "$1" --group "$2" --key "$3") (esperado: $4)"; false; }; }
blur() { dbus-send --session --print-reply --dest=org.kde.KWin /Effects org.kde.kwin.Effects.isEffectLoaded string:blur | grep -q "boolean $1"; }
applets=~/.config/plasma-org.kde.plasma.desktop-appletsrc
state=~/.local/state/perspicio-branding
[ ! -e "$state/before" ] || { echo "Rode antes: perspicio-branding revert"; exit 2; }
export XDG_CONFIG_DIRS=$HOME/.config/kdedefaults:${XDG_CONFIG_DIRS:-/etc/xdg}

echo "Preferências anteriores do usuário (não são as do Breeze)"
plasma-apply-colorscheme BreezeDark >/dev/null
kwriteconfig6 --notify --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnLeft XIA
kwriteconfig6 --notify --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnRight H
kwriteconfig6 --file kwinrc --group Desktops --key Number 3
sleep 2; cp "$applets" /tmp/before-applets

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
perspicio-branding effects off >/dev/null; sleep 2
check "estilo sem transparência" is plasmarc Theme name perspicio-solid
check "desfoque desligado" is kwinrc Plugins blurEnabled false
check "desfoque descarregado" blur false
check "animações desligadas" is kdeglobals KDE AnimationDurationFactor 0
perspicio-branding effects on >/dev/null; sleep 2
check "estilo de vidro de volta" is plasmarc Theme name perspicio
check "animações de volta" is kdeglobals KDE AnimationDurationFactor ""

echo "Reversão"
kwriteconfig6 --notify --file kdeglobals --group Icons --key Theme breeze-dark    # escolha feita depois de aplicar
perspicio-branding revert >/dev/null; sleep 7
check "tema global anterior" test "$(kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage --default org.kde.breeze.desktop)" = org.kde.breeze.desktop
check "cores anteriores" is kdeglobals General ColorScheme BreezeDark
check "escolha feita depois é mantida" is kdeglobals Icons Theme breeze-dark
check "estilo anterior" is plasmarc Theme name default
check "decoração anterior" is kwinrc org.kde.kdecoration2 theme Breeze
check "botões anteriores (esquerda)" is kwinrc org.kde.kdecoration2 ButtonsOnLeft XIA
check "botões anteriores (direita)" is kwinrc org.kde.kdecoration2 ButtonsOnRight H
check "configuração alheia intacta" is kwinrc Desktops Number 3
check "painel anterior" bash -c "diff <(grep -E '^(plugin|launchers|icon)=' /tmp/before-applets | sort) <(grep -E '^(plugin|launchers|icon)=' '$applets' | sort)"
check "painel em execução" bash -c "dbus-send --session --print-reply --dest=org.freedesktop.DBus / org.freedesktop.DBus.NameHasOwner string:org.kde.plasmashell | grep -q true"
check "nenhum resíduo de estado" test ! -e "$state"
check "nenhuma menção restante" bash -c "! grep -rliE 'perspicio' ~/.config --include='*rc' --include=kdeglobals"
echo; echo "$ok verificações passaram, $bad falharam"
[ "$bad" -eq 0 ]
