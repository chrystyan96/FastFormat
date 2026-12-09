# Perfis de instalação

## `base` (padrão)

Instala os apps portáveis e aplica as configurações pessoais. Não instala drivers específicos, não habilita serviços desta máquina e não aplica `outputs.toml` dos monitores atuais.

## `current`

Restaura a máquina de origem: acrescenta o perfil Intel + NVIDIA, habilita os serviços atuais, instala apps externos registrados e aplica o layout atual de monitores. É equivalente a `./install.sh --full`.

As opções `--current-hardware`, `--services`, `--user-apps` e `--wallpaper` podem ser combinadas com `--profile base` para acrescentar uma parte específica.
