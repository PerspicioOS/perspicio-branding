#!/bin/bash
# Teste destrutivo: somente em ambiente virtualizado descartável.
# Uso: PERSPICIO_DESCARTAVEL=1 bash tests/lifecycle.sh ANTIGO.deb NOVO.deb

set -euo pipefail

if [ "${PERSPICIO_DESCARTAVEL-}" != 1 ] ||
   [ "$(id -u)" != 0 ] ||
   [ "$#" != 2 ]; then
    echo "ABORTADO: argumentos ou autorização inválidos."
    exit 2
fi

if ! systemd-detect-virt --vm --quiet ||
   [ ! -f /etc/perspicio-auditoria-descartavel ]; then
    echo "ABORTADO: ambiente descartável obrigatório."
    exit 2
fi

export LC_ALL=C.UTF-8 DEBIAN_FRONTEND=noninteractive

deb=$(realpath -e "$1") || exit 2
newdeb=$(realpath -e "$2") || exit 2

for pkg in "$deb" "$newdeb"; do
    [ -f "$pkg" ] || exit 2
    [ "$(dpkg-deb -f "$pkg" Package)" = perspicio-branding ] || exit 2
done

oldversion=$(dpkg-deb -f "$deb" Version) || exit 2
newversion=$(dpkg-deb -f "$newdeb" Version) || exit 2

dpkg --compare-versions "$newversion" gt "$oldversion" || {
    echo "ABORTADO: versão nova deve ser superior à antiga."
    exit 2
}

work=$(umask 077; mktemp -d /tmp/perspicio-branding-lifecycle.XXXXXXXX) || exit 2
ok=0
bad=0
n=0

echo "Registros: $work"
echo "Versões: $oldversion -> $newversion"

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
        tail -n 20 "$log"
        echo "Registros preservados em: $work"
        exit 1
    fi
}
not() { ! "$@"; }
has() { grep -q -- "$2" "$1"; }
run() { "$@"; }
state() {
    find /etc -xdev -type f ! -path '/etc/ld.so.cache' \
        -exec sha256sum {} + | sort || return 1

    find /etc -xdev -type l \
        -printf 'LINK %p -> %l\n' | sort || return 1
}

ownership() {
    local files f owner
    files=$(dpkg -L perspicio-branding) || return 1

    while IFS= read -r f; do
        [ -d "$f" ] && continue
        owner=$(dpkg -S -- "$f") || return 1
        printf '%s\n' "$owner"
        [ "$owner" = "perspicio-branding: $f" ] || return 1
    done <<< "$files"
}

no_services() {
    local files
    files=$(dpkg -L perspicio-branding) || return 1
    if grep -E 'systemd|autostart|dbus-1|cron' <<< "$files"; then
        return 1
    else
        [ "$?" -eq 1 ]
    fi
}

others() {
    dpkg --verify | awk '!/perspicio-branding/' | sort
}

if dpkg-query -W perspicio-branding >/dev/null 2>&1; then
    echo "ABORTADO: Branding instalado ou com resíduos no dpkg."
    exit 2
fi

for f in /etc/perspicio-branding \
         /etc/sddm.conf.d/20-perspicio-branding.conf \
         /etc/sddm.conf.d/kde_settings.conf \
         /etc/xdg/ksplashrc \
         /usr/share/sddm/themes/perspicio; do
    if [ -e "$f" ] || [ -L "$f" ]; then
        echo "ABORTADO: configuração preexistente: $f"
        exit 2
    fi
done

audit=$(dpkg --audit) || exit 2
if [ -n "$audit" ]; then
    printf '%s\n' "$audit"
    exit 2
fi

state > "$work/etc0" || exit 2
others > "$work/verify0" || exit 2
grub0=$(sha256sum /etc/default/grub)

command -v plymouth-set-default-theme >/dev/null
command -v sddm >/dev/null

plymouth0=$(plymouth-set-default-theme)
[ -n "$plymouth0" ]

echo "Plymouth inicial: $plymouth0"

echo "Instalação"
check "instala" run dpkg -i "$deb"
check "versão antiga instalada" test "$(dpkg-query -W -f='${Version}|${Status}' perspicio-branding)" = "$oldversion|install ok installed"

