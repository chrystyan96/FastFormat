#!/usr/bin/env python3
from __future__ import annotations
import argparse
import json
import os
import re
import shutil
import sys
from datetime import datetime
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ALLOWLIST = ROOT / "config/allowlist.txt"
SNAPSHOT = ROOT / "config/home"
SKIP_DIRS = {".git", "cache", "caches", "code cache", "gpucache", "crashpad", "crash reports", "indexeddb", "local storage", "session storage", "sessions", "service worker", "logs"}
SKIP_NAMES = re.compile(r"(cookie|credential|secret|token|history|keyring|password|private[.]key|oauth|account|license|entitlement|zcompdump|(^|[._-])auth([._-]|$)|^hosts[.]yml$)", re.IGNORECASE)
SKIP_SUFFIXES = (".db", ".sqlite", ".sqlite3", ".db-wal", ".db-shm", ".pem", ".key", ".p12", ".pfx", ".log")
PROTECTED_CONFIGS = {
    "agents", "aws", "codex", "gh", "mozilla", "firefox", "chromium", "google-chrome", "brave",
    "unityhub", "unity-hub", "unity3d", "joplin", "mailcraft", "orbit-mail", "thunderbird", "pulse", "dconf",
    "ibus", "fcitx", "snap", "session", "go", "git", "hypr", "waybar", "rofi", "wlogout",
    "keyrings", "password-store", "keepassxc", "seahorse", "insomnia", "postman", "syncthing",
}
LEGACY_CONFIGS = {"hypr", "waybar", "rofi", "wlogout"}

def entries():
    if not ALLOWLIST.exists():
        return []
    return [line.strip() for line in ALLOWLIST.read_text(encoding="utf-8").splitlines() if line.strip() and not line.lstrip().startswith("#")]

def valid_relative(value):
    path = Path(value)
    return not path.is_absolute() and ".." not in path.parts and bool(path.parts)

def skipped(path, relative):
    if any(part.lower() in SKIP_DIRS for part in relative.parts[:-1]):
        return True
    name = path.name.lower()
    return bool(
        SKIP_NAMES.search(name)
        or name.endswith(SKIP_SUFFIXES)
        or name == "bookmark-metadata"
        or name == "bookmarks"
        or ".pre-" in name
        or "backup" in name
    )

def walk_allowed(source, rel):
    for base, dirs, files in os.walk(source, topdown=True, followlinks=False):
        base_path = Path(base)
        dirs[:] = [name for name in dirs if name.lower() not in SKIP_DIRS and not (rel.as_posix() == ".config/zsh" and name == "plugins") and not (base_path / name).is_symlink()]
        for name in files:
            path = base_path / name
            relative = path.relative_to(source)
            if path.is_symlink() or skipped(path, relative):
                continue
            try:
                if path.stat().st_size > 10 * 1024 * 1024:
                    continue
            except OSError:
                continue
            yield path, relative

def normalized_bytes(source, home, relative):
    data = source.read_bytes()
    try:
        text = data.decode("utf-8")
    except UnicodeDecodeError:
        return data, False
    lines = [line.rstrip() for line in text.splitlines()]
    while lines and not lines[-1]:
        lines.pop()
    text = "\n".join(lines) + ("\n" if lines else "")
    if relative.as_posix() == ".config/unityhub/user-settings.json":
        try:
            settings = json.loads(text)
            settings.pop("developerData", None)
            text = json.dumps(settings, indent=2, ensure_ascii=False) + "\n"
        except (json.JSONDecodeError, TypeError):
            pass
    if relative.as_posix() == ".config/joplin-desktop/settings.json":
        try:
            settings = json.loads(text)
            settings.pop("api.token", None)
            text = json.dumps(settings, indent=2, ensure_ascii=False) + "\n"
        except (json.JSONDecodeError, TypeError):
            pass
    normalized_home = str(home.resolve()).rstrip("/") + "/"
    if normalized_home in text:
        return text.replace(normalized_home, "@@HOME@@/").encode("utf-8"), True
    return text.encode("utf-8"), False

def prune_snapshot_path(destination):
    snapshot_root = SNAPSHOT.resolve()
    target = destination.resolve(strict=False)
    if target != snapshot_root and snapshot_root not in target.parents:
        raise ValueError(f"Destino fora do snapshot: {destination}")
    if destination.is_symlink() or destination.is_file():
        destination.unlink()
    elif destination.is_dir():
        shutil.rmtree(destination)

def capture(home):
    captured = 0
    for item in entries():
        if not valid_relative(item):
            print(f"Ignorado caminho inválido na allowlist: {item}", file=sys.stderr)
            continue
        rel = Path(item)
        source = home / rel
        destination = SNAPSHOT / rel
        if source.is_symlink():
            if destination.exists() or destination.is_symlink():
                prune_snapshot_path(destination)
                print(f"Removido do snapshot (origem virou link): {rel}")
            continue
        if source.is_file():
            if skipped(source, rel):
                if destination.exists() or destination.is_symlink():
                    prune_snapshot_path(destination)
                continue
            files = [(source, Path("."))]
        elif source.is_dir():
            files = list(walk_allowed(source, rel))
        else:
            if destination.exists() or destination.is_symlink():
                prune_snapshot_path(destination)
                print(f"Removido do snapshot (origem ausente): {rel}")
            continue
        expected = set()
        for src, subpath in files:
            data, needs_template = normalized_bytes(src, home, rel / subpath)
            target = destination / subpath
            if needs_template:
                target = target.with_name(target.name + ".template")
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(data)
            shutil.copystat(src, target, follow_symlinks=False)
            expected.add(target.resolve())
            captured += 1
        if source.is_dir():
            for old in destination.rglob("*") if destination.exists() else []:
                if old.is_file() and old.resolve() not in expected:
                    old.unlink()
    return captured

