# 在 Claude Code 中安装与使用

这份文档说明如何把 `mean-girl` 接入 Claude Code CLI，并且尽量做到开箱即用。

Claude Code 当前官方支持的相关能力包括：

- 项目级和用户级 slash commands
- 项目级和用户级 subagents
- 项目级 `CLAUDE.md` memory

这个仓库已经内置了完整的 Claude Code 兼容层，目录在：

```text
integrations/claude-code/
```

其中包括：

- `commands/mean-girl.md`
- `commands/mean-help.md`
- `commands/mean-girl-high.md`
- `commands/mean-girl-low.md`
- `commands/mean-girl-rewrite.md`
- `commands/mean-girl-chat.md`
- `agents/mean-girl.md`
- `CLAUDE.example.md`

## 1. 先安装 Claude Code

请先按 Anthropic 官方文档完成 Claude Code 的安装和登录。

完成后，建议确保你能正常运行 Claude Code CLI。

## 2. 推荐目录结构

```text
your-project/
├── .claude/
│   ├── agents/
│   └── commands/
├── vendor/
│   └── mean-girl/
└── ...
```

也就是说，这个仓库最推荐先 vendoring 到：

```text
your-project/vendor/mean-girl
```

## 3. 安装项目级 slash commands

把这些文件：

- `integrations/claude-code/commands/mean-girl.md`
- `integrations/claude-code/commands/mean-help.md`
- `integrations/claude-code/commands/mean-girl-high.md`
- `integrations/claude-code/commands/mean-girl-low.md`
- `integrations/claude-code/commands/mean-girl-rewrite.md`
- `integrations/claude-code/commands/mean-girl-chat.md`

复制到：

```text
your-project/.claude/commands/
```

如果你希望个人全局复用，也可以复制到：

```text
~/.claude/commands/
```

## 4. 安装项目级 subagent

把：

- `integrations/claude-code/agents/mean-girl.md`

复制到：

```text
your-project/.claude/agents/
```

如果你希望个人全局复用，也可以复制到：

```text
~/.claude/agents/
```

## 5. 安装项目记忆

把：

- `integrations/claude-code/CLAUDE.example.md`

复制为：

```text
your-project/CLAUDE.md
```

或者把内容合并进已有的 `CLAUDE.md`。

这样 Claude Code 更容易主动发现项目里有一套 mean-girl 兼容层。

## 6. 最友好的使用方式

### 主命令

```text
/mean-girl 她明明很假还装得很真诚
/mean-girl 我前任又给我发消息了
```

它会：

- 自动判断 `rewrite` 或 `chat`
- 默认使用 `medium`
- 保留用户原语言

### 帮助命令

```text
/mean-help
```

它会：

- 告诉你主命令怎么用
- 解释 `low / medium / high`
- 给出常见示例

### 强度快捷命令

```text
/mean-girl-low 她真的很爱装
/mean-girl-high 她讲话总轻飘飘地压人
```

### 显式模式命令

```text
/mean-girl-rewrite 她总爱抢我风头
/mean-girl-chat 我前任又来找我了
```

## 7. 使用 subagent

如果你安装了 subagent，也可以直接这样调用：

```text
Use the mean-girl subagent to rewrite at medium mean level: 她明明很普通却很自信
Use the mean-girl subagent to reply at high mean level to: 我前任又给我发消息了
```

这种方式更适合：

- 你已经有一套自己的 slash commands 体系
- 你想把 mean-girl 当成一个专职风格子代理

## 8. 如果仓库路径不是 `./vendor/mean-girl`

当前兼容层默认假设仓库位于：

```text
./vendor/mean-girl
```

如果你实际放在别处，比如：

```text
./tools/mean-girl
```

请同步修改这些文件里的路径：

- `integrations/claude-code/commands/mean-girl.md`
- `integrations/claude-code/commands/mean-help.md`
- `integrations/claude-code/commands/mean-girl-high.md`
- `integrations/claude-code/commands/mean-girl-low.md`
- `integrations/claude-code/commands/mean-girl-rewrite.md`
- `integrations/claude-code/commands/mean-girl-chat.md`
- `integrations/claude-code/agents/mean-girl.md`
- `integrations/claude-code/CLAUDE.example.md`

## 9. 常见问题

### `/mean-girl` 找不到

先检查：

- `.claude/commands/` 里是否真的有 `mean-girl.md`
- 你是不是在正确的项目根目录启动 Claude Code
- 如果刚复制完文件，重新开一个 Claude Code 会话

### Claude 没有主动想到这个能力

优先确认：

- `CLAUDE.md` 已安装或已合并
- `mean-girl` subagent 已安装
- 你调用的是项目级目录，不是错放到了别的仓库里

### 想要更狠一点

直接用：

```text
/mean-girl-high <text>
```

或者：

```text
/mean-girl /high <text>
```

## 10. 相关文档

- [安装导航](./install.md)
- [Codex 教程](./codex.md)
- [OpenClaw 教程](./openclaw.md)
- [Claude 兼容层说明](../integrations/claude-code/README.md)
