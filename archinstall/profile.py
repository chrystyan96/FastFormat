from __future__ import annotations

import shutil
from pathlib import Path
from typing import TYPE_CHECKING

from archinstall.default_profiles.profile import Profile, ProfileType
from archinstall.lib.log import warn

if TYPE_CHECKING:
    from archinstall.lib.installer import Installer
    from archinstall.lib.models.users import User


PROJECT_ROOT = Path(__file__).resolve().parents[1]
PACKAGE_MANIFESTS = (
    PROJECT_ROOT / "packages/pacman.txt",
    PROJECT_ROOT / "packages/pacman-extra.txt",
)
FIRSTBOOT_SOURCE = PROJECT_ROOT / "scripts/archinstall-firstboot.sh"


def read_packages() -> list[str]:
    packages: set[str] = set()
    for manifest in PACKAGE_MANIFESTS:
        if not manifest.is_file():
            raise FileNotFoundError(f"FastFormat package manifest not found: {manifest}")
        for line in manifest.read_text(encoding="utf-8").splitlines():
            name = line.strip()
            if name and not name.startswith("#"):
                packages.add(name)
    return sorted(packages)


class FastFormatProfile(Profile):
    def __init__(self) -> None:
        super().__init__("FastFormat", ProfileType.Custom, packages=read_packages())

    def install(self, install_session: Installer) -> None:
        install_session.add_additional_packages(self.packages)

    def provision(self, install_session: Installer, users: list[User]) -> None:
        if not any(user.sudo for user in users):
            warn("FastFormat first-boot setup needs a user with sudo; no login hook was installed.")
            return

        if not FIRSTBOOT_SOURCE.is_file():
            raise FileNotFoundError(f"FastFormat first-boot script not found: {FIRSTBOOT_SOURCE}")

        helper = install_session.target / "usr/local/lib/fastformat/archinstall-firstboot.sh"
        helper.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(FIRSTBOOT_SOURCE, helper)
        helper.chmod(0o755)

        profile_hook = install_session.target / "etc/profile.d/fastformat-firstboot.sh"
        profile_hook.parent.mkdir(parents=True, exist_ok=True)
        profile_hook.write_text(
            """# Start the FastFormat completion in the first interactive TTY login.
if [[ $- == *i* && -t 0 && ${EUID:-0} -ne 0 ]] && id -nG | tr ' ' '\\n' | grep -qx wheel; then
  /usr/local/lib/fastformat/archinstall-firstboot.sh || true
fi
""",
            encoding="utf-8",
        )
        profile_hook.chmod(0o644)
