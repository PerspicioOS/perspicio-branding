# Perspicio Branding

Identidade visual do Perspicio OS para o Debian 13 com KDE Plasma 6.3. Usa só os mecanismos do próprio Plasma, do SDDM e do Plymouth: nenhum serviço residente e nenhum arquivo do Debian ou do KDE substituído.

**Instalar o pacote não muda a aparência.** O comando `perspicio-branding` ativa e desfaz tudo.

## Ativar

```sh
sudo apt install ./perspicio-branding_0.1.1_all.deb

# Para o seu usuário, em um terminal dentro da sessão do Plasma (sem sudo)
perspicio-branding apply light      # ou dark; --keep-panel mantém o seu painel

# Para o computador: novos usuários, tela de login e Plymouth
sudo perspicio-branding system enable light     # ou dark; --no-plymouth pula a inicialização
```

`apply` troca o painel e a área de trabalho pelos do Perspicio OS e guarda os anteriores.

## Reverter

```sh
perspicio-branding revert                   # cada usuário, dentro da sessão
sudo perspicio-branding system disable      # login, Plymouth e padrão de novos usuários
sudo apt purge perspicio-branding
```

`revert` devolve o visual e o painel de antes e mantém o que você mudou depois de aplicar. O painel do Perspicio fica copiado em `~/.local/state/perspicio-branding-panel-*`. Rode-o **antes** de remover o pacote; se esquecer, escolha o tema Breeze em Configurações do sistema → Temas globais.

## Computadores modestos

```sh
perspicio-branding effects off      # sem transparência, desfoque e animações
perspicio-branding effects on
```

Sem aceleração de vídeo, o KWin desliga o desfoque sozinho e o tema passa a fundos com 95% de opacidade.

## Animação de inicialização

O Plymouth só aparece com o parâmetro `splash`, que o Debian não usa por padrão. Este pacote não altera o GRUB. Para testar uma vez: no menu do GRUB, tecle `e`, acrescente `splash` ao fim da linha que começa com `linux` e tecle `Ctrl+X`. Se a máquina virtual tiver console serial (`console=ttyS0`), acrescente também `plymouth.ignore-serial-consoles`.

## Quem decide o visual

Usuário → administrador (`/etc/xdg`) → Perspicio OS → KDE. O tema entra em uma camada XDG no fim da lista, ao lado da camada do Perspicio Core, sem tocar nela. `system enable` cria apenas:

| Arquivo | Função |
|---|---|
| `/etc/perspicio-branding/` | Tema padrão e cópia do estado anterior do Plymouth |
| `/etc/sddm.conf.d/20-perspicio-branding.conf` | Tema de login |
| `/etc/xdg/ksplashrc` | Tela de abertura, só se o arquivo não existir |

No Debian, o tema do Plymouth é escolhido pela ferramenta oficial `plymouth-set-default-theme`, que grava em `/etc/plymouth/plymouthd.conf`; o conteúdo anterior é guardado e restaurado. A imagem de inicialização (initramfs) é refeita ao ativar e ao desativar.

Para mudar a tela de login (tema claro, outra imagem, sem desfoque), crie `/usr/share/sddm/themes/perspicio/theme.conf.user`; as opções estão em `theme.conf`.

## Código

| Pasta | Conteúdo |
|---|---|
| `assets/` | Logotipos e wallpapers oficiais, sem alteração (`SHA256SUMS` é conferido a cada compilação); `wallpapers-1080/` tem cópias reduzidas |
| `tools/` | Gerador de cores, estilo do Plasma e ícones; os valores visuais estão em `tokens.py`, tirados da Perspicio UI |
| `src/` | Decoração, tema global, SDDM, Plymouth, comando e camada de sessão |
| `tests/` | `static.sh` (a cada compilação), `session.sh` (na sessão de um usuário de testes) e `lifecycle.sh` (só em contêiner descartável) |

Compilar no Debian 13: `./build-deb.sh`. O pacote sai na pasta acima.

## Licença

MIT, © 2026 Perspicio OS. Nenhum código de terceiros foi copiado: Breeze, Plasma, KWin, SDDM e Plymouth são usados como dependências, cada um com sua licença.
