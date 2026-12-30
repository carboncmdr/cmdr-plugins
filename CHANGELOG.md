# Changelog

All notable changes to Cmdr Plugins are documented here.

## [0.1.0] - 2026-12-30

### 初始结构 + tmux 插件

- **仓库初始结构**：双语 README、MIT LICENSE、CONTRIBUTING（中英）、CHANGELOG、VERSION、`.gitignore`、manifest 校验脚本与轻量 Ubuntu PR Checks。
- **新增 `plugins/tmux`（CmuxTmuxPlugin 1.0.0）**：从 cmdr 核心仓库（#216）迁出 —— 普通终端启动走 tmux spawn hook（`tmux new-session -A -s <name>`），恢复终端仅在 `tmux has-session` 命中时接回否则回落普通 shell，tmux 缺失打印一行告警并回落普通 shell；`tmux.enabled` 默认关，会话名由持久化 workspace / surface UUID 经模板 `{prefix}-{workspace}-{surface}` 生成，多 tab 各自独立。
