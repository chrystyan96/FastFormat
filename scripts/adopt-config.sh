#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "$0")/.." && pwd)"
if [[ $# -ne 1 ]]; then
  echo "Uso: $0 .config/NOME-DO-APP" >&2
  exit 2
fi
python3 "$ROOT/scripts/configs.py" adopt "$1"
python3 "$ROOT/scripts/configs.py" capture
"$ROOT/scripts/sync.sh"
