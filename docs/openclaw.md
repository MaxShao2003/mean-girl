# 在 OpenClaw 中安装与使用

这份文档说明如何把 `mean-girl` 安装到 OpenClaw，并以真正可用的方式调用它。

## OpenClaw 侧的关键事实

按照 OpenClaw 当前文档：

- 技能可以放在工作区 `skills/` 目录下
- 也可以放在用户级 `~/.openclaw/skills/`
- 也可以通过 `openclaw.json` 的 `skills.load.extraDirs` 额外加载
- 技能可通过 `openclaw skills list`、`openclaw skills info <name>`、`openclaw skills check` 检查
- 可通过通用命令 `/skill <name> ...` 调用
- `user-invocable` 技能还会暴露成用户 slash command

本仓库已经在 [SKILL.md](../SKILL.md) 中显式声明：

- `user-invocable: true`

因此在 OpenClaw 中，`mean-girl` 既可以被当作普通 skill 调用，也可以作为用户 slash command 暴露。

## 1. 先安装 OpenClaw

请先按 OpenClaw 官方文档完成安装、登录和初次配置。

完成后，建议先能正常运行：

```bash
openclaw --help
```

## 2. 选择一种安装方式

### 方案 A：工作区安装

这是最适合项目内共享的方式。

把整个仓库复制到你的项目目录：

```text
your-project/
├── skills/
│   └── mean-girl/
└── ...
```

也就是最终路径类似：

```text
your-project/skills/mean-girl/SKILL.md
```

优点：

- 跟项目一起走
- 团队成员最容易复现
- 不需要改全局配置

### 方案 B：用户级安装

这是最适合个人全局复用的方式。

把整个仓库复制到：

```text
~/.openclaw/skills/mean-girl
```

优点：

- 一个安装，多个项目复用
- 不需要每个仓库都 vendoring 一份

### 方案 C：使用 `skills.load.extraDirs`

如果你不想移动仓库位置，可以把仓库保留在任意路径，然后在 OpenClaw 配置里添加技能目录父级。

常见配置文件位置是：

- `~/.openclaw/openclaw.json`

示例配置文件见：

- [integrations/openclaw/openclaw.example.json](../integrations/openclaw/openclaw.example.json)

你要做的是把 `skills.load.extraDirs` 指向“包含 `mean-girl/` 这个技能目录的父目录”，例如：

```json
{
  "skills": {
    "load": {
      "extraDirs": [
        "C:/Users/your-name/Documents/skill-packs"
      ]
    }
  }
}
```

如果该目录下存在：

```text
C:/Users/your-name/Documents/skill-packs/mean-girl/SKILL.md
```

那么 OpenClaw 就能发现这个 skill。

## 3. 验证 OpenClaw 已发现技能

安装完成后，建议执行这些命令：

```bash
openclaw skills list --eligible
openclaw skills info mean-girl
openclaw skills check
```

如果你刚刚复制完技能目录，最好开启一个新的 OpenClaw 会话。

## 4. 在 OpenClaw 中怎么调用

### 推荐调用 1：用户 slash command

由于 OpenClaw 会把用户可调用技能名规范化成小写字母、数字和下划线，`mean-girl` 会变成：

```text
/mean_girl
```

所以最推荐直接这样用：

```text
/mean_girl 她明明很假还装得很真诚
/mean_girl /high 她讲话总轻飘飘地压人
/mean_girl /help
```

### 推荐调用 2：通用技能命令

如果你所在的 OpenClaw 版本或界面只暴露通用技能入口，则使用：

```text
/skill mean-girl 她明明很假还装得很真诚
/skill mean-girl /high 她讲话总轻飘飘地压人
/skill mean-girl /help
```

这条路径最稳，因为它不依赖单独的 slash command 是否被渲染出来。

## 5. 最常用的使用姿势

主命令：

```text
/mean_girl 她明明很假还装得很真诚
/mean_girl 我前任又给我发消息了
```

帮助命令：

```text
/mean_girl /help
```

显式控制：

```text
/mean_girl /rewrite 她总爱抢我风头
/mean_girl /chat 我前任又来找我了
/mean_girl /low 她真的很爱装
/mean_girl /medium 她真的很爱装
/mean_girl /high 她真的很爱装
/mean_girl /public 她刚刚那句夸我也太假了
/mean_girl /local fake friend polished dismissal
```

## 6. OpenClaw 下的常见问题

### `/mean_girl` 不存在

先检查：

- `SKILL.md` 是否确实在技能目录根部
- `SKILL.md` 中是否保留了 `user-invocable: true`
- 是否开启了新会话

如果还是不行，直接改用：

```text
/skill mean-girl <你的输入>
```

### `openclaw skills info mean-girl` 查不到

优先检查：

- 技能目录名就是 `mean-girl`
- 你加载的是父目录，不是技能目录本身
- 如果使用 `skills.load.extraDirs`，它应该指向“装很多技能包的目录”，不是只指向单个文件

### 会话里看不到这个技能

如果你的 OpenClaw 环境启用了技能 allowlist，请把 `mean-girl` 加进允许列表。

## 7. 本仓库为 OpenClaw 准备了什么

- 根目录 [SKILL.md](../SKILL.md) 已具备可调用技能元信息
- [integrations/openclaw/README.md](../integrations/openclaw/README.md) 提供 OpenClaw 专项说明
- [integrations/openclaw/openclaw.example.json](../integrations/openclaw/openclaw.example.json) 提供配置示例
- 默认命令体系和 `/help` 已与 Codex 版本保持一致

## 8. 相关文档

- [总安装导航](./install.md)
- [Codex 教程](./codex.md)
- [Claude Code 教程](./claude-code.md)
