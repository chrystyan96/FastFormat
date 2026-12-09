# Configurações e instalação

## Ambiente gráfico

A sessão salva é Umbriel com Noctalia Shell e Noctalia Greeter. Umbriel controla janelas, teclas, áreas de trabalho, entrada e monitores. Noctalia controla painel, launcher e integrações.

Atalhos principais:

- Mod+T: Ghostty
- Mod+F: Dolphin
- Mod+B: Firefox
- Mod+C: ChatGPT
- Mod+U: Unity Hub
- Mod+E: Mailspring
- Mod+Space: launcher Noctalia
- Mod+Q: fechar janela
- Mod+Shift+Q: sair da sessão
- Mod+setas: mudar foco
- Mod+Shift+setas: mover janela
- Mod+1..0: áreas de trabalho 1 a 10
- Teclas de mídia: volume, microfone e controle de mídia Noctalia

A configuração completa está em **config/home/.config/umbriel/config.toml.template**. As preferências de painel/runner do Noctalia também são capturadas.

## Teclado

Umbriel usa us(intl) com custom:us_intl_quotes, taxa de repetição 25 e atraso 300 ms. A regra de XKB está em **config/home/.config/xkb**. O perfil e as preferências do Fcitx5 ficam em **config/home/.config/fcitx5**.

## Temas

GTK, Qt e Kvantum selecionam tema escuro, cores Catppuccin, ícones Tela e JetBrains Mono Nerd Font. Fontes e pacotes de tema aparecem nas listas de programas.

Os fundos selecionados em **.config/assets/backgrounds** são copiados. Os layouts de monitor podem precisar de ajuste em outro equipamento.

## Outros aplicativos

O snapshot também inclui configurações do Ghostty, Zsh/Starship, LazyVim, Dolphin/KDE, Dunst, Oguri, XSettingsD e preferências seguras do GitHub CLI, Mailcraft, Unity Hub e Codex. Diretórios novos de apps em **~/.config** entram automaticamente na allowlist durante `sync`, exceto diretórios protegidos ou antigos do desktop anterior.

O lockfile do LazyVim é mantido como configuração do editor. O pacote Neovim e os outros apps continuam sem versões fixas.

Se uma origem allowlisted for apagada do HOME, a próxima captura remove seus arquivos do snapshot. Desinstalar apenas o app preserva as preferências que o próprio desinstalador deixou no HOME.

## Aplicar e desfazer

**./scripts/apply-configs.sh --dry-run** mostra os destinos. **./scripts/apply-configs.sh** copia os arquivos e guarda a versão substituída em backups. Para reverter um arquivo, copie sua cópia do backup para o caminho original.

O perfil `base` não aplica o layout de monitores da origem. O perfil `current` inclui esse layout junto com drivers e serviços atuais.

A aplicação não apaga arquivos que não façam parte do perfil FastFormat.
