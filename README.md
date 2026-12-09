# FastFormat

FastFormat recria uma instalação pessoal do Arch Linux: instala os programas atuais, aplica atalhos, teclado, temas e preferências do ambiente Umbriel + Noctalia, e sincroniza o perfil com um repositório privado no GitHub.

O perfil atual usa Umbriel como compositor, Noctalia Shell e Noctalia Greeter. Configurações antigas do Hyprland, Waybar, Rofi e wlogout ficam fora do perfil padrão.

As listas guardam nomes de pacotes, sem versões fixas. Pacman, yay, Snap, NVM e o instalador .NET buscam as versões disponíveis no momento da instalação.

## Início rápido

1. Instale o Arch com usuário normal e sudo.
2. Clone o repositório privado e entre na pasta FastFormat.
3. Execute **./install.sh** para instalar pacotes e aplicar configurações de usuário.
4. Execute **./install.sh --full** para reproduzir também drivers, serviços e ferramentas externas deste computador.

O instalador faz backup dos arquivos substituídos em **~/.local/state/fastformat/backups/**. Ele não particiona discos, instala bootloader, remove pacotes nem reinicia.

## Opções do instalador

| Comando | O que faz |
| --- | --- |
| **./install.sh** | Atualiza o sistema, instala pacman/AUR e aplica configs autorizadas. |
| **./install.sh --current-hardware** | Instala o perfil de drivers Intel + NVIDIA deste computador. |
| **./install.sh --services** | Copia a configuração greetd e habilita os serviços listados em system/services.txt. |
| **./install.sh --user-apps** | Instala apps externos: ChatGPT Desktop oficial, snaps, Node estável atual via NVM, .NET LTS atual e GDScript Formatter oficial mais recente. |
| **./install.sh --wallpaper** | Baixa do upstream os arquivos Tokyo usados pelo autostart do wallpaper. |
| **./install.sh --full** | Ativa todas as opções acima. |

Unity Hub é instalado como pacote. Unity Editor exige login/licença e deve ser instalado pelo Hub, escolhendo a versão atual compatível com os projetos.

## Sincronização com GitHub

Execute **./scripts/sync.sh** no Arch que deve servir como origem. O comando atualiza inventários pacman/AUR, Snap (incluindo canais não padrão), Flatpak e npm global; também detecta launchers/AppImages fora do pacman e os registra em **packages/manual-apps.txt**. Captura alterações nos caminhos autorizados, mostra diretórios de configuração novos fora da allowlist, bloqueia padrões comuns de credenciais e faz commit + push para origin.

A sincronização só publica quando você executa o comando; ela não roda em segundo plano. O remoto precisa ser privado e a CLI do GitHub (gh) precisa estar autenticada.

Para incluir um aplicativo novo, revise os arquivos e execute **./scripts/adopt-config.sh .config/NOME-DO-APP**. Perfis de navegador, GitHub CLI, Unity Hub, correio, dados do Codex e outros diretórios protegidos não podem ser adotados. Veja **docs/SECURITY.md**.

## Configurações incluídas

- Umbriel: atalhos de janela/sessão, teclado US International customizado, touchpad, foco e monitores.
- Noctalia: integrações, painel, launcher e atalhos do centro de controle.
- Temas: GTK, Qt5/Qt6, Kvantum, fontes, cursores e fundos selecionados.
- Aplicativos: Ghostty, Neovim, Fcitx5, zsh e Starship.
- Um helper de wallpaper chamado pelo autostart do Umbriel.

A configuração **config/home/.config/umbriel/outputs.toml** contém os monitores deste computador. Em outro equipamento, ajuste com **umbriel outputs**.

## Fontes dos programas

- **packages/pacman.txt**: pacotes dos repositórios configurados.
- **packages/aur.txt**: pacotes AUR; yay é preparado pelo instalador.
- **packages/hardware-current.txt**: drivers específicos deste computador.
- **packages/snap.txt**, **packages/flatpak.txt** e **packages/npm-global.txt**: aplicativos e ferramentas desses gerenciadores.
- **packages/snap-channels.txt**: canal de atualização quando diferente de `latest/stable`; não fixa versão.
- **packages/manual-apps.txt**: inventário de aplicativos detectados por launchers, executáveis locais ou AppImage. É um relatório para revisão; a receita de instalação fica descrita em **packages/external-apps.md**.
- **packages/external-apps.md**: aplicativos que exigem instalação ou login próprio.

Apps fora do pacman/yay também entram no inventário: Snap, Flatpak, npm global, launchers locais, executáveis locais e AppImages. O script de restauração instala as fontes conhecidas; um app desconhecido fica no relatório para que sua origem seja revisada antes de automatizar a instalação. O app ChatGPT Desktop usa o instalador oficial da OpenAI para configurar o repositório assinado e instalar a versão atual. O GDScript Formatter usa o release oficial mais recente. O helper de wallpaper baixa somente o diretório Tokyo do projeto upstream quando solicitado. Nenhum deles fixa uma versão ou commit.

## Archinstall

A integração direta é viável para preparar o sistema base e chamar um bootstrap no pós-instalação. A avaliação está em **docs/ARCHINSTALL.md**. Essa integração ainda não foi implementada.
