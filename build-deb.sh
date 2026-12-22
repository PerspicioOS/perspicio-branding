#!/bin/sh
# Gera o pacote .deb do Perspicio Branding (rodar dentro da pasta do projeto, no Debian 13).
set -e
cd "$(dirname "$0")"

# Evita erro de "relógio" quando o zip veio de outro computador
find . -type f -not -path './.git/*' -exec touch {} +

dpkg -s build-essential debhelper python3 >/dev/null 2>&1 || sudo apt install -y build-essential debhelper python3

dpkg-buildpackage -us -uc -b

echo
echo "Pronto! O pacote está na pasta acima:"
ls -1 "../perspicio-branding_$(dpkg-parsechangelog -S Version)_all.deb"
