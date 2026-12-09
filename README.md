# FastFormat

FastFormat recria uma instalação pessoal do Arch Linux: instala os programas atuais, aplica atalhos, teclado, temas e preferências do ambiente Umbriel + Noctalia, e sincroniza o perfil com um repositório público no GitHub.

O perfil atual usa Umbriel como compositor, Noctalia Shell e Noctalia Greeter. Configurações antigas do Hyprland, Waybar, Rofi e wlogout ficam fora do perfil padrão.

As listas guardam nomes de pacotes, sem versões fixas. Pacman, yay, Snap e os instaladores externos buscam as versões disponíveis no momento da instalação.

## Início rápido

1. Instale o Arch com usuário normal e sudo.
2. Clone o repositório público e entre na pasta FastFormat.
3. Execute **./install.sh --profile base** para instalar apps portáveis e aplicar configurações gerais.
4. Execute **./install.sh --profile current** para reproduzir também hardware, serviços e apps externos desta máquina.

O instalador faz backup dos arquivos substituídos em **~/.local/state/fastformat/backups/**. Ele não particiona discos, instala bootloader, remove pacotes nem reinicia.

## Opções do instalador

| Comando | O que faz |
| --- | --- |
| **./install.sh --profile base** | Atualiza o sistema, instala pacman/AUR e aplica configs portáveis; perfil padrão. |
| **./install.sh --profile current** ou **--full** | Acrescenta drivers, serviços, apps externos e configurações específicas desta máquina. |
| **./install.sh --dry-run** | Mostra pacotes, serviços e arquivos que seriam instalados/aplicados sem alterar o sistema. |
| **./install.sh --current-hardware** | Instala o perfil de drivers Intel + NVIDIA deste computador. |
| **./install.sh --services** | Copia a configuração greetd e habilita os serviços listados em system/services.txt. |
| **./install.sh --user-apps** | Instala os apps externos declarados: ChatGPT Desktop oficial, snaps, .NET LTS atual e GDScript Formatter oficial mais recente. |
| **./install.sh --wallpaper** | Baixa do upstream os arquivos Tokyo usados pelo autostart do wallpaper. |
| **./install.sh --full** | Ativa todas as opções acima. |

Unity Hub é instalado como pacote. Unity Editor exige login/licença e deve ser instalado pelo Hub, escolhendo a versão atual compatível com os projetos.

## Sincronização com GitHub

Execute **./scripts/sync.sh** no Arch que deve servir como origem. O comando atualiza inventários pacman/AUR, pacotes de app que estavam marcados como dependências, Snap (incluindo canais não padrão), Flatpak, npm global e instaladores externos; também detecta launchers/AppImages fora do pacman e os registra em **packages/manual-apps.txt**. Ao remover um app, ele sai do respectivo inventário. Se os arquivos de configuração dele também forem removidos do HOME, o snapshot os apaga; se o app deixar a pasta de preferências para trás, ela continua guardada. Novos diretórios de configuração de apps são adicionados e capturados automaticamente, exceto perfis protegidos e dados de sessão. A checagem de credenciais pode bloquear o envio; se passar, o comando faz commit + push para origin.

Use **./scripts/sync.sh --dry-run** para gerar a prévia num diretório temporário. Ele mostra arquivos que entrariam, mudariam ou sairiam, sem mexer no repositório local nem publicar no GitHub.

A sincronização só publica quando você executa o comando; ela não roda em segundo plano. O remoto precisa ser público para servir o perfil do Archinstall, e a CLI do GitHub (gh) precisa estar autenticada.

Para incluir manualmente um diretório que foi protegido, use **./scripts/adopt-config.sh .config/NOME-DO-APP** somente depois de remover credenciais e dados pessoais. Apps desconhecidos podem precisar de uma receita de instalação em **packages/external-apps.md**. Veja **docs/SECURITY.md** para os filtros.

## Configurações incluídas

- Umbriel: atalhos de janela/sessão, teclado US International customizado, touchpad, foco e monitores.
- Noctalia: integrações, painel, launcher e atalhos do centro de controle.
- Temas: GTK, Qt5/Qt6, Kvantum, fontes, cursores e fundos selecionados.
- Aplicativos: Ghostty, LazyVim, Fcitx5, zsh/Starship, Dolphin/KDE, Dunst, Oguri e XSettingsD.
- Preferências selecionadas do GitHub CLI, Mailcraft, Unity Hub e Codex; logins, sessões, caixas de e-mail e bancos de dados ficam fora do snapshot.
- Um helper de wallpaper chamado pelo autostart do Umbriel.

A configuração **config/home/.config/umbriel/outputs.toml** contém os monitores deste computador. O perfil `base` a deixa de fora; o perfil `current` a aplica. Para outro equipamento, gere os monitores com **umbriel outputs**.

## Fontes dos programas

- **packages/pacman.txt**: pacotes dos repositórios configurados.
- **packages/pacman-extra.txt**: apps/dependências de app instalados, mesmo quando pacman os marcou como dependências.
- **packages/aur.txt**: pacotes AUR; yay é preparado pelo instalador.
- **packages/hardware-current.txt**: drivers específicos deste computador.
- **packages/snap.txt**, **packages/flatpak.txt** e **packages/npm-global.txt**: aplicativos e ferramentas desses gerenciadores.
- **packages/snap-channels.txt**: canal de atualização quando diferente de `latest/stable`; não fixa versão.
- **packages/manual-apps.txt**: inventário de aplicativos detectados por launchers, executáveis locais ou AppImage. É um relatório para revisão; a receita de instalação fica descrita em **packages/external-apps.md**.
- **packages/external-install.txt**: apps de instaladores próprios presentes agora; se forem removidos, deixam de ser reinstalados.
- **packages/external-apps.md**: aplicativos que exigem instalação ou login próprio.

Apps fora do pacman/yay também entram no inventário: Snap, Flatpak, npm global, launchers locais, executáveis locais e AppImages. O script de restauração instala as fontes conhecidas; um app desconhecido fica no relatório para que sua origem seja revisada antes de automatizar a instalação. O app ChatGPT Desktop usa o instalador oficial da OpenAI para configurar o repositório assinado e instalar a versão atual. O GDScript Formatter usa o release oficial mais recente. O helper de wallpaper baixa somente o diretório Tokyo do projeto upstream quando solicitado. Nenhum deles fixa uma versão ou commit. O arquivo `lazy-lock.json` do Neovim é preservado como parte das configurações do LazyVim.

## Archinstall

A partir da ISO do Arch, baixe o launcher e execute-o como root:

~~~sh
python3 -c 'from urllib.request import urlretrieve; urlretrieve("https://raw.githubusercontent.com/chrystyan96/FastFormat/main/scripts/archinstall-live.sh", "/tmp/fastformat-archinstall-live.sh")'
bash /tmp/fastformat-archinstall-live.sh
~~~

O launcher baixa a configuração e o perfil Python para /run/fastformat e abre o Archinstall. Em **Profile**, escolha **FastFormat**. O perfil instala os pacotes pacman do inventário atual; ele não preenche disco, credenciais ou usuário. Crie um usuário com sudo para que o restante possa continuar automaticamente.

No primeiro login interativo pelo TTY, o bootstrap clona a branch main e executa ./install.sh --profile current. Ele aplica as configurações e instala AUR e apps externos como usuário normal. É necessário ter rede; se a execução falhar ou for interrompida, tente novamente no próximo login. Após a conclusão, reinicie para carregar Umbriel e Noctalia. O fluxo detalhado está em **docs/ARCHINSTALL.md**.
