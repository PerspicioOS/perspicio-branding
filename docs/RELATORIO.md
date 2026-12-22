# Relatório — Perspicio Branding 0.1.0

22/12/2026. O pacote tem 15,4 MB e ocupa 15,9 MB instalado, quase tudo dos wallpapers em 4K.

## Ambiente

Os espelhos do Debian não são acessíveis de onde o pacote foi feito. Os testes usaram **Ubuntu 25.04 com Plasma 6.3.4, Qt 6.8.3 e SDDM 0.21 (Qt 6)**, versões próximas às do Debian 13, com Fine 0.1.5, Vox 0.1.1, PStore 0.1.2, PConfig 0.1.1, Perspicio UI 0.1.1 e perspicio-defaults 0.1.0 do repositório oficial.

## Resultados

| Teste | Resultado |
|---|---|
| Ativação, efeitos e reversão na sessão (`session.sh`) | 29 de 29 em X11 e 29 de 29 em Wayland |
| Instalação, atualização, remoção e purga (`lifecycle.sh`) | 24 de 24; `/etc` e os arquivos de outros pacotes ficam idênticos |
| Primeiro login de um usuário novo | Tema, painel, favoritos e tela de abertura corretos |
| Máquina virtual QEMU | Plymouth no initramfs, SDDM com senha e botões de energia, sessão X11 completa |
| Tela de login | Claro e escuro, 1024×600 a 1920×1080, senha errada, vários usuários, teclado virtual, renderização sem OpenGL |
| Plymouth | Animação, mensagens, atualização e senha de disco cifrado |
| Tela de bloqueio | Aparência e digitação, em modo de teste |
| Arquivos oficiais | Idênticos aos do ZIP (SHA-256) |

## Consumo (1366×768, OpenGL por software)

| | Breeze | Perspicio | Efeitos desligados |
|---|---|---|---|
| plasmashell (PSS) | 240 MiB | 242 MiB | 246 MiB |
| KWin (PSS) | 125 MiB | 160 MiB | 156 MiB |
| CPU em repouso (plasmashell + KWin) | 0,6% | 0,7% | 0,65% |

Os 35 MiB a mais no KWin são da decoração em QML, que acompanha as cores do sistema e tem os botões iguais aos dos aplicativos. Uma decoração compilada em C++ reduziria isso.

## Não testado

- Debian 13 real e o Dell Latitude 3400.
- **Wayland com OpenGL.** No QEMU usado aqui, sem KVM, o KWin Wayland congela em tela preta, **também sem o Perspicio Branding**. Em Wayland foram testadas as funções; o desfoque foi conferido em X11.
- A ferramenta `plymouth-set-default-theme` do Debian: o teste usou uma imitação. No Ubuntu, a troca é por `update-alternatives`.
- Bloqueio e desbloqueio com a senha real, vários monitores e telas de alta densidade.

## Limitações

- **Plymouth:** exige `splash` na inicialização (veja o README); o GRUB não foi alterado.
- **Tela de bloqueio:** usa a interface do KDE com o wallpaper Perspicio Dark. No Plasma 6.3, trocar essa interface exigiria substituir todo o pacote da área de trabalho, e ela perderia as correções de segurança do KDE.
- **Cantos das janelas:** os aplicativos do KDE têm os cantos superiores arredondados e os inferiores retos. A barra de título deles é opaca.
- **Ícones:** pastas e símbolo do sistema são próprios; o restante vem do Breeze.
- **Desfoque:** o KWin o desliga sem aceleração de vídeo, comum em máquinas virtuais. O tema passa a 95% de opacidade.
- **QEMU sem KVM e com `-cpu max`:** a tela de login caiu com falha no llvmpipe, o OpenGL por software. Com `-cpu Nehalem` funcionou. Com KVM não foi testado.
- **Troca claro/escuro pelo PConfig:** o PConfig aplica só o esquema de cores; cores, painel e decoração acompanham. Para trocar também wallpaper e ícones, use `perspicio-branding apply`.
- **Remover o pacote sem reverter:** a sessão abre com o Breeze, mas o menu fica sem ícone até a pessoa escolher outro tema.
