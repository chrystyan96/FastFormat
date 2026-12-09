#!/usr/bin/env bash
set -euo pipefail
if [[ $EUID -eq 0 ]]; then
  echo "Execute como usuário normal." >&2
  exit 1
fi
command -v curl >/dev/null || { echo "curl não encontrado." >&2; exit 1; }
command -v python3 >/dev/null || { echo "python3 não encontrado." >&2; exit 1; }
case "$(uname -m)" in
  x86_64) asset_suffix="linux-x86_64.zip" ;;
  aarch64) asset_suffix="linux-aarch64.zip" ;;
  *) echo "Arquitetura sem binário oficial do GDScript Formatter: $(uname -m)" >&2; exit 1 ;;
esac
temp_dir="$(mktemp -d)"
trap 'rm -rf -- "$temp_dir"' EXIT
curl -fsSL https://api.github.com/repos/GDQuest/GDScript-formatter/releases/latest -o "$temp_dir/release.json"
python3 - "$temp_dir/release.json" "$asset_suffix" "$temp_dir" <<'PY'
import json
import sys
import urllib.request
import zipfile
from pathlib import Path

metadata, suffix, destination = Path(sys.argv[1]), sys.argv[2], Path(sys.argv[3])
release = json.loads(metadata.read_text(encoding="utf-8"))
assets = [asset for asset in release.get("assets", []) if asset.get("name", "").endswith(suffix)]
if len(assets) != 1:
    raise SystemExit(f"Esperava um asset Linux oficial terminando em {suffix}; encontrei {len(assets)}.")
url = assets[0].get("browser_download_url", "")
if not url.startswith("https://github.com/GDQuest/GDScript-formatter/releases/download/"):
    raise SystemExit("URL de release inesperada; instalação cancelada.")
with urllib.request.urlopen(url) as response:
    archive_data = response.read(50 * 1024 * 1024 + 1)
if len(archive_data) > 50 * 1024 * 1024:
    raise SystemExit("Arquivo de release excedeu o limite esperado.")
from io import BytesIO
with zipfile.ZipFile(BytesIO(archive_data)) as archive:
    members = [entry for entry in archive.infolist() if not entry.is_dir() and Path(entry.filename).name.startswith("gdscript-formatter-")]
    if len(members) != 1 or members[0].file_size > 50 * 1024 * 1024:
        raise SystemExit("Conteúdo inesperado no ZIP oficial; instalação cancelada.")
    (destination / "gdscript-formatter").write_bytes(archive.read(members[0]))
PY
install -Dm755 "$temp_dir/gdscript-formatter" "$HOME/.local/bin/gdscript-formatter"
echo "GDScript Formatter atualizado para o release oficial mais recente."
