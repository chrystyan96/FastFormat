#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$ROOT"
command -v git >/dev/null || { echo "git não encontrado." >&2; exit 1; }
command -v gh >/dev/null || { echo "Instale e autentique gh antes de sincronizar." >&2; exit 1; }
gh auth status >/dev/null
private="$(gh repo view --json isPrivate --jq .isPrivate)"
if [[ "$private" != "true" ]]; then
  echo "O remoto não está privado; publicação cancelada." >&2
  exit 1
fi
git remote get-url origin >/dev/null 2>&1 || { echo "Configure origin para o repositório privado FastFormat." >&2; exit 1; }
python3 "$ROOT/scripts/inventory.py"
python3 "$ROOT/scripts/configs.py" capture
python3 "$ROOT/scripts/configs.py" scan
python3 "$ROOT/scripts/secret_scan.py"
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
echo "FastFormat sincronizado com o repositório privado."
