# Visual padrão do Perspicio OS na sessão do Plasma (lido pelo startplasma no login).
#
# Só faz algo depois de "sudo perspicio-branding system enable". Acrescenta uma pasta ao fim dos
# caminhos XDG: usuário > /etc/xdg > Perspicio OS > padrões do KDE. Não toca em arquivos do usuário.

if [ -r /etc/perspicio-branding/default-theme ]; then
    read -r _perspicio_theme < /etc/perspicio-branding/default-theme || true
    case "$_perspicio_theme" in
        light|dark)
            for _perspicio_dir in "/usr/share/perspicio-branding/xdg/$_perspicio_theme" /usr/share/perspicio-branding/xdg/common; do
                XDG_CONFIG_DIRS="${XDG_CONFIG_DIRS:-/etc/xdg}"
                case ":$XDG_CONFIG_DIRS:" in
                    *":$_perspicio_dir:"*) ;;
                    *) [ ! -d "$_perspicio_dir" ] || XDG_CONFIG_DIRS="$XDG_CONFIG_DIRS:$_perspicio_dir" ;;
                esac
            done
            export XDG_CONFIG_DIRS ;;
    esac
    unset _perspicio_theme _perspicio_dir
fi
