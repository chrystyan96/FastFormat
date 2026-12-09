# Privacidade e publicação

O repositório FastFormat é público. O inventário revela programas instalados; os arquivos versionados também mostram preferências do desktop, atalhos, layout de monitores e configurações de aplicativos. A sincronização publica essas alterações no GitHub.

FastFormat captura os caminhos listados em **config/allowlist.txt** e adiciona diretórios novos de aplicativos em **~/.config** após filtrar nomes protegidos. Arquivos de autenticação e contas, licenças Unity, perfis de navegador, mensagens de e-mail, histórico, bancos de dados, caches, tokens, cookies, chaves SSH/GPG e arquivos **.env** ficam fora do snapshot. O inventário de launchers/AppImages registra nomes de aplicativos, sem caminhos locais.

O scanner bloqueia commit e push quando encontra padrões de chaves privadas, tokens e valores típicos de API. Esses filtros reduzem riscos comuns, mas não tornam configurações ou inventários anônimos nem garantem que todo dado sensível seja detectado. Revise o diff de **./scripts/sync.sh --dry-run** antes de publicar mudanças novas.

Não adicione senhas, tokens GitHub, chaves privadas, configurações de Wi-Fi ou credenciais de serviços. Credenciais do Archinstall devem permanecer em arquivo local fora do Git.

Quando a origem de uma configuração allowlisted desaparece do HOME, sua cópia do snapshot é removida. Se o aplicativo deixa a pasta de preferências para trás, ela continua sincronizada até ser apagada localmente. Diretórios protegidos só devem ser adotados manualmente depois de remover credenciais e dados pessoais.

**./scripts/sync.sh --dry-run** captura em uma cópia temporária, mostra arquivos que entrariam, mudariam ou sairiam, e não altera o checkout nem o GitHub. O sync normal requer **gh** autenticado e um remoto público.
