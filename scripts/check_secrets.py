#!/usr/bin/env python3
"""Scan repository and build outputs for secret/key-like strings."""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

SKIP_DIRS = {
    ".git",
    ".venv",
    ".dart_tool",
    "__pycache__",
    ".pytest_cache",
    ".mypy_cache",
    ".ruff_cache",
    "node_modules",
    ".gradle",
    "Pods",
}

SKIP_FILES = {
    "uv.lock",
    "pubspec.lock",
    "package-lock.json",
    "check_secrets.py",
}

TEXT_EXTS = {
    ".dart",
    ".py",
    ".yaml",
    ".yml",
    ".json",
    ".md",
    ".txt",
    ".env",
    ".example",
    ".kts",
    ".gradle",
    ".xml",
    ".html",
    ".js",
    ".ts",
    ".tsx",
    ".css",
    ".toml",
    ".sh",
    ".ps1",
}

SECRET_PATTERNS: list[tuple[str, re.Pattern[str]]] = [
    ("Groq API key", re.compile(r"\bgsk_[A-Za-z0-9]{20,}\b")),
    ("OpenAI/Lyzr-style sk key", re.compile(r"\bsk-[A-Za-z0-9_-]{20,}\b")),
    ("Google/Firebase API key", re.compile(r"\bAIza[0-9A-Za-z_-]{35}\b")),
    ("GitHub PAT", re.compile(r"\bghp_[A-Za-z0-9]{36}\b")),
    ("Slack token", re.compile(r"\bxox[baprs]-[A-Za-z0-9-]{10,}\b")),
    ("Private key block", re.compile(r"-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----")),
    (
        "Non-empty GROQ_API_KEY or LYZR_API_KEY assignment",
        re.compile(r"""(?:GROQ_API_KEY|LYZR_API_KEY)[ \t]*=[ \t]*["']?[A-Za-z0-9_-]{12,}["']?"""),
    ),
]


def should_scan(path: Path) -> bool:
    if path.name in SKIP_FILES:
        return False
    if any(part in SKIP_DIRS for part in path.parts):
        return False
    return path.suffix.lower() in TEXT_EXTS or path.name.startswith(".env")


def main() -> int:
    findings: list[str] = []
    for path in ROOT.rglob("*"):
        if not path.is_file() or not should_scan(path):
            continue
        try:
            content = path.read_text(encoding="utf-8", errors="ignore")
        except OSError:
            continue
        rel = path.relative_to(ROOT)
        for label, pattern in SECRET_PATTERNS:
            for match in pattern.finditer(content):
                findings.append(f"{rel}: matched {label} ({match.group(0)[:12]}...)")

    if findings:
        for f in findings:
            print(f"SECRET SCAN FAILED: {f}", file=sys.stderr)
        return 1
    print("Secret scan passed (0 findings).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
