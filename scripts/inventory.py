#!/usr/bin/env python3
from __future__ import annotations
import os
import subprocess
from pathlib import Path
import re
import shlex
import shutil

ROOT = Path(__file__).resolve().parents[1]
EXCLUDED = {"hyprpolkitagent", "xdg-desktop-portal-hyprland", "chatgpt-bin"}
HARDWARE = {"intel-media-driver", "intel-ucode", "libva-intel-driver", "nvidia-open-dkms", "nvidia-utils", "vulkan-intel"}
PACMAN_APP_DEPENDENCIES = {"nodejs", "npm"}
SNAP_BASES = {"bare", "core", "core18", "core20", "core22", "core24", "snapd", "gnome-46-2404", "gtk-common-themes"}

def query(*args):
    try:
        result = subprocess.run(args, check=True, text=True, capture_output=True)
    except (FileNotFoundError, subprocess.CalledProcessError):
        return []
    return [line.strip() for line in result.stdout.splitlines() if line.strip()]

def write_list(path, header, values):
    target = ROOT / path
    target.write_text(header + "\n" + "\n".join(sorted(set(values))) + ("\n" if values else ""), encoding="utf-8")

def app_label(value):
    value = re.sub(r"\s+v?\d+(?:[._-][0-9A-Za-z]+)*$", "", value.strip())
    return " ".join(value.split())

def owned_by_pacman(path, cache):
    key = str(path)
    if key not in cache:
        result = subprocess.run(["pacman", "-Qo", "--", key], text=True, capture_output=True)
        cache[key] = result.returncode == 0
    return cache[key]

def unmanaged_desktop_apps(home):
    """List runnable desktop apps outside pacman/yay without copying install paths."""
    candidates = [home / ".local/share/applications", Path("/usr/local/share/applications"), Path("/usr/share/applications")]
    owners = {}
    found = set()
    for directory in candidates:
        if not directory.is_dir():
            continue
        for desktop in directory.glob("*.desktop"):
            try:
                lines = desktop.read_text(encoding="utf-8", errors="replace").splitlines()
            except OSError:
                continue
            fields = {}
            for line in lines:
                if "=" in line and line.split("=", 1)[0] in {"Name", "Exec", "TryExec", "Hidden", "NoDisplay"}:
                    key, value = line.split("=", 1)
                    fields.setdefault(key, value)
            if fields.get("Hidden", "false").lower() == "true" or fields.get("NoDisplay", "false").lower() == "true":
                continue
            name = app_label(fields.get("Name", ""))
            if not name:
                continue
            command = fields.get("TryExec") or fields.get("Exec", "")
            try:
                tokens = shlex.split(command)
            except ValueError:
                continue
            if not tokens:
                continue
            executable = tokens[0]
            if executable == "env":
                tokens = [token for token in tokens[1:] if "=" not in token]
                if not tokens:
                    continue
                executable = tokens[0]
            if executable in {"snap", "flatpak"}:
                continue
            resolved = Path(executable).expanduser()
            if not resolved.is_absolute():
                located = shutil.which(executable)
                if not located:
                    continue
                resolved = Path(located)
            if not resolved.exists() or owned_by_pacman(resolved, owners):
                continue
            found.add(name)

    for directory in (home / "Applications", home / ".local/opt", Path("/opt")):
        if not directory.is_dir():
            continue
        try:
            for appimage in directory.rglob("*.AppImage"):
                if appimage.is_file() and appimage.stat().st_size:
                    label = app_label(appimage.stem)
                    if label:
                        found.add(f"{label} (AppImage)")
        except OSError:
            continue
    local_bin = home / ".local/bin"
    if local_bin.is_dir():
        for binary in local_bin.iterdir():
            try:
                if binary.is_file() and not binary.is_symlink() and binary.stat().st_size <= 100 * 1024 * 1024:
                    with binary.open("rb") as stream:
                        is_elf = stream.read(4) == b"\x7fELF"
                    if is_elf and not owned_by_pacman(binary, owners):
                        label = app_label(binary.name)
                        if label:
                            found.add(f"{label} (binário local)")
            except OSError:
                continue
    return sorted(found, key=str.casefold)

