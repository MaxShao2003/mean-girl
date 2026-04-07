# 在 Codex 中安装与使用

这份文档专门说明如何在 Codex 桌面端或 Codex CLI 中安装并使用 `mean-girl`。

## 适用范围

- Codex 桌面端
- Codex CLI
- 共享同一份本地 skill 包的环境

## 1. 先安装 Codex

如果你还没有安装 Codex CLI，可先按 OpenAI 官方说明安装：

```bash
npm install -g @openai/codex
```

然后登录：

```bash
codex --login
```

如果你使用的是 Codex 桌面端，也建议确保已经完成账号登录。

## 2. 安装 mean-girl skill

把整个仓库目录复制到：

```text
$CODEX_HOME/skills/mean-girl
```

如果环境里没有显式设置 `CODEX_HOME`，常见路径是：

```text
~/.codex/skills/mean-girl
```

Windows 上常见路径是：

```text
C:\Users\<你的用户名>\.codex\skills\mean-girl
```

当前机器上的安装示例路径是：

```text
C:\Users\temp\.codex\skills\mean-girl
```

安装完成后，目录里至少要有这些关键文件：

- `SKILL.md`
- `agents/openai.yaml`
- `assets/launcher_presets.json`
- `schemas/launcher-presets.schema.json`
- `scripts/fetch-quote-context.ps1`
- `scripts/fetch-dialogue-context.ps1`

## 3. 验证安装

在 skill 根目录执行：

```powershell
./scripts/validate-package.ps1
```

如果你修改过仓库内容，建议重新启动一次 Codex 会话，让技能重新被发现。

如果你已经把 skill 安装到共享目录，也可以在安装目录再跑一遍：

```powershell
& "$HOME/.codex/skills/mean-girl/scripts/validate-package.ps1" -Root "$HOME/.codex/skills/mean-girl"
```

## 4. 最推荐的用法

日常直接用主命令：

```text
Use $mean-girl "她明明很假还装得很真诚"
Use $mean-girl "我前任又给我发消息了"
Use $mean-girl /high "她讲话总轻飘飘地压人"
Use $mean-girl /help
```

默认行为：

- 不写模式时自动判断 `rewrite` 或 `chat`
- 不写等级时默认使用 `medium`
- 默认优先尝试公共网络来源
- 网络不可用时自动回退本地语料

## 5. 显式控制

如果你想手动指定模式或强度，可以这样写：

```text
Use $mean-girl /rewrite "她总爱抢我风头"
Use $mean-girl /chat "我前任又来找我了"
Use $mean-girl /low "她真的很爱装"
Use $mean-girl /medium "她真的很爱装"
Use $mean-girl /high "她真的很爱装"
Use $mean-girl /public "她刚刚那句夸我也太假了"
Use $mean-girl /local "fake friend polished dismissal"
```

## 6. 常见问题

### 看不到 skill

优先检查：

- 文件夹名必须是 `mean-girl`
- 根目录必须有 `SKILL.md`
- 你复制的是整个仓库，而不是只复制某几个文件
- 修改安装目录后，重新开一个 Codex 会话

### 命令没有按预期走 `chat` 或 `rewrite`

如果自动判断和你的预期不一致，直接显式指定：

```text
Use $mean-girl /rewrite "<text>"
Use $mean-girl /chat "<message>"
```

### 觉得还不够狠

直接切到：

```text
Use $mean-girl /high "<text>"
```

`high` 会优先使用更强的阴阳怪气、假关心、反手夸和社交降级语料。

## 7. 相关文档

- [总安装导航](./install.md)
- [Commands 使用说明](./commands.md)
- [Claude Code 教程](./claude-code.md)
- [OpenClaw 教程](./openclaw.md)
