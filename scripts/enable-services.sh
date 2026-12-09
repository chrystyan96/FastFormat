#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "$0")/.." && pwd)"
if [[ $EUID -ne 0 ]]; then
  echo "Use sudo: sudo $0" >&2
  exit 1
fi
install -Dm644 "$ROOT/system/greetd/config.toml" /etc/greetd/config.toml
while IFS= read -r service; do
  [[ -z "$service" || "$service" == \#* ]] && continue
  systemctl enable "$service"
done < "$ROOT/system/services.txt"
echo "Serviços habilitados. Reinicie para entrar pelo Noctalia Greeter."
