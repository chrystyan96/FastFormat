#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "$0")/.." && pwd)"
DRY_RUN=0
case "${1:-}" in
  --dry-run) DRY_RUN=1; shift ;;
  --help|-h) echo "Uso: ./scripts/sync.sh [--dry-run]"; exit 0 ;;
esac
if (($#)); then echo "Opção desconhecida: $1" >&2; exit 2; fi
cd "$ROOT"
command -v git >/dev/null || { echo "git não encontrado." >&2; exit 1; }
command -v gh >/dev/null || { echo "Instale e autentique gh antes de sincronizar." >&2; exit 1; }
gh auth status >/dev/null
visibility="$(gh repo view --json visibility --jq .visibility)"
if [[ "$visibility" != "PUBLIC" ]]; then
  echo "O remoto FastFormat precisa estar público para servir o perfil do Archinstall; publicação cancelada." >&2
  exit 1
fi
git remote get-url origin >/dev/null 2>&1 || { echo "Configure origin para o repositório FastFormat." >&2; exit 1; }

refresh_snapshot() {
  local project_root="$1"
  python3 "$project_root/scripts/inventory.py"
  python3 "$project_root/scripts/configs.py" scan
  python3 "$project_root/scripts/configs.py" capture
  python3 "$project_root/scripts/secret_scan.py"
}

if ((DRY_RUN)); then
  preview_tmp="$(mktemp -d)"
  trap 'rm -rf -- "$preview_tmp"' EXIT
  preview_root="$preview_tmp/FastFormat"
  mkdir -p "$preview_root"
  cp -a "$ROOT/." "$preview_root/"
  refresh_snapshot "$preview_root"
  git -C "$preview_root" add --all
  git -C "$preview_root" diff --cached --check
  if git -C "$preview_root" diff --cached --quiet; then
    echo "Prévia concluída: nada mudaria; nenhum commit ou push feito."
    exit 0
  fi
  branch="$(git branch --show-current)"
  echo "Mudanças previstas para $branch -> origin:"
  git -C "$preview_root" diff --cached --name-status
  git -C "$preview_root" diff --cached --stat
  echo "Prévia concluída: working tree e GitHub não foram alterados."
  exit 0
fi

refresh_snapshot "$ROOT"
git add --all
git diff --cached --check
if git diff --cached --quiet; then
  echo "Nada mudou; não há commit ou push."
  exit 0
fi
branch="$(git branch --show-current)"
if [[ -z "$branch" ]]; then
  echo "Checkout destacado; escolha uma branch antes de sincronizar." >&2
  exit 1
fi
git commit -m "sync: atualizar pacotes e configurações"
git fetch origin
if git show-ref --verify --quiet "refs/remotes/origin/$branch"; then
  git pull --rebase origin "$branch"
fi
git push -u origin "$branch"
echo "FastFormat sincronizado com o repositório público."
