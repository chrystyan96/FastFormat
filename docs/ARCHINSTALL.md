# Viabilidade de integração com Archinstall

## Resumo

É viável usar Archinstall para instalar a base e chamar FastFormat depois. A integração ainda não foi implementada.

Archinstall aceita configuração JSON local ou por URL. A configuração pode declarar pacotes, serviços e comandos customizados de pós-instalação. A documentação atual diz que os comandos customizados são executados com arch-chroot dentro do sistema instalado, após a base estar configurada. Fontes oficiais: [configuração guiada](https://github.com/archlinux/archinstall/blob/master/docs/installing/guided.rst), [comandos customizados](https://raw.githubusercontent.com/archlinux/archinstall/master/docs/cli_parameters/config/custom_commands.rst), [schema](https://github.com/archlinux/archinstall/blob/master/schema.json).

## O que cabe no Archinstall

- Particionamento, sistema de arquivos, bootloader, kernel, locale, fuso e usuário.
- Pacotes dos repositórios que estiverem configurados.
- Serviços systemd.
- Um comando pós-instalação para preparar um bootstrap do FastFormat.

## O que exige etapa própria

- Pacotes AUR: makepkg não deve rodar como root. Um usuário precisa existir e a etapa AUR deve rodar com esse usuário.
- Configurações de usuário: os arquivos precisam ir para o HOME correto.
- Drivers: o perfil Intel + NVIDIA só serve para hardware compatível.
- Unity Editor: o Hub exige login/licença.
- GitHub privado: o ISO e o sistema recém-instalado não têm credenciais para clonar o repositório.

## Fluxo recomendado

1. Salvar no pendrive um JSON do Archinstall com disco, rede, usuário e pacotes oficiais.
2. Fazer o Archinstall instalar o sistema e criar o usuário. Manter credenciais em arquivo local separado, nunca no repositório.
3. No primeiro boot, autenticar no GitHub por SSH ou gh auth login.
4. Clonar FastFormat e executar **./install.sh --full**.

Uma variante pode incluir no pendrive um pequeno bootstrap independente do GitHub e chamá-lo como comando customizado. Isso permite instalar pacotes oficiais após a base, mas a obtenção do repositório privado e a autenticação continuam sendo uma etapa própria.

Outra variante é carregar uma chave SSH de leitura na sessão live e passá-la com segurança ao sistema instalado. Isso é possível, mas acrescenta gestão de chaves. Não se deve embutir token, senha ou chave no JSON do Archinstall nem na URL privada.

## Limites e riscos

- O layout de disco e os nomes dos dispositivos mudam; particionamento destrutivo deve ser revisto no instalador.
- O schema do Archinstall muda. A documentação recomenda simular com archinstall --dry-run e revisar o resumo.
- AUR e Snap baixam conteúdo externo que pode mudar independentemente do FastFormat.
- Umbriel, Noctalia e o greeter ainda precisam de uma sessão funcional após o primeiro boot.

A recomendação é deixar Archinstall responsável pelo sistema base e executar FastFormat logo depois. Isso oferece quase a mesma automação sem colocar credenciais privadas no instalador.
