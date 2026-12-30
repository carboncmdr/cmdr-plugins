#!/usr/bin/env python3
"""Validate every plugin manifest in this repository.

Checks, per plugin under ``plugins/<name>/``:

- ``manifest.json`` is valid JSON with the required top-level fields
- ``id`` is a reverse-DNS identifier and ``name`` matches the directory
- ``version`` is ``MAJOR.MINOR.PATCH``
- ``host.repository`` is set and ``host.apiVersion`` is ``MAJOR.MINOR``
- ``entry.package`` exists relative to the repository root, and its product /
  plugin class are non-empty
- ``settings`` keys are unique and use the ``<namespace>.<key>`` form
- the plugin has ``README.md`` and ``Package.swift``

This is a static check: it does not build the plugin (CI runs ``swift test``
for that).

Usage:
    python3 scripts/validate_manifests.py
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PLUGINS = ROOT / "plugins"
REQUIRED = ("schemaVersion", "id", "name", "displayName", "version", "description", "host", "entry", "settings")
SEMVER = re.compile(r"^\d+\.\d+\.\d+$")
API_VERSION = re.compile(r"^\d+\.\d+$")
REVERSE_DNS = re.compile(r"^[a-z0-9]+(\.[a-z0-9-]+)+$")
SETTING_KEY = re.compile(r"^[a-z][a-zA-Z0-9]*\.[a-zA-Z][a-zA-Z0-9.]*$")


def fail(plugin: str, message: str) -> bool:
    print(f"  FAIL {plugin}: {message}")
    return False


def check_plugin(directory: Path) -> bool:
    name = directory.name
    manifest_path = directory / "manifest.json"
    print(f"- {name}")
    if not manifest_path.is_file():
        return fail(name, "manifest.json is missing")
    try:
        manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as error:
        return fail(name, f"manifest.json is not valid JSON: {error}")

    ok = True
    missing = [field for field in REQUIRED if field not in manifest]
    if missing:
        ok = fail(name, f"missing required fields: {', '.join(missing)}")
    if not ok:
        return False

    if not REVERSE_DNS.match(str(manifest["id"])):
        ok = fail(name, f"id {manifest['id']!r} is not a reverse-DNS identifier")
    if manifest["name"] != name:
        ok = fail(name, f"name {manifest['name']!r} does not match directory {name!r}")
    if not SEMVER.match(str(manifest["version"])):
        ok = fail(name, f"version {manifest['version']!r} is not MAJOR.MINOR.PATCH")

    host = manifest["host"]
    if not isinstance(host, dict):
        ok = fail(name, "host must be an object")
    else:
        if not host.get("repository"):
            ok = fail(name, "host.repository is required")
        if not API_VERSION.match(str(host.get("apiVersion", ""))):
            ok = fail(name, "host.apiVersion must be MAJOR.MINOR")
        hooks = host.get("hooks", [])
        if not isinstance(hooks, list) or not hooks:
            ok = fail(name, "host.hooks must be a non-empty list")

    entry = manifest["entry"]
    if not isinstance(entry, dict):
        ok = fail(name, "entry must be an object")
    else:
        package = entry.get("package")
        if not isinstance(package, str) or not (ROOT / package).is_file():
            ok = fail(name, f"entry.package {package!r} does not exist in the repository")
        for field in ("product", "pluginClass"):
            if not isinstance(entry.get(field), str) or not entry[field].strip():
                ok = fail(name, f"entry.{field} is required")

    settings = manifest["settings"]
    if not isinstance(settings, list) or not settings:
        ok = fail(name, "settings must be a non-empty list")
    else:
        seen: set[str] = set()
        for setting in settings:
            key = setting.get("key") if isinstance(setting, dict) else None
            if not isinstance(key, str) or not SETTING_KEY.match(key):
                ok = fail(name, f"invalid settings key {key!r}")
                continue
            if key in seen:
                ok = fail(name, f"duplicate settings key {key!r}")
            seen.add(key)
            if "default" not in setting:
                ok = fail(name, f"settings key {key!r} has no default")
            if not setting.get("description"):
                ok = fail(name, f"settings key {key!r} has no description")

    for required_file in ("README.md", "Package.swift"):
        if not (directory / required_file).is_file():
            ok = fail(name, f"{required_file} is missing")

    if ok:
        print(f"  PASS {name} {manifest['version']} (host api {host.get('apiVersion')})")
    return ok


def main() -> int:
    if not PLUGINS.is_dir():
        print("no plugins/ directory")
        return 2
    directories = sorted(path for path in PLUGINS.iterdir() if path.is_dir())
    if not directories:
        print("no plugins found")
        return 2
    results = [check_plugin(directory) for directory in directories]
    ok = all(results)
    print(f"manifests: {sum(results)}/{len(results)} valid")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
