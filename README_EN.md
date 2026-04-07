# Mean Girl Skill

> Say it prettier. And meaner.

[![MIT License](https://img.shields.io/badge/license-MIT-black.svg)](./LICENSE)
[![Codex](https://img.shields.io/badge/Codex-supported-10a37f.svg)](./docs/codex.en.md)
[![Claude Code](https://img.shields.io/badge/Claude%20Code-supported-d97706.svg)](./docs/claude-code.en.md)
[![OpenClaw](https://img.shields.io/badge/OpenClaw-supported-2563eb.svg)](./docs/openclaw.en.md)
[![Language](https://img.shields.io/badge/README-English-ec4899.svg)](./README_EN.md)

[Chinese Default](./README.md) | [Chinese Mirror](./README_ZH.md) | [English](./README_EN.md)

If you want a real mean-girl style skill that is installable, reusable, and open-source ready,  
if you do not want to hand-write a giant prompt every time,  
if you want both rewriting and in-character chat across Codex, Claude Code, and OpenClaw,

this repository is the productized version of that idea.

`mean-girl` is not just a prompt. It is a full skill package:

- supports both `rewrite` and `chat`
- supports `low / medium / high` mean levels
- supports a main command, help flow, and intensity shortcuts
- supports public network corpora plus local fallback
- supports installation and usage in Codex, Claude Code, and OpenClaw

---

## Quick Navigation

- [What This Is](#what-this-is)
- [Supported Hosts](#supported-hosts)
- [Installation](#installation)
- [How To Use It](#how-to-use-it)
- [Expected Experience](#expected-experience)
- [Source Strategy](#source-strategy)
- [Repository Layout](#repository-layout)
- [Validation](#validation)
- [More Docs](#more-docs)

---

## What This Is

`mean-girl` is a style skill package designed for agent / skill ecosystems.

It solves two main problems:

### 1. Rewrite

Turn blunt, plain, or emotionally flat wording into a more polished mean-girl delivery.

It is not just synonym swapping. It changes the posture into something:

- colder
- steadier
- more backhanded
- more like social judgment than direct insult

### 2. Chat

Let the user talk directly to a mean-girl persona.

Typical scenes include:

- the ex is back
- the fake friend is performing again
- the coworker stole credit
- the social post is suddenly shady
- the user needs one elegant but cutting reply

---

## Supported Hosts

| Host | Recommended install location | Main entrypoint | Guide |
| --- | --- | --- | --- |
| Codex | `~/.codex/skills/mean-girl` | `Use $mean-girl "<text>"` | [Codex Guide](./docs/codex.en.md) |
| Claude Code | vendor the repo and install `.claude/commands/` / `.claude/agents/` assets | `/mean-girl <text>` | [Claude Code Guide](./docs/claude-code.en.md) |
| OpenClaw | `skills/mean-girl`, `~/.openclaw/skills/mean-girl`, or `skills.load.extraDirs` | `/mean_girl <text>` or `/skill mean-girl <text>` | [OpenClaw Guide](./docs/openclaw.en.md) |

Notes:

- Codex uses the native skill name `$mean-girl`
- Claude Code exposes `/mean-girl` through the compatibility layer
- OpenClaw normalizes `mean-girl` into `/mean_girl`
- the most stable OpenClaw fallback is always `/skill mean-girl ...`

---

## Installation

### Install in Codex

Copy the full repository into:

```text
~/.codex/skills/mean-girl
```

Then start a fresh Codex session.

Full guide:

- [Codex Guide](./docs/codex.en.md)

### Install in Claude Code

Recommended layout:

```text
your-project/
├── .claude/
│   ├── commands/
│   └── agents/
├── vendor/
│   └── mean-girl/
└── ...
```

You should:

1. vendor this repository into `your-project/vendor/mean-girl`
2. copy `integrations/claude-code/commands/*` into `your-project/.claude/commands/`
3. optionally copy `integrations/claude-code/agents/mean-girl.md` into `your-project/.claude/agents/`
4. optionally merge `integrations/claude-code/CLAUDE.example.md` into `CLAUDE.md`

Full guide:

- [Claude Code Guide](./docs/claude-code.en.md)

### Install in OpenClaw

You can choose any of these:

1. workspace install: `your-project/skills/mean-girl`
2. user-level install: `~/.openclaw/skills/mean-girl`
3. config-based loading via `skills.load.extraDirs`

Full guide:

- [OpenClaw Guide](./docs/openclaw.en.md)
- [OpenClaw Config Example](./integrations/openclaw/openclaw.example.json)

---

## How To Use It

### Recommended default entry

If you do not want to remember many parameters, use the main command:

```text
Use $mean-girl "She is fake and still acting sincere."
Use $mean-girl "My ex texted me again."
Use $mean-girl /high "She keeps sounding weightless while talking down to people."
Use $mean-girl /help
```

Cross-host equivalents:

- Codex: `Use $mean-girl "<text>"`
- Claude Code: `/mean-girl <text>`
- OpenClaw: `/mean_girl <text>`

### Default behavior

If the user does not manually specify settings, the product will:

- infer `rewrite` or `chat`
- default to `medium`
- prefer public network sources first
- fall back to local corpora when remote retrieval is unavailable

### Explicit commands

If you want to force mode or intensity:

```text
Use $mean-girl /rewrite "<text>"
Use $mean-girl /chat "<message>"
Use $mean-girl /low "<text>"
Use $mean-girl /medium "<text>"
Use $mean-girl /high "<text>"
Use $mean-girl /public "<text>"
Use $mean-girl /local "<text>"
```

The Claude Code and OpenClaw compatibility layers reuse the same `/help`, `/low`, `/medium`, `/high`, `/rewrite`, and `/chat` semantics.

### Help

If this is the first run, start with:

- Codex: `Use $mean-girl /help`
- Claude Code: `/mean-help`
- OpenClaw: `/mean_girl /help` or `/skill mean-girl /help`

---

## Expected Experience

### Rewrite

Input:

```text
She is painfully average but so confident.
```

The output is not simple synonym replacement. It should feel more:

- superior
- faux-concerned
- socially dismissive
- polished enough to sound deliberate

Good use cases:

- captions
- clapbacks
- shady replies
- elegant refusals

### Chat

Input:

```text
My ex texted me again.
```

The result should be a mean-girl persona reply, not a dry explanation.

The target feel is:

- calm
- witty
- effortless
- a little socially above the mess

### Mean Levels

| Level | Description |
| --- | --- |
| `low` | lightly mean, polished, deniable |
| `medium` | the default everyday level, clearly meaner |
| `high` | harsher but more elevated, with stronger faux concern, backhanded praise, smiling malice, and social demotion |

---

## Source Strategy

This skill is not powered by a tiny local seed list alone.

Default strategy:

### Rewrite side

1. custom endpoint
2. QuoteGarden
3. Quotable
4. Wikiquote / MediaWiki API
5. ZenQuotes
6. API Ninjas Quotes
7. local fallback

### Chat side

1. custom dialogue endpoint
2. Hugging Face datasets-server
3. Wikiquote / MediaWiki API
4. local fallback

### High-intensity Chinese boost

When a request is `high + Chinese`, the product automatically loads:

1. `assets/high_cn_templates.json`
2. `assets/high_cn_dialogue_templates.json`

Current scale:

- high-mean Chinese rewrite templates: `1280`
- high-mean Chinese dialogue templates: `240`

The final output should always be synthesized rather than copied.

---

## Repository Layout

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

## Validation

Local validation:

```powershell
./scripts/validate-package.ps1
```

You can also manually smoke-test retrieval:

```powershell
./scripts/fetch-quote-context.ps1 -Query "fake friend polished dismissal" -MeanLevel high -Limit 5 -Provider Local
./scripts/fetch-dialogue-context.ps1 -Query "my ex texted me again" -MeanLevel high -Limit 5
```

---

## More Docs

- [Install Hub](./docs/install.en.md)
- [Commands Guide](./docs/commands.en.md)
- [Codex Guide](./docs/codex.en.md)
- [Claude Code Guide](./docs/claude-code.en.md)
- [OpenClaw Guide](./docs/openclaw.en.md)
- [Release Guide](./docs/releasing.md)

---

## License

Released under the [MIT License](./LICENSE).
