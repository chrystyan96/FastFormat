#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -eq 0 ]]; then
  echo "O bootstrap do FastFormat precisa rodar como usuário normal, não como root." >&2
  exit 1
fi
if [[ ! -t 0 ]]; then
  echo "O bootstrap precisa de um terminal interativo; tente novamente em um TTY." >&2
  exit 1
fi

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/fastformat/archinstall"
MARKER="$STATE_DIR/complete"
mkdir -p "$STATE_DIR"
if [[ -f "$MARKER" ]]; then
  exit 0
fi

exec 9>"$STATE_DIR/lock"
if ! flock -n 9; then
  exit 0
fi
if [[ -f "$MARKER" ]]; then
  exit 0
fi

if ! command -v git >/dev/null 2>&1; then
  echo "Git não está instalado. O perfil FastFormat deveria instalá-lo; tente novamente após corrigir isso." >&2
  exit 1
fi
if ! command -v sudo >/dev/null 2>&1; then
  echo "sudo não está instalado. Crie um usuário com sudo e tente novamente." >&2
  exit 1
fi
if ! sudo -v; then
  echo "Não foi possível autenticar sudo; o bootstrap será tentado novamente no próximo login." >&2
  exit 1
fi

SOURCE_DIR="$(mktemp -d "$STATE_DIR/source.XXXXXX")"
trap 'rm -rf -- "$SOURCE_DIR"' EXIT
REPO_DIR="$SOURCE_DIR/FastFormat"
if ! git clone --depth=1 --branch main https://github.com/chrystyan96/FastFormat.git "$REPO_DIR"; then
  echo "Não foi possível baixar FastFormat. Verifique a rede e tente novamente no próximo login." >&2
  exit 1
fi

if ! "$REPO_DIR/install.sh" --profile current; then
  echo "A instalação não terminou. O bootstrap tentará novamente no próximo login; você também pode executá-lo manualmente." >&2
  exit 1
fi

touch "$MARKER"
echo "FastFormat concluído. Reinicie para carregar Umbriel e Noctalia."
