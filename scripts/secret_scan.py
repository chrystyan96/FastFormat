#!/usr/bin/env python3
from __future__ import annotations
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PATH_DENY = re.compile(r"(^|/)(hosts[.]yml|cookies?(-journal)?|credentials?[^/]*|secrets?[^/]*|id_(rsa|dsa|ecdsa|ed25519)|.*[.](pem|p12|pfx|key)|[.]env([^/]*)?)$", re.IGNORECASE)
CONTENT_PATTERNS = [
    re.compile(rb"-----BEGIN (?:OPENSSH |RSA |EC |DSA )?PRIVATE KEY-----"),
    re.compile(rb"gh[pousr]_[A-Za-z0-9_]{30,}"),
    re.compile(rb"github_pat_[A-Za-z0-9_]{30,}"),
    re.compile(rb"AKIA[0-9A-Z]{16}"),
    re.compile(rb"(?i)(?:sk-(?:proj-)?[A-Za-z0-9_-]{20,}|AIza[0-9A-Za-z_-]{30,}|xox[baprs]-[A-Za-z0-9-]{20,}|glpat-[A-Za-z0-9_-]{20,})"),
    re.compile(rb'''(?i)["']?(?:api[.]token|api[_-]?key|client[_-]?secret|access[_-]?token|refresh[_-]?token|password|passwd|private[_-]?key|secret)["']?\s*[:=]\s*["']?([A-Za-z0-9_+/=.\-]{16,})'''),
    re.compile(rb"(?i)https?://[^\s/@:]+:[^\s/@]+@"),
    re.compile(rb"eyJ[A-Za-z0-9_-]{16,}\.[A-Za-z0-9_-]{16,}\.[A-Za-z0-9_-]{8,}"),
]

def tracked_and_untracked():
    output = subprocess.check_output(["git", "-C", str(ROOT), "ls-files", "-co", "--exclude-standard", "-z"])
    return [ROOT / value.decode("utf-8", "surrogateescape") for value in output.split(b"\0") if value]

def main():
    violations = []
    for path in tracked_and_untracked():
        if not path.is_file():
            continue
        rel = path.relative_to(ROOT).as_posix()
        if rel == "scripts/secret_scan.py":
            continue
        if PATH_DENY.search(rel):
            violations.append(f"nome de arquivo: {rel}")
            continue
        try:
            data = path.read_bytes()
        except OSError:
            continue
        if any(pattern.search(data) for pattern in CONTENT_PATTERNS):
            violations.append(f"possível credencial em: {rel}")
    if violations:
        print("Sincronização bloqueada; revisar antes de publicar:", file=sys.stderr)
        for item in violations:
            print(f"  {item}", file=sys.stderr)
        return 1
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
