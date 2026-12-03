#!/usr/bin/env python3
"""Enforce docs/24-project-structure.md package dependency rules."""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

FORBIDDEN_WEB_PACKAGES = (
    "sherpa_onnx",
    "flutter_gemma",
    "drift",
    "sqlcipher_flutter_libs",
    "sqlite3_flutter_libs",
    "workmanager",
)

IMPORT_RE = re.compile(r"""^\s*(?:import|export)\s+['"]package:([^/'"]+)""", re.MULTILINE)


def check_kuralvi_domain() -> list[str]:
    errors: list[str] = []
    pubspec = ROOT / "packages" / "kuralvi_domain" / "pubspec.yaml"
    text = pubspec.read_text(encoding="utf-8")
    if re.search(r"^dependencies:\s*$", text, re.MULTILINE):
        errors.append("packages/kuralvi_domain/pubspec.yaml must not declare runtime dependencies.")

    lib_dir = ROOT / "packages" / "kuralvi_domain" / "lib"
    for dart_file in lib_dir.rglob("*.dart"):
        content = dart_file.read_text(encoding="utf-8")
        for match in IMPORT_RE.finditer(content):
            pkg = match.group(1)
            if pkg != "kuralvi_domain":
                rel = dart_file.relative_to(ROOT)
                errors.append(f"{rel}: kuralvi_domain must not import package:{pkg}")
    return errors


def check_dashboard_web() -> list[str]:
    errors: list[str] = []
    web_dir = ROOT / "apps" / "dashboard_web"
    pubspec = (web_dir / "pubspec.yaml").read_text(encoding="utf-8")
    for pkg in FORBIDDEN_WEB_PACKAGES:
        if re.search(rf"^\s*{re.escape(pkg)}\s*:", pubspec, re.MULTILINE):
            errors.append(f"apps/dashboard_web/pubspec.yaml must not depend on {pkg}.")

    for sub in ("lib", "test"):
        target = web_dir / sub
        if not target.exists():
            continue
        for dart_file in target.rglob("*.dart"):
            content = dart_file.read_text(encoding="utf-8")
            for match in IMPORT_RE.finditer(content):
                pkg = match.group(1)
                if pkg in FORBIDDEN_WEB_PACKAGES or pkg.startswith("drift"):
                    rel = dart_file.relative_to(ROOT)
                    errors.append(f"{rel}: dashboard_web must not import package:{pkg}")
    return errors


def main() -> int:
    errors = check_kuralvi_domain() + check_dashboard_web()
    if errors:
        for err in errors:
            print(f"DEPENDENCY RULE VIOLATION: {err}", file=sys.stderr)
        return 1
    print("Dependency rules check passed.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
