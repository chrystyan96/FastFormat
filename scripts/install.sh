#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "$0")/.." && pwd)"
CURRENT_HARDWARE=0
SERVICES=0
USER_APPS=0
WALLPAPER=0
FULL=0
usage() {
  cat <<'EOF'
Uso: ./install.sh [--current-hardware] [--services] [--user-apps] [--wallpaper] [--full]
Sem opções, instala pacotes e aplica configurações de usuário.
EOF
}
while (($#)); do
  case "$1" in
    --current-hardware) CURRENT_HARDWARE=1 ;;
    --services) SERVICES=1 ;;
    --user-apps) USER_APPS=1 ;;
    --wallpaper) WALLPAPER=1 ;;
    --full) CURRENT_HARDWARE=1; SERVICES=1; USER_APPS=1; FULL=1 ;;
    --help|-h) usage; exit 0 ;;
    *) echo "Opção desconhecida: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done
if [[ $EUID -eq 0 ]]; then
  echo "Execute como usuário normal com sudo configurado; não rode como root." >&2
  exit 1
fi
command -v sudo >/dev/null || { echo "sudo não encontrado." >&2; exit 1; }
command -v pacman >/dev/null || { echo "Este instalador é para Arch Linux." >&2; exit 1; }
read_packages() { awk 'NF && $1 !~ /^#/' "$1"; }

official="$(read_packages "$ROOT/packages/pacman.txt")"
if [[ -n "$official" ]]; then
  sudo pacman -Syu --needed $official
fi
pacman_extra="$(read_packages "$ROOT/packages/pacman-extra.txt")"
if [[ -n "$pacman_extra" ]]; then sudo pacman -S --needed $pacman_extra; fi
if ! command -v yay >/dev/null 2>&1; then
  sudo pacman -S --needed git base-devel
  build_dir="$(mktemp -d)"
  trap 'rm -rf -- "$build_dir"' EXIT
  git clone --depth=1 https://aur.archlinux.org/yay.git "$build_dir/yay"
  (cd "$build_dir/yay" && makepkg -si)
  rm -rf -- "$build_dir"
  trap - EXIT
fi
aur="$(read_packages "$ROOT/packages/aur.txt") $(read_packages "$ROOT/packages/aur-config.txt")"
if [[ -n "$aur" ]]; then
  yay -S --needed $aur
fi
if ((CURRENT_HARDWARE)); then
  hardware="$(read_packages "$ROOT/packages/hardware-current.txt")"
  if [[ -n "$hardware" ]]; then
    sudo pacman -S --needed $hardware
  fi
fi
python3 "$ROOT/scripts/configs.py" apply
if ((SERVICES)); then "$ROOT/scripts/enable-services.sh"; fi
if ((USER_APPS)); then "$ROOT/scripts/install-user-apps.sh"; fi
if ((WALLPAPER)); then
  "$ROOT/scripts/install-dwall.sh"
elif ((FULL)) && awk 'NF && $1 !~ /^#/ && $1 == "dynamic-wallpaper" { found=1 } END { exit !found }' "$ROOT/packages/external-install.txt"; then
  "$ROOT/scripts/install-dwall.sh"
fi
echo "FastFormat instalado. Reinicie a sessão gráfica para carregar Umbriel/Noctalia."
