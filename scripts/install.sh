#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "$0")/.." && pwd)"
PROFILE="base"
ADD_HARDWARE=0
ADD_SERVICES=0
ADD_USER_APPS=0
FORCE_WALLPAPER=0
DRY_RUN=0
usage() {
  cat <<'EOF'
Uso: ./install.sh [--profile base|current] [opções]
Perfis: base (padrão) ou current (esta máquina, equivalente a --full).
Opções: --current-hardware --services --user-apps --wallpaper --dry-run
EOF
}
while (($#)); do
  case "$1" in
    --profile)
      shift
      case "${1:-}" in
        base|current) PROFILE="$1" ;;
        *) echo "Perfil inválido. Use base ou current." >&2; exit 2 ;;
      esac
      ;;
    --current-hardware) ADD_HARDWARE=1 ;;
    --services) ADD_SERVICES=1 ;;
    --user-apps) ADD_USER_APPS=1 ;;
    --wallpaper) FORCE_WALLPAPER=1 ;;
    --full) PROFILE="current" ;;
    --dry-run) DRY_RUN=1 ;;
    --help|-h) usage; exit 0 ;;
    *) echo "Opção desconhecida: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done
PROFILE_FILE="$ROOT/profiles/$PROFILE/profile.conf"
if [[ ! -f "$PROFILE_FILE" ]]; then echo "Manifesto do perfil ausente: $PROFILE_FILE" >&2; exit 1; fi
profile_value() { awk -F= -v key="$1" '$1 == key { gsub(/[[:space:]]/, "", $2); value=$2 } END { print value }' "$PROFILE_FILE"; }
CURRENT_HARDWARE="$(profile_value hardware)"
SERVICES="$(profile_value services)"
USER_APPS="$(profile_value user_apps)"
WALLPAPER="$(profile_value wallpaper)"
if ((ADD_HARDWARE)); then CURRENT_HARDWARE=1; fi
if ((ADD_SERVICES)); then SERVICES=1; fi
if ((ADD_USER_APPS)); then USER_APPS=1; fi
INSTALL_WALLPAPER="$FORCE_WALLPAPER"
if ((WALLPAPER)) && awk 'NF && $1 !~ /^#/ && $1 == "dynamic-wallpaper" { found=1 } END { exit !found }' "$ROOT/packages/external-install.txt"; then
  INSTALL_WALLPAPER=1
fi
CONFIG_ARGS=()
while IFS= read -r excluded; do
  [[ -z "$excluded" || "$excluded" == \#* ]] && continue
  CONFIG_ARGS+=(--exclude "$excluded")
done < "$ROOT/profiles/$PROFILE/exclude-configs.txt"
if [[ $EUID -eq 0 ]]; then
  echo "Execute como usuário normal com sudo configurado; não rode como root." >&2
  exit 1
fi
command -v pacman >/dev/null || { echo "Este instalador é para Arch Linux." >&2; exit 1; }
read_packages() { awk 'NF && $1 !~ /^#/' "$1"; }

if ((DRY_RUN)); then
  echo "FastFormat — prévia, perfil: $PROFILE"
  echo "Pacman atualizará o sistema e instalará estes pacotes:"
  printf '%s\n' "$(read_packages "$ROOT/packages/pacman.txt")" "$(read_packages "$ROOT/packages/pacman-extra.txt")" | awk 'NF' | sort -u
  if ! command -v yay >/dev/null 2>&1; then echo "yay ausente: também serão preparados git/base-devel e yay."; fi
  echo "Pacotes AUR:"
  printf '%s\n' "$(read_packages "$ROOT/packages/aur.txt")" "$(read_packages "$ROOT/packages/aur-config.txt")" | awk 'NF' | sort -u
  if ((CURRENT_HARDWARE)); then echo "Drivers do perfil atual:"; read_packages "$ROOT/packages/hardware-current.txt"; fi
  echo "Configurações de usuário que seriam escritas:"
  python3 "$ROOT/scripts/configs.py" apply --dry-run "${CONFIG_ARGS[@]}"
  if ((SERVICES)); then
    echo "Serviços systemd que seriam habilitados:"
    read_packages "$ROOT/system/services.txt"
    echo "Também seria instalado /etc/greetd/config.toml para Noctalia Greeter."
  fi
  if ((USER_APPS)); then
    echo "Apps de instaladores próprios:"; read_packages "$ROOT/packages/external-install.txt"
    echo "Snap:"; read_packages "$ROOT/packages/snap.txt"
    echo "Flatpak:"; read_packages "$ROOT/packages/flatpak.txt"
    echo "npm global:"; read_packages "$ROOT/packages/npm-global.txt"
  fi
  if ((INSTALL_WALLPAPER)); then
    echo "Também seriam baixados os arquivos Tokyo do Dynamic Wallpaper."
  fi
  echo "Prévia concluída: nenhuma instalação ou alteração de configuração foi feita."
  exit 0
fi
command -v sudo >/dev/null || { echo "sudo não encontrado." >&2; exit 1; }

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
python3 "$ROOT/scripts/configs.py" apply "${CONFIG_ARGS[@]}"
if ((SERVICES)); then "$ROOT/scripts/enable-services.sh"; fi
if ((USER_APPS)); then "$ROOT/scripts/install-user-apps.sh"; fi
if ((INSTALL_WALLPAPER)); then
  "$ROOT/scripts/install-dwall.sh"
fi
echo "FastFormat instalado. Reinicie a sessão gráfica para carregar Umbriel/Noctalia."
