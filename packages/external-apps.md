# Aplicativos fora das listas pacman/AUR

- ChatGPT Desktop: instalador oficial da OpenAI para Arch e repositório assinado.
- Mailspring: Snap no canal `latest/edge`, sempre acompanhando a versão atual desse canal.
- Node.js/npm: dependências de app registradas em `packages/pacman-extra.txt`; versões atuais dos repositórios no momento da instalação.
- .NET SDK: instalador oficial, canal LTS atual.
- GDScript Formatter: release oficial mais recente para a arquitetura detectada, instalado em `~/.local/bin`.
- Unity CLI: instalado e atualizado pelo Unity Hub.
- Unity Editor: instalar pelo Unity Hub após login/licença; escolher a versão mais recente compatível com os projetos.
- Dynamic Wallpaper: upstream público; o helper baixa somente os arquivos Tokyo quando solicitado.

O manifest **external-install.txt** registra quais apps desta lista estão presentes nesta instalação. Se o ChatGPT, .NET, GDScript Formatter ou os arquivos do Dynamic Wallpaper forem removidos, a próxima sincronização tira o app do manifest e o instalador deixa de reinstalá-lo. Aplicativos que aparecerem em **manual-apps.txt** são descobertos pelo launcher, executável local ou AppImage; o inventário guarda o nome sem versão nem caminho. Antes de automatizar um novo app, confira a fonte oficial e acrescente uma instalação atualizável aqui ou em um helper próprio.