check "nenhum arquivo é de outro pacote" ownership
check "login não muda" not test -e /etc/sddm.conf.d/20-perspicio-branding.conf
check "sessão não muda" bash -c '[ "$(env -i sh -c ". /etc/xdg/plasma-workspace/env/perspicio-branding.sh; echo \$XDG_CONFIG_DIRS")" = "" ]'
check "nenhum serviço, timer ou autostart" no_services

echo "Ativação no sistema"
check "ativa" run perspicio-branding system enable dark
check "SDDM usa o tema" bash -c 'perspicio-branding status | grep "SDDM.*perspicio"'
check "sessão recebe a camada, por último" bash -c '[ "$(XDG_CONFIG_DIRS=/etc/xdg sh -c ". /etc/xdg/plasma-workspace/env/perspicio-branding.sh; echo \$XDG_CONFIG_DIRS")" = /etc/xdg:/usr/share/perspicio-branding/xdg/dark:/usr/share/perspicio-branding/xdg/common ]'
check "Plymouth usa o tema" bash -c 'perspicio-branding status | grep "Plymouth.*perspicio"'
check "ativar de novo é inofensivo" run perspicio-branding system enable dark
check "GRUB intacto" bash -o pipefail -c '[ "$(sha256sum /etc/default/grub)" = "$1" ]' - "$grub0"

echo "Atualização"
printf '[General]\nscheme=light\n' > /usr/share/sddm/themes/perspicio/theme.conf.user
echo '# ajuste do administrador' >> /etc/xdg/plasma-workspace/env/perspicio-branding.sh
check "atualiza" run dpkg --force-confold -i "$newdeb"
check "versão nova instalada" test "$(dpkg-query -W -f='${Version}|${Status}' perspicio-branding)" = "$newversion|install ok installed"
check "ativação preservada" test "$(cat /etc/perspicio-branding/default-theme)" = dark
check "SDDM continua ativo" test -e /etc/sddm.conf.d/20-perspicio-branding.conf
check "personalização do login preservada" has /usr/share/sddm/themes/perspicio/theme.conf.user scheme=light
check "ajuste do administrador preservado" has /etc/xdg/plasma-workspace/env/perspicio-branding.sh "ajuste do administrador"

echo "Escolha do administrador"
printf '[Theme]\nCurrent=breeze\n' > /etc/sddm.conf.d/kde_settings.conf
perspicio-branding system enable dark > "$work/out"
check "outro tema de login é respeitado e avisado" has "$work/out" 'kde_settings.conf escolhe o tema "breeze"'
rm /etc/sddm.conf.d/kde_settings.conf

echo "Remoção com o visual ativo"
check "remove" run apt-get remove -y perspicio-branding
check "login volta ao anterior" not test -e /etc/sddm.conf.d/20-perspicio-branding.conf
check "abertura volta à anterior" not test -e /etc/xdg/ksplashrc
check "purga" run apt-get purge -y perspicio-branding
check "Plymouth restaurado" test "$(plymouth-set-default-theme)" = "$plymouth0"

audit=$(dpkg --audit)
check "dpkg sem inconsistências" test -z "$audit"

check "GRUB permanece intacto" bash -o pipefail -c '[ "$(sha256sum /etc/default/grub)" = "$1" ]' - "$grub0"

residues=$(find /usr /etc /var/lib -xdev -iname "*perspicio*" \( -path "*branding*" -o -path "*sddm*" -o -path "*plymouth*" -o -path "*desktoptheme*" -o -path "*look-and-feel*" -o -path "*wallpapers*" -o -path "*kwin*" -o -path "/usr/share/icons/Perspicio*" -o -path "*color-schemes*" \) ! -path "*/build/*")
check "nenhum arquivo do tema no sistema" test -z "$residues"
state > "$work/etc1"; others > "$work/verify1"
check "/etc idêntico ao de antes" diff "$work/etc0" "$work/etc1"
check "arquivos dos outros pacotes intactos" diff "$work/verify0" "$work/verify1"

echo; echo "$ok verificações passaram, $bad falharam"
[ "$bad" -eq 0 ]
