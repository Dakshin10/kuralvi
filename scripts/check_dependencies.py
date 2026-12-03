#!/usr/bin/env python3
"""Enforce docs/24 package dependency rules and docs/15 colour-token isolation."""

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
COLOR_LITERAL_RE = re.compile(r"\b(?:Color\s*\(|Color\.from|Colors\.)")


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


def check_color_tokens() -> list[str]:
    """Enforce docs/15: raw colour literals only exist inside packages/kuralvi_ui."""
    errors: list[str] = []
    scan_roots = [ROOT / "apps", ROOT / "packages"]
    allowed_prefix = ROOT / "packages" / "kuralvi_ui"
    for root in scan_roots:
        for dart_file in root.rglob("*.dart"):
            if dart_file.is_relative_to(allowed_prefix):
                continue
            rel = dart_file.relative_to(ROOT)
            for lineno, line in enumerate(dart_file.read_text(encoding="utf-8").splitlines(), 1):
                code = line.split("//", 1)[0]
                if COLOR_LITERAL_RE.search(code):
                    errors.append(
                        f"{rel}:{lineno}: raw colour literal forbidden outside kuralvi_ui: {line.strip()}"
                    )
    return errors


def main() -> int:
    errors = check_kuralvi_domain() + check_dashboard_web() + check_color_tokens()
    if errors:
        for err in errors:
            print(f"RULE VIOLATION: {err}", file=sys.stderr)
        return 1
    print("Dependency and colour-token rules check passed.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
