# Archinstall

FastFormat aparece como perfil selecionável no menu **Profile** do Archinstall. A integração usa uma configuração JSON local que aponta para um perfil Python local. O launcher baixa esses arquivos para /run/fastformat antes de iniciar o Archinstall.

## Iniciar pela ISO

Conecte a ISO à internet e execute como root:

~~~sh
python3 -c 'from urllib.request import urlretrieve; urlretrieve("https://raw.githubusercontent.com/chrystyan96/FastFormat/main/scripts/archinstall-live.sh", "/tmp/fastformat-archinstall-live.sh")'
bash /tmp/fastformat-archinstall-live.sh
~~~

O launcher baixa apenas os arquivos necessários para montar o perfil local e abre o menu interativo. A cópia local evita depender do registro de perfis Python carregados diretamente por URL no Archinstall. No menu, selecione **Profile → FastFormat**. Revise as opções de disco e crie um usuário com sudo; esses campos não são predefinidos pelo FastFormat.

Para testar o carregamento sem instalar, acrescente --dry-run ao launcher. A ISO deve ter rede disponível para baixar os arquivos do repositório público.

## O que o perfil faz

- Instala os pacotes atuais de **packages/pacman.txt** e **packages/pacman-extra.txt** pelos repositórios pacman configurados no Archinstall.
- Prepara um hook de primeiro login somente quando há um usuário com sudo.
- Não configura particionamento, credenciais, serviços do usuário, pacotes AUR ou instaladores externos durante a etapa do Archinstall.

No primeiro login interativo pelo TTY, o hook abre a etapa final no próprio terminal. Ele pede a senha do usuário via sudo e executa **./install.sh --profile current** como usuário normal. Essa etapa aplica as configurações e completa AUR, apps externos, serviços, hardware e preferências da máquina atual. Ao concluir, reinicie para carregar a sessão Umbriel + Noctalia.

Se não houver internet ou a instalação for interrompida, o hook não grava o marcador de conclusão e tenta novamente no próximo login. Também é possível executar manualmente:

~~~sh
/usr/local/lib/fastformat/archinstall-firstboot.sh
~~~

O perfil Python local é carregado pelo Archinstall durante a instalação e executa com os privilégios do ambiente live. O launcher baixa os arquivos da branch pública **main**; revise as alterações antes de sincronizá-las.

## Limites

- É necessária uma conexão de rede na ISO para buscar o perfil e, no primeiro login, para clonar o projeto e instalar os programas.
- O perfil instala o inventário pacman atual. A etapa seguinte usa **current**, incluindo hardware e configuração de monitores desta máquina; para outra máquina, execute depois **./install.sh --profile base** em vez do bootstrap automático, ou revise o perfil atual antes de usar.
- A lista pacman pode conter kernels e drivers adicionais presentes no inventário. Revise o resumo do Archinstall antes de confirmar a instalação.
- O esquema e o carregamento de perfis do Archinstall podem mudar entre ISOs; valide o launcher com a versão da ISO em uso.
