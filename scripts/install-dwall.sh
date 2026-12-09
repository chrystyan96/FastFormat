#!/usr/bin/env bash
set -euo pipefail
if [[ $EUID -eq 0 ]]; then
  echo "Execute como usuário normal." >&2
  exit 1
fi
command -v git >/dev/null || { echo "git não encontrado." >&2; exit 1; }
command -v sudo >/dev/null || { echo "sudo não encontrado." >&2; exit 1; }
temp_dir="$(mktemp -d)"
trap 'rm -rf -- "$temp_dir"' EXIT
git clone --depth=1 --filter=blob:none --sparse https://github.com/adi1090x/dynamic-wallpaper.git "$temp_dir/dynamic-wallpaper"
git -C "$temp_dir/dynamic-wallpaper" sparse-checkout set images/tokyo dwall.sh
if [[ -e /usr/bin/dwall && ! -L /usr/bin/dwall ]]; then
  echo "/usr/bin/dwall existe como arquivo; nada foi substituído." >&2
  exit 1
fi
sudo install -d /usr/share/dynamic-wallpaper/images
sudo cp -a "$temp_dir/dynamic-wallpaper/images/tokyo" /usr/share/dynamic-wallpaper/images/
sudo install -m755 "$temp_dir/dynamic-wallpaper/dwall.sh" /usr/share/dynamic-wallpaper/dwall.sh
sudo ln -sfn /usr/share/dynamic-wallpaper/dwall.sh /usr/bin/dwall
echo "Dynamic Wallpaper preparado com os arquivos atuais do upstream."