def main():
    explicit = set(query("pacman", "-Qqe"))
    installed = set(query("pacman", "-Qq"))
    arch_repo_packages = set()
    for repo in ("core", "extra", "multilib"):
        arch_repo_packages.update(query("pacman", "-Slq", repo))
    explicit -= EXCLUDED | {p for p in explicit if p.endswith("-debug")} | {"yay", "yay-debug"}
    pacman = sorted(explicit & arch_repo_packages - HARDWARE)
    aur = sorted(explicit - arch_repo_packages - HARDWARE)
    hardware = sorted(installed & HARDWARE)
    pacman_app_dependencies = sorted(installed & PACMAN_APP_DEPENDENCIES)
    if "xdg-desktop-portal-umbriel-git" in installed:
        aur.append("xdg-desktop-portal-umbriel-git")
    pacman.append("curl")
    write_list("packages/pacman.txt", "# Pacotes dos repositórios configurados; nomes sem versões.", pacman)
    write_list("packages/aur.txt", "# Pacotes AUR; nomes sem versões. yay é preparado pelo instalador.", aur)
    write_list("packages/hardware-current.txt", "# Drivers do hardware atual Intel + NVIDIA; use apenas em hardware compatível.", hardware)
    write_list("packages/pacman-extra.txt", "# Apps/dependências de app presentes, mesmo se pacman os marcou como dependências; nomes sem versões.", pacman_app_dependencies)
    snap = []
    snap_channels = []
    lines = query("snap", "list")
    for line in lines[1:]:
        fields = line.split()
        if not fields:
            continue
        name = fields[0]
        if name not in SNAP_BASES and not name.startswith("mesa-"):
            snap.append(name)
            if len(fields) > 3 and fields[3] != "latest/stable":
                snap_channels.append(f"{name} {fields[3]}")
    write_list("packages/snap.txt", "# Aplicativos Snap; sem canal ou versão fixos.", snap)
    write_list("packages/snap-channels.txt", "# Canais Snap diferentes de latest/stable; sem versões fixas.", snap_channels)
    flatpak = query("flatpak", "list", "--app", "--columns=application")
    write_list("packages/flatpak.txt", "# IDs de aplicativos Flatpak.", flatpak)
    npm = []
    npm_paths = query("npm", "list", "-g", "--depth=0", "--parseable")
    for path in npm_paths[1:]:
        name = Path(path).name
        if name and name not in {"node_modules", "npm", "node-gyp", "nopt", "semver"}:
            npm.append(name)
    write_list("packages/npm-global.txt", "# Pacotes npm globais; nomes sem versões.", npm)
    external_installs = []
    if "chatgpt-bin" in installed:
        external_installs.append("chatgpt")
    dotnet_binary = Path.home() / ".dotnet/dotnet"
    if dotnet_binary.is_file() and os.access(dotnet_binary, os.X_OK):
        external_installs.append("dotnet")
    formatter_binary = Path.home() / ".local/bin/gdscript-formatter"
    if formatter_binary.is_file() and os.access(formatter_binary, os.X_OK):
        external_installs.append("gdscript-formatter")
    if (Path("/usr/share/dynamic-wallpaper/images/tokyo").is_dir()
            and (Path.home() / ".local/bin/start-dwall").is_file()
            and os.access(Path.home() / ".local/bin/start-dwall", os.X_OK)):
        external_installs.append("dynamic-wallpaper")
    write_list("packages/external-install.txt", "# Apps fora de pacman/yay presentes nesta instalação; nomes sem versões.", external_installs)
    unmanaged = unmanaged_desktop_apps(Path.home())
    write_list("packages/manual-apps.txt", "# Apps detectados por launchers, executáveis locais ou AppImage; apenas inventário, revisar fonte de instalação.", unmanaged)
    print(f"pacman: {len(pacman)}; AUR: {len(aur)}; hardware: {len(hardware)}; Snap: {len(snap)}; Flatpak: {len(flatpak)}; installs externos: {len(external_installs)}; launchers/AppImage externos: {len(unmanaged)}")

if __name__ == "__main__":
    main()
