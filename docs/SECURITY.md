# Privacidade da sincronização

FastFormat sincroniza os caminhos de **config/allowlist.txt** e adiciona automaticamente diretórios novos de apps em **~/.config** depois de filtrar nomes protegidos. Preferências selecionadas do GitHub CLI, Unity Hub, Mailcraft e Codex entram; arquivos de autenticação e contas, licenças Unity, perfis de navegador, mensagens de e-mail, histórico, bancos de dados, caches, tokens, cookies, chaves SSH/GPG e arquivos .env ficam fora do snapshot.

O comando de sincronização captura automaticamente diretórios novos que não estejam na lista protegida e mantém inventários dos apps detectados. Quando uma origem de configuração allowlisted desaparece do HOME, sua cópia no snapshot é removida; uma pasta de preferências deixada por um app desinstalado continua sincronizada até ser apagada localmente. O inventário de launchers/AppImages inclui nomes de apps, sem caminhos locais. O sync ignora nomes de arquivos associados a credenciais, verifica padrões de chaves privadas, tokens e valores típicos de API, e exige que o remoto GitHub esteja privado.

A checagem automática bloqueia commit e push quando encontra padrões de credenciais. Diretórios sensíveis continuam fora da captura mesmo se aparecerem em uma instalação nova; revise os filtros antes de incluir qualquer um deles manualmente.

Não adicione senhas, tokens GitHub, chaves privadas, configurações de Wi-Fi ou credenciais de serviços. Credenciais do Archinstall também devem ficar em arquivo local fora do Git.

O inventário revela programas instalados e preferências do desktop; mantenha este repositório privado.

`./scripts/sync.sh --dry-run` faz a captura em uma cópia temporária do repositório e apresenta a lista de alterações sem gravar no checkout ou enviar ao GitHub.
