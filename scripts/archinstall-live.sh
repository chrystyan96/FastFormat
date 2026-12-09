#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Execute este launcher como root na ISO do Arch." >&2
  exit 1
fi

command -v python3 >/dev/null || { echo "python3 não encontrado na ISO." >&2; exit 1; }
command -v archinstall >/dev/null || { echo "archinstall não encontrado; inicialize pela ISO oficial do Arch." >&2; exit 1; }

RAW_BASE="https://raw.githubusercontent.com/chrystyan96/FastFormat/main"
RUNTIME_ROOT="/run/fastformat"
mkdir -p "$RUNTIME_ROOT"

download_file() {
  local relative_path="$1"
  local destination="$RUNTIME_ROOT/$relative_path"
  mkdir -p "$(dirname -- "$destination")"
  python3 - "$RAW_BASE/$relative_path" "$destination" <<'PY'
from pathlib import Path
from sys import argv, stderr, exit
from urllib.error import URLError
from urllib.request import Request, urlopen

url, output = argv[1], Path(argv[2])
try:
    request = Request(url, headers={"User-Agent": "FastFormat-Archinstall"})
    with urlopen(request, timeout=30) as response:
        content = response.read()
    if not content:
        raise ValueError("empty response")
except (URLError, TimeoutError, ValueError) as error:
    print(f"Falha ao baixar {url}: {error}", file=stderr)
    exit(1)

temporary = output.with_name(output.name + ".tmp")
temporary.write_bytes(content)
temporary.replace(output)
PY
}

for file in \
  archinstall/user_configuration.json \
  archinstall/profile.py \
  packages/pacman.txt \
  packages/pacman-extra.txt \
  scripts/archinstall-firstboot.sh; do
  download_file "$file"
done

echo "FastFormat carregado em $RUNTIME_ROOT. Escolha Profile → FastFormat no menu."
exec archinstall --config "$RUNTIME_ROOT/archinstall/user_configuration.json" "$@"
