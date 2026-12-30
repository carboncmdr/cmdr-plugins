# Cmdr Plugins

<p align="center">Cmdr（基于 libghostty 的终端）的插件仓库 —— Everything is a Plugin / 一切皆插件。</p>

<p align="center">
  简体中文 | <a href="README.md">English</a>
</p>

---

## 这是什么

本仓库放 Cmdr 的 **Plugin**。Cmdr 的核心保持极简（libghostty 终端、窗口 / 标签 / 会话骨架、设置与命令行入口，以及 Plugin 宿主与 API），其余能力一律以 Plugin 形式提供。

**口号：Everything is a Plugin（一切皆插件）。**

## 插件清单

| 插件 | 目录 | 状态 | 做什么 |
| --- | --- | --- | --- |
| Tmux Sessions | [`plugins/tmux`](plugins/tmux/) | 1.0.0 | 让每个普通终端在持久的 tmux 会话里运行，重启恢复时接回同一会话，tmux 缺失时回落普通 shell |

## 与 Cmdr 核心的关系

- **核心侧**（[carboncmdr/cmdr](https://github.com/carboncmdr/cmdr)）只保留宿主与 hook 接缝：
  `Packages/macOS/CmuxFoundation/Sources/CmuxFoundation/Plugin/` 里的 `CmuxPluginHost`、`CmuxPluginManifest`、`CmuxPlugin`，以及终端 spawn hook 合约 `CmuxTerminalCommandProvider` / `CmuxTerminalSpawnContext`；唯一的启动加载入口 `CmuxBuiltinPlugins.register(into:)`；以及 `TerminalSurface` 的 spawn hook 调用点。核心不含任何插件逻辑。
- **本仓库**放插件实现。每个插件位于 `plugins/<name>/`，含一个 `manifest.json`（身份、版本、宿主 API 版本、hook、设置）与一个自包含 Swift 包。
- `plugins/tmux` 引用 `CmuxPluginAPI`，它镜像核心侧合约（manifest 里的 `host.apiVersion` 标明所针对的合约版本）。完整插件文档见核心仓库的 `docs/plugins.md`。

## 使用插件

插件从 `~/.config/cmux/cmux.json`（或 `CmuxSettings` 托管默认值）读取设置。以 tmux 插件为例：

```json
{
  "tmux": {
    "enabled": true,
    "sessionPrefix": "cmdr",
    "sessionTemplate": "{prefix}-{workspace}-{surface}"
  }
}
```

## 仓库结构

```
plugins/<name>/manifest.json     插件元数据（id、版本、宿主 API、hook、设置）
plugins/<name>/Package.swift     自包含 Swift 包
plugins/<name>/Sources/          插件实现
plugins/<name>/Tests/            包测试
scripts/validate_manifests.py    PR 门禁使用的 manifest 校验脚本
.github/workflows/pr-checks.yml  轻量 Ubuntu CI（manifest 校验 + swift test）
```

## 本地检查

```bash
python3 scripts/validate_manifests.py
swift test --package-path plugins/tmux
```

## 贡献指南

见 [CONTRIBUTING_cn.md](CONTRIBUTING_cn.md)（English: [CONTRIBUTING.md](CONTRIBUTING.md)）。

## 许可证

MIT —— 见 [LICENSE](LICENSE)。

版权行：`Copyright (c) 2026 carboncmdr and contributors`
