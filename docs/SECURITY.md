# Privacidade da sincronização

FastFormat sincroniza somente caminhos explícitos em **config/allowlist.txt**. Perfis de navegador, GitHub CLI, Unity Hub, clientes de e-mail, diretórios do Codex, histórico de shell, bancos de dados, caches, tokens, cookies, chaves SSH/GPG e arquivos .env ficam fora do snapshot padrão.

O comando de sincronização também lista diretórios novos em ~/.config sem copiá-los e mantém um inventário de launchers/AppImages sem pacote pacman. Esse inventário inclui nomes de apps, sem caminhos locais. O sync ignora nomes de arquivos associados a credenciais, verifica padrões conhecidos de chaves privadas e tokens e exige que o remoto GitHub esteja privado.

A checagem automática é uma barreira adicional. Revise localmente os arquivos antes de adotar um novo diretório. Padrões de credenciais detectados bloqueiam o commit e o push.

Não adicione senhas, tokens GitHub, chaves privadas, configurações de Wi-Fi ou credenciais de serviços. Credenciais do Archinstall também devem ficar em arquivo local fora do Git.

O inventário revela programas instalados e preferências do desktop; mantenha este repositório privado.
