# Tmux Sessions（中文）

让每个普通终端在持久的 tmux 会话里运行，app 重启后能接回同一会话。

## 行为

- **新建终端**：`tmux new-session -A -s <name> -c <cwd>`（会话不存在就创建、存在就 attach）。
- **恢复终端**（`isRestore == true`）：仅在 `tmux has-session -t <name>` 命中时 `exec tmux attach-session -t <name>`，否则回落普通 shell——恢复时绝不新建 tmux 会话。
- **tmux 缺失**：向 stderr 打印一行告警，并回落普通 shell。
- **不碰的终端**：显式启动命令（socket 命令、agent resume、布局命令等，`hasExplicitCommand`）与远程终端（`isRemoteTerminal`）原样放行。
- **会话名**：由持久化的 workspace / surface UUID 经模板生成（默认 `{prefix}-{workspace}-{surface}`，前缀 `cmdr`），非法字符规整为 `-`，多 tab 各自独立且重启后稳定。

## 设置（`~/.config/cmux/cmux.json`）

```json
{
  "tmux": {
    "enabled": true,
    "sessionPrefix": "cmdr",
    "sessionTemplate": "{prefix}-{workspace}-{surface}"
  }
}
```

`tmux.enabled` 默认 `false`（关闭时终端行为完全不变）。

## 测试

```bash
swift test --package-path plugins/tmux
```
