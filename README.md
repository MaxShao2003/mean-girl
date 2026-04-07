
<div align="center">

# Mean Girl.skill

> *"你们搞大模型的就是码奸，你们已经害死前端兄弟了，还要害死后端兄弟，测试兄弟，运维兄弟，害死网安兄弟，害死ic兄弟，最后害死自己害死全人类"*

[![MIT License](https://img.shields.io/badge/license-MIT-black.svg)](./LICENSE)
[![Codex](https://img.shields.io/badge/Codex-supported-10a37f.svg)](./docs/codex.md)
[![Claude Code](https://img.shields.io/badge/Claude%20Code-supported-d97706.svg)](./docs/claude-code.md)
[![OpenClaw](https://img.shields.io/badge/OpenClaw-supported-2563eb.svg)](./docs/openclaw.md)
[![Language](https://img.shields.io/badge/README-ZH%20default-ec4899.svg)](./README.md)

> 把直白的话，说得更漂亮一点。也更毒一点。

[中文默认](./README.md) | [中文镜像](./README_ZH.md) | [English](./README_EN.md)

</div>

---

#  Skill







如果你想做一个真正可安装、可复用、可开源分发的 mean-girl 风格 skill，  
如果你不想每次都手写一大段 prompt，  
如果你希望它既能改写，也能对话，还能在 Codex、Claude Code、OpenClaw 三端落地，

那这就是为这个目标打磨出来的一套产品化 skill 包。

`mean-girl` 不是单条 prompt，而是一整套可发布能力：

- 支持 `rewrite` 和 `chat` 两种模式
- 支持 `low / medium / high` 三档 mean 程度
- 支持主命令、help、快捷强度命令
- 支持公共网络语料 + 本地 fallback
- 支持 Codex、Claude Code、OpenClaw 三端安装和调用

---

## 快速导航

- [这是什么](#这是什么)
- [支持的平台](#支持的平台)
- [安装方式](#安装方式)
- [怎么使用](#怎么使用)
- [效果预期](#效果预期)
- [语料来源](#语料来源)
- [仓库结构](#仓库结构)
- [验证方式](#验证方式)
- [更多文档](#更多文档)

---

## 这是什么

`mean-girl` 是一个面向 agent / skill 生态设计的风格技能包。

它解决的是两类需求：

### 1. Rewrite

把用户原本很直白、很普通、很情绪化的话，翻译成更有 mean-girl 姿态的表达。

它不是简单换同义词，而是会把语气变成：

- 更冷
- 更稳
- 更阴阳
- 更像“社交判断”而不是直接骂人

### 2. Chat

让用户直接和一个 mean-girl persona 对话。

它适合这些场景：

- 前任又出现了
- 假朋友开始演了
- 同事抢功劳
- 朋友圈开始阴阳
- 需要一句漂亮但不好惹的回复

---

## 支持的平台

| 平台 | 推荐安装位置 | 主入口 | 详细教程 |
| --- | --- | --- | --- |
| Codex | `~/.codex/skills/mean-girl` | `Use $mean-girl "<text>"` | [Codex 教程](./docs/codex.md) |
| Claude Code | 项目内 vendoring + `.claude/commands/` / `.claude/agents/` | `/mean-girl <text>` | [Claude Code 教程](./docs/claude-code.md) |
| OpenClaw | `skills/mean-girl`、`~/.openclaw/skills/mean-girl` 或 `skills.load.extraDirs` | `/mean_girl <text>` 或 `/skill mean-girl <text>` | [OpenClaw 教程](./docs/openclaw.md) |

补充说明：

- Codex 使用 skill 原生命名 `$mean-girl`
- Claude Code 通过兼容层暴露 `/mean-girl`
- OpenClaw 会把 `mean-girl` 规范化为 `/mean_girl`
- OpenClaw 最稳的回退方式始终是 `/skill mean-girl ...`

---

## 安装方式

### 在 Codex 中安装

把整个仓库复制到：

```text
~/.codex/skills/mean-girl
```

然后开启一个新的 Codex 会话。

详细说明见：

- [Codex 教程](./docs/codex.md)

### 在 Claude Code 中安装

推荐目录结构：

```text
your-project/
├── .claude/
│   ├── commands/
│   └── agents/
├── vendor/
│   └── mean-girl/
└── ...
```

你需要：

1. 把仓库 vendoring 到 `your-project/vendor/mean-girl`
2. 把 `integrations/claude-code/commands/*` 复制到 `your-project/.claude/commands/`
3. 可选把 `integrations/claude-code/agents/mean-girl.md` 复制到 `your-project/.claude/agents/`
4. 可选把 `integrations/claude-code/CLAUDE.example.md` 合并进 `CLAUDE.md`

详细说明见：

- [Claude Code 教程](./docs/claude-code.md)

### 在 OpenClaw 中安装

你可以选择任意一种方式：

1. 工作区安装：`your-project/skills/mean-girl`
2. 用户级安装：`~/.openclaw/skills/mean-girl`
3. 配置加载：通过 `skills.load.extraDirs` 指向包含 `mean-girl/` 的父目录

详细说明见：

- [OpenClaw 教程](./docs/openclaw.md)
- [OpenClaw 配置示例](./integrations/openclaw/openclaw.example.json)

---

## 怎么使用

### 最推荐的默认入口

如果你不想记太多参数，直接用主命令：

```text
Use $mean-girl "她明明很假还装得很真诚"
Use $mean-girl "我前任又给我发消息了"
Use $mean-girl /high "她讲话总轻飘飘地压人"
Use $mean-girl /help
```

对应到不同平台：

- Codex：`Use $mean-girl "<text>"`
- Claude Code：`/mean-girl <text>`
- OpenClaw：`/mean_girl <text>`

### 默认行为

如果用户没有手动指定：

- 自动判断 `rewrite` 或 `chat`
- 默认 mean 等级为 `medium`
- 默认优先尝试公共网络来源
- 网络不可用时自动回退本地语料

### 显式命令

如果你要强制控制模式或强度：

```text
Use $mean-girl /rewrite "<text>"
Use $mean-girl /chat "<message>"
Use $mean-girl /low "<text>"
Use $mean-girl /medium "<text>"
Use $mean-girl /high "<text>"
Use $mean-girl /public "<text>"
Use $mean-girl /local "<text>"
```

Claude Code 和 OpenClaw 兼容层也沿用了同一套 `/help`、`/low`、`/medium`、`/high`、`/rewrite`、`/chat` 语义。

### help

如果你是第一次使用，建议先运行：

- Codex：`Use $mean-girl /help`
- Claude Code：`/mean-help`
- OpenClaw：`/mean_girl /help` 或 `/skill mean-girl /help`

---

## 效果预期

### Rewrite 模式

输入：

```text
她明明很普通却很自信
```

你会得到的不是简单同义词替换，而是更像：

- 带一点优越感
- 带一点假关心
- 带一点轻飘飘的社交降级

适合：

- caption
- 回怼
- 阴阳回复
- 装体面的拒绝

### Chat 模式

输入：

```text
我前任又给我发消息了
```

你会得到的是一条 mean-girl persona 的回话，而不是分析解释。

它的目标感觉是：

- 冷静
- 机智
- 不费力
- 有点居高临下

### Mean 等级

| 档位 | 说明 |
| --- | --- |
| `low` | 轻度 mean，优雅、可否认、偏“有点阴” |
| `medium` | 默认档，明显更 mean，适合大多数日常场景 |
| `high` | 更毒但更高级，假关心、反手夸、轻飘飘压人、社交降级更强 |

---

## 语料来源

这个 skill 不是只靠本地几条 seed。

默认策略是：

### Rewrite 侧

1. 自定义 endpoint
2. QuoteGarden
3. Quotable
4. Wikiquote / MediaWiki API
5. ZenQuotes
6. API Ninjas Quotes
7. 本地 fallback

### Chat 侧

1. 自定义 dialogue endpoint
2. Hugging Face datasets-server
3. Wikiquote / MediaWiki API
4. 本地 fallback

### 中文高强度补强

当请求是 `high + 中文` 时，会自动并入专用大语料：

1. `assets/high_cn_templates.json`
2. `assets/high_cn_dialogue_templates.json`

当前规模：

- 高档中文 rewrite 模板：`1280` 条
- 高档中文 dialogue 模板：`240` 条

原则上，最终输出始终是综合生成，不是照抄源句。

---

## 仓库结构

```text
mean-girl/
├── .github/
├── agents/
├── assets/
├── docs/
├── examples/
├── integrations/
│   ├── claude-code/
│   └── openclaw/
├── references/
├── schemas/
├── scripts/
├── CHANGELOG.md
├── CODE_OF_CONDUCT.md
├── CONTRIBUTING.md
├── LICENSE
├── README.md
├── README_ZH.md
├── README_EN.md
├── SECURITY.md
└── SKILL.md
```

---

## 验证方式

本地验证：

```powershell
./scripts/validate-package.ps1
```

也可以手动测试检索脚本：

```powershell
./scripts/fetch-quote-context.ps1 -Query "fake friend polished dismissal" -MeanLevel high -Limit 5 -Provider Local
./scripts/fetch-dialogue-context.ps1 -Query "my ex texted me again" -MeanLevel high -Limit 5
```

---

## 更多文档

- [安装导航](./docs/install.md)
- [Commands 使用说明](./docs/commands.md)
- [Codex 教程](./docs/codex.md)
- [Claude Code 教程](./docs/claude-code.md)
- [OpenClaw 教程](./docs/openclaw.md)
- [发布说明](./docs/releasing.md)

---

## 许可证

本项目使用 [MIT License](./LICENSE)。
