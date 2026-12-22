#!/bin/bash
# Instalação, atualização e remoção do pacote. ALTERA O SISTEMA: só em contêiner ou chroot
# descartável, como root, sem o perspicio-branding instalado. Uso: tests/lifecycle.sh PACOTE.deb
export LC_ALL=C.UTF-8 DEBIAN_FRONTEND=noninteractive
deb=$(realpath "$1") work=$(mktemp -d) ok=0 bad=0
check() { local name=$1; shift; if "$@"; then ok=$((ok + 1)); echo "  ok      $name"; else bad=$((bad + 1)); echo "  FALHOU  $name"; fi; }
not() { ! "$@"; }
has() { grep -q -- "$2" "$1"; }
run() { "$@" >> "$work/log" 2>&1; }
state() { find /etc -xdev \( -type f -o -type l \) ! -path '/etc/ld.so.cache' -printf '%p %l ' -exec md5sum {} \; 2>/dev/null | sort; }
others() { dpkg --verify 2>/dev/null | grep -v perspicio-branding | sort; }

state > "$work/etc0"; others > "$work/verify0"
sum0=$(ls -1 /boot 2>/dev/null; cat /etc/default/grub 2>/dev/null | md5sum)

echo "Instalação"
check "instala" run dpkg -i "$deb"
check "nenhum arquivo é de outro pacote" bash -c "! dpkg -L perspicio-branding | while read -r f; do [ -d \"\$f\" ] || dpkg -S \"\$f\"; done | grep -v '^perspicio-branding: '"
check "login não muda" not test -e /etc/sddm.conf.d/20-perspicio-branding.conf
check "sessão não muda" bash -c '[ "$(env -i sh -c ". /etc/xdg/plasma-workspace/env/perspicio-branding.sh; echo \$XDG_CONFIG_DIRS")" = "" ]'
check "nenhum serviço, timer ou autostart" bash -c "! dpkg -L perspicio-branding | grep -E 'systemd|autostart|dbus-1|cron'"

echo "Ativação no sistema"
check "ativa" run perspicio-branding system enable dark
check "SDDM usa o tema" bash -c 'perspicio-branding status | grep -q "SDDM.*perspicio"'
check "sessão recebe a camada, por último" bash -c '[ "$(XDG_CONFIG_DIRS=/etc/xdg sh -c ". /etc/xdg/plasma-workspace/env/perspicio-branding.sh; echo \$XDG_CONFIG_DIRS")" = /etc/xdg:/usr/share/perspicio-branding/xdg/dark:/usr/share/perspicio-branding/xdg/common ]'
check "Plymouth usa o tema" bash -c 'perspicio-branding status | grep -q "Plymouth.*perspicio"'
check "ativar de novo é inofensivo" run perspicio-branding system enable dark
check "GRUB intacto" bash -c '[ "$(cat /etc/default/grub 2>/dev/null | md5sum)" = "$1" ]' - "$(echo "$sum0" | tail -n 1)"

echo "Atualização"
printf '[General]\nscheme=light\n' > /usr/share/sddm/themes/perspicio/theme.conf.user
echo '# ajuste do administrador' >> /etc/xdg/plasma-workspace/env/perspicio-branding.sh
dpkg-deb -R "$deb" "$work/new"
sed -i 's/^Version: .*/Version: 0.1.1~teste/' "$work/new/DEBIAN/control"
echo '# mudou na versão nova' >> "$work/new/etc/xdg/plasma-workspace/env/perspicio-branding.sh"
dpkg-deb -b --root-owner-group "$work/new" "$work/new.deb" >/dev/null
check "atualiza" run dpkg --force-confold -i "$work/new.deb"
check "ativação preservada" test "$(cat /etc/perspicio-branding/default-theme)" = dark
check "SDDM continua ativo" test -e /etc/sddm.conf.d/20-perspicio-branding.conf
check "personalização do login preservada" has /usr/share/sddm/themes/perspicio/theme.conf.user scheme=light
check "ajuste do administrador preservado" has /etc/xdg/plasma-workspace/env/perspicio-branding.sh "ajuste do administrador"

echo "Escolha do administrador"
printf '[Theme]\nCurrent=breeze\n' > /etc/sddm.conf.d/kde_settings.conf
perspicio-branding system enable > "$work/out"
check "outro tema de login é respeitado e avisado" has "$work/out" 'kde_settings.conf escolhe o tema "breeze"'
rm /etc/sddm.conf.d/kde_settings.conf

echo "Remoção com o visual ativo"
check "remove" run apt-get remove -y perspicio-branding
check "login volta ao anterior" not test -e /etc/sddm.conf.d/20-perspicio-branding.conf
check "abertura volta à anterior" not test -e /etc/xdg/ksplashrc
check "purga" run apt-get purge -y perspicio-branding
check "nenhum arquivo do tema no sistema" bash -c '! find /usr /etc /var/lib -xdev -iname "*perspicio*" \( -path "*branding*" -o -path "*sddm*" -o -path "*plymouth*" -o -path "*desktoptheme*" -o -path "*look-and-feel*" -o -path "*wallpapers*" -o -path "*kwin*" -o -path "/usr/share/icons/Perspicio*" -o -path "*color-schemes*" \) ! -path "*/build/*" | grep .'
state > "$work/etc1"; others > "$work/verify1"
check "/etc idêntico ao de antes" diff "$work/etc0" "$work/etc1"
check "arquivos dos outros pacotes intactos" diff "$work/verify0" "$work/verify1"

echo; echo "$ok verificações passaram, $bad falharam"
[ "$bad" -eq 0 ] || { tail -n 30 "$work/log"; exit 1; }
