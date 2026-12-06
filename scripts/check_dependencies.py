#!/usr/bin/env python3
"""Enforce docs/24 package dependency rules and docs/15 colour-token isolation."""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

FORBIDDEN_WEB_PACKAGES = (
    "groq-sdk",
    "openai",
    "pg",
    "sqlite3",
    "better-sqlite3",
    "firebase-admin",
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
    pkg_json_path = web_dir / "package.json"
    if not pkg_json_path.exists():
        return ["apps/dashboard_web/package.json is missing."]

    try:
        pkg_data = json.loads(pkg_json_path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as exc:
        return [f"apps/dashboard_web/package.json is invalid JSON: {exc}"]

    deps: dict[str, object] = {}
    for section in ("dependencies", "devDependencies"):
        sec_val = pkg_data.get(section)
        if isinstance(sec_val, dict):
            deps.update(sec_val)

    for pkg in FORBIDDEN_WEB_PACKAGES:
        if pkg in deps:
            errors.append(f"apps/dashboard_web/package.json must not depend on {pkg}.")

    for dart_file in web_dir.rglob("*.dart"):
        if "node_modules" in dart_file.parts:
            continue
        rel = dart_file.relative_to(ROOT)
        errors.append(f"{rel}: React/TypeScript dashboard_web must not contain Dart files.")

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