def apply(home, dry_run, excludes):
    if not SNAPSHOT.exists():
        print("Snapshot de configurações ausente.", file=sys.stderr)
        return 1
    timestamp = datetime.now().strftime("%Y%m%d-%H%M%S")
    backup_root = home / ".local/state/fastformat/backups" / timestamp
    changed = 0
    for src in sorted(p for p in SNAPSHOT.rglob("*") if p.is_file()):
        rel = src.relative_to(SNAPSHOT)
        if rel.as_posix() in excludes:
            print(f"skip profile-specific config {rel}")
            continue
        template = rel.name.endswith(".template")
        dest_rel = rel.with_name(rel.name[:-9]) if template else rel
        if not valid_relative(dest_rel.as_posix()):
            continue
        target = home / dest_rel
        data = src.read_bytes()
        if template:
            data = data.decode("utf-8").replace("@@HOME@@", str(home)).encode("utf-8")
        if target.is_file() and not target.is_symlink() and target.read_bytes() == data:
            continue
        print(f"{'would write' if dry_run else 'write'} {target}")
        if dry_run:
            changed += 1
            continue
        target.parent.mkdir(parents=True, exist_ok=True)
        if target.is_symlink():
            backup = backup_root / dest_rel
            backup.parent.mkdir(parents=True, exist_ok=True)
            os.symlink(os.readlink(target), backup)
            target.unlink()
        elif target.exists():
            backup = backup_root / dest_rel
            backup.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(target, backup)
        target.write_bytes(data)
        shutil.copystat(src, target, follow_symlinks=False)
        changed += 1
    if not dry_run:
        print(f"Arquivos aplicados: {changed}")
        if backup_root.exists():
            print(f"Backups: {backup_root}")
    return 0

def scan(home):
    allowed_top = {Path(item).parts[:2] for item in entries() if Path(item).parts[:1] == (".config",)}
    config_root = home / ".config"
    candidates = []
    if config_root.is_dir():
        for child in sorted(config_root.iterdir()):
            if not child.is_dir() or child.is_symlink():
                continue
            name = child.name.casefold().lstrip(".")
            if name in PROTECTED_CONFIGS or name in LEGACY_CONFIGS or name.startswith("hyprflow-backup"):
                continue
            if child.name.startswith("."):
                continue
            if (".config", child.name) not in allowed_top:
                candidates.append(child.name)
    if candidates:
        with ALLOWLIST.open("a", encoding="utf-8") as stream:
            for name in candidates:
                item = f".config/{name}"
                if item not in entries():
                    stream.write(item + "\n")
                    print(f"Configuração adicionada à captura: {item}")
        print("Diretórios novos e seguros em ~/.config serão capturados.")
    else:
        print("Nenhum diretório novo fora da allowlist foi encontrado em ~/.config.")
    print("Perfis, bancos, credenciais e configurações antigas de Hyprland/Waybar/Rofi/wlogout ficam fora da captura automática.")
    return 0

def adopt(home, item):
    if not valid_relative(item) or not item.startswith(".config/") or item == ".config":
        print("Informe um diretório relativo como .config/NOME-DO-APP.", file=sys.stderr)
        return 2
    rel = Path(item)
    if len(rel.parts) < 2 or any(part.lower().lstrip(".") in PROTECTED_CONFIGS or part.lower().lstrip(".") in LEGACY_CONFIGS for part in rel.parts[1:]):
        print("Este diretório está protegido contra sincronização automática.", file=sys.stderr)
        return 1
    source = home / rel
    if not source.is_dir() or source.is_symlink():
        print(f"Diretório ausente ou link simbólico: {source}", file=sys.stderr)
        return 1
    if item not in entries():
        with ALLOWLIST.open("a", encoding="utf-8") as stream:
            stream.write(item + "\n")
        print(f"Adicionado à allowlist: {item}")
    return 0

def main():
    parser = argparse.ArgumentParser(description="Captura e aplica somente configurações autorizadas.")
    parser.add_argument("action", choices=("capture", "apply", "scan", "adopt"))
    parser.add_argument("path", nargs="?")
    parser.add_argument("--home", default=str(Path.home()))
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument("--exclude", action="append", default=[], help="caminho relativo a HOME que este perfil não deve aplicar")
    args = parser.parse_args()
    home = Path(args.home).expanduser()
    if args.action == "capture":
        print(f"Arquivos capturados: {capture(home)}")
        return 0
    if args.action == "apply":
        if any(not valid_relative(item) for item in args.exclude):
            parser.error("--exclude precisa ser um caminho relativo sem ..")
        return apply(home, args.dry_run, set(args.exclude))
    if args.action == "scan":
        return scan(home)
    if not args.path:
        parser.error("adopt requer o caminho de configuração")
    return adopt(home, args.path)

if __name__ == "__main__":
    raise SystemExit(main())
