#!/usr/bin/env bash
set -euo pipefail
if [[ $EUID -eq 0 ]]; then
  echo "Execute como usuário normal." >&2
  exit 1
fi
ROOT="$(cd -- "$(dirname -- "$0")/.." && pwd)"
external_has() {
  awk -v name="$1" 'NF && $1 !~ /^#/ && $1 == name { found=1 } END { exit !found }' "$ROOT/packages/external-install.txt"
}
command -v sudo >/dev/null || { echo "sudo não encontrado." >&2; exit 1; }
if command -v npm >/dev/null 2>&1; then
  npm_global="$(awk 'NF && $1 !~ /^#/' "$ROOT/packages/npm-global.txt")"
  if [[ -n "$npm_global" ]]; then npm install --global $npm_global; fi
fi
temp_dir="$(mktemp -d)"
trap 'rm -rf -- "$temp_dir"' EXIT
if external_has dotnet; then
  curl -fsSL https://dot.net/v1/dotnet-install.sh -o "$temp_dir/dotnet-install.sh"
  bash "$temp_dir/dotnet-install.sh" --channel LTS --install-dir "$HOME/.dotnet"
  mkdir -p "$HOME/.local/bin"
  if [[ ! -e "$HOME/.local/bin/dotnet" ]]; then ln -s "$HOME/.dotnet/dotnet" "$HOME/.local/bin/dotnet"; fi
fi
if external_has chatgpt; then
  sudo pacman -S --needed curl
  curl --proto '=https' --tlsv1.2 -fL -o "$temp_dir/openai-install-arch.sh" \
    https://persistent.oaistatic.com/codex-app-prod/linux/install-arch.sh
  sudo bash "$temp_dir/openai-install-arch.sh"
fi
if command -v snap >/dev/null 2>&1; then
  sudo systemctl enable --now snapd.socket
  while IFS= read -r app; do
    [[ -z "$app" || "$app" == \#* ]] && continue
    channel="$(awk -v name="$app" '$1 == name { print $2; exit }' "$(dirname -- "$0")/../packages/snap-channels.txt")"
    if [[ -n "$channel" ]]; then
      sudo snap install "$app" --channel="$channel"
    else
      sudo snap install "$app"
    fi
  done < "$(dirname -- "$0")/../packages/snap.txt"
else
  echo "Snap não está instalado; aplicativos Snap foram pulados." >&2
fi
flatpak_apps="$(awk 'NF && $1 !~ /^#/' "$(dirname -- "$0")/../packages/flatpak.txt")"
if [[ -n "$flatpak_apps" ]]; then
  if ! command -v flatpak >/dev/null 2>&1; then
    sudo pacman -S --needed flatpak
  fi
  flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
  flatpak install --user --assumeyes flathub $flatpak_apps
fi
if external_has gdscript-formatter; then "$(dirname -- "$0")/install-gdscript-formatter.sh"; fi
if awk 'NF && $1 !~ /^#/ && $1 == "unityhub" { found=1 } END { exit !found }' "$ROOT/packages/aur.txt"; then
  echo "Unity Editor deve ser baixado pelo Unity Hub após autenticação."
fi
