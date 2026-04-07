# 安装导航

这份文档是 `mean-girl` 的总安装入口。现在这个产品支持三类宿主：

- Codex
- Claude Code
- OpenClaw

## 平台对照

| 宿主 | 推荐安装方式 | 主入口 | 详细教程 |
| --- | --- | --- | --- |
| Codex | 复制到 `~/.codex/skills/mean-girl` | `Use $mean-girl "<text>"` | [Codex 教程](./codex.md) |
| Claude Code | vendoring 仓库 + 复制 `.claude/commands/` 与 `.claude/agents/` | `/mean-girl <text>` | [Claude Code 教程](./claude-code.md) |
| OpenClaw | 复制到 `skills/mean-girl`、`~/.openclaw/skills/mean-girl` 或通过 `skills.load.extraDirs` 加载 | `/mean_girl <text>` 或 `/skill mean-girl <text>` | [OpenClaw 教程](./openclaw.md) |

## 最短上手路线

### 你在 Codex

1. 复制整个仓库到 `~/.codex/skills/mean-girl`
2. 重新开启一个 Codex 会话
3. 直接输入：

```text
Use $mean-girl "她明明很假还装得很真诚"
```

### 你在 Claude Code

1. 把仓库 vendored 到 `your-project/vendor/mean-girl`
2. 把 `integrations/claude-code/commands/*` 复制到 `your-project/.claude/commands/`
3. 可选地把 `integrations/claude-code/agents/mean-girl.md` 复制到 `your-project/.claude/agents/`
4. 在项目里直接输入：

```text
/mean-girl 她明明很假还装得很真诚
```

### 你在 OpenClaw

1. 把仓库复制到 `your-project/skills/mean-girl` 或 `~/.openclaw/skills/mean-girl`
2. 开一个新的 OpenClaw 会话
3. 输入：

```text
/mean_girl 她明明很假还装得很真诚
```

如果单独 slash command 没出现，就用：

```text
/skill mean-girl 她明明很假还装得很真诚
```

## 安装后先做什么

无论在哪个宿主里，第一次都建议先跑帮助命令：

- Codex：`Use $mean-girl /help`
- Claude Code：`/mean-help`
- OpenClaw：`/mean_girl /help` 或 `/skill mean-girl /help`

然后试两条典型输入：

- 改写：`她明明很假还装得很真诚`
- 对话：`我前任又给我发消息了`

## 验证包完整性

在 skill 根目录运行：

```powershell
./scripts/validate-package.ps1
```

## 继续阅读

- [Codex 教程](./codex.md)
- [Claude Code 教程](./claude-code.md)
- [OpenClaw 教程](./openclaw.md)
- [Commands 使用说明](./commands.md)
