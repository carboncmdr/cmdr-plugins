# Cmdr Plugins

<p align="center">Plugins for <a href="https://github.com/carboncmdr/cmdr">Cmdr</a> — Everything is a Plugin.</p>

<p align="center">
  English | <a href="README_cn.md">简体中文</a>
</p>

---

## What this is

This repository holds the **Plugins** for Cmdr, the libghostty-based terminal.
Cmdr keeps a minimal core (the libghostty terminal, window / tab / session
skeleton, settings and command-line entry point, plus the Plugin host and its
API); everything else is delivered as a Plugin.

**Slogan: Everything is a Plugin.** (`一切皆插件`)

## Plugin list

| Plugin | Directory | Status | What it does |
| --- | --- | --- | --- |
| Tmux Sessions | [`plugins/tmux`](plugins/tmux/) | 1.0.0 | Runs each plain terminal in a persistent tmux session, re-attaches on restore, falls back to a normal shell when tmux is missing |

## How plugins relate to the Cmdr core

- **Core side** ([carboncmdr/cmdr](https://github.com/carboncmdr/cmdr)) keeps only the host and hook seams:
  `CmuxPluginHost`, `CmuxPluginManifest`, `CmuxPlugin`, and the terminal spawn hook
  contract `CmuxTerminalCommandProvider` / `CmuxTerminalSpawnContext` in
  `Packages/macOS/CmuxFoundation/Sources/CmuxFoundation/Plugin/`; the single
  startup loading entry `CmuxBuiltinPlugins.register(into:)`; and the
  `TerminalSurface` spawn-hook call site. The core contains no plugin logic.
- **This repository** contains the plugin implementations. Each plugin lives in
  `plugins/<name>/` with a `manifest.json` (identity, version, host API version,
  hooks, settings) and a self-contained Swift package.
- `plugins/tmux` imports `CmuxPluginAPI`, which mirrors the core contract
  (`host.apiVersion` in the manifest pins which contract revision it targets).
  See `docs/plugins.md` in the core repository for the full plugin documentation.

## Using a plugin

Plugins read their settings from `~/.config/cmux/cmux.json` (or `CmuxSettings`
managed defaults). For example, the tmux plugin:

```json
{
  "tmux": {
    "enabled": true,
    "sessionPrefix": "cmdr",
    "sessionTemplate": "{prefix}-{workspace}-{surface}"
  }
}
```

## Repository layout

```
plugins/<name>/manifest.json     plugin metadata (id, version, host API, hooks, settings)
plugins/<name>/Package.swift     self-contained Swift package
plugins/<name>/Sources/          plugin implementation
plugins/<name>/Tests/            package tests
scripts/validate_manifests.py    manifest checker used by PR Checks
.github/workflows/pr-checks.yml  lightweight Ubuntu CI (manifest check + swift test)
```

## Checks

```bash
python3 scripts/validate_manifests.py
swift test --package-path plugins/tmux
```

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) (中文: [CONTRIBUTING_cn.md](CONTRIBUTING_cn.md)).

## License

MIT — see [LICENSE](LICENSE).

Copyright (c) 2026 carboncmdr and contributors
