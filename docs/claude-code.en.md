# Installing And Using This Skill In Claude Code

This guide explains how to integrate `mean-girl` with Claude Code CLI and make it feel product-like rather than manual.

Relevant Claude Code features currently include:

- project-level and user-level slash commands
- project-level and user-level subagents
- project-level `CLAUDE.md` memory

This repository already ships with a complete Claude Code compatibility layer under:

```text
integrations/claude-code/
```

It includes:

- `commands/mean-girl.md`
- `commands/mean-help.md`
- `commands/mean-girl-high.md`
- `commands/mean-girl-low.md`
- `commands/mean-girl-rewrite.md`
- `commands/mean-girl-chat.md`
- `agents/mean-girl.md`
- `CLAUDE.example.md`

## 1. Install Claude Code first

Follow the official Anthropic installation and login flow first.

After that, make sure Claude Code CLI itself works normally.

## 2. Recommended layout

```text
your-project/
├── .claude/
│   ├── agents/
│   └── commands/
├── vendor/
│   └── mean-girl/
└── ...
```

That means the recommended vendored location for this repo is:

```text
your-project/vendor/mean-girl
```

## 3. Install project slash commands

Copy these files:

- `integrations/claude-code/commands/mean-girl.md`
- `integrations/claude-code/commands/mean-help.md`
- `integrations/claude-code/commands/mean-girl-high.md`
- `integrations/claude-code/commands/mean-girl-low.md`
- `integrations/claude-code/commands/mean-girl-rewrite.md`
- `integrations/claude-code/commands/mean-girl-chat.md`

into:

```text
your-project/.claude/commands/
```

If you want personal global reuse, you can also copy them into:

```text
~/.claude/commands/
```

## 4. Install the project subagent

Copy:

- `integrations/claude-code/agents/mean-girl.md`

into:

```text
your-project/.claude/agents/
```

For personal global reuse, you can also copy it into:

```text
~/.claude/agents/
```

## 5. Install project memory

Copy:

- `integrations/claude-code/CLAUDE.example.md`

to:

```text
your-project/CLAUDE.md
```

or merge it into your existing `CLAUDE.md`.

This makes Claude Code more likely to proactively discover the mean-girl compatibility layer in the project.

## 6. Most user-friendly usage

### Main command

```text
/mean-girl She is fake and still acting sincere.
/mean-girl My ex texted me again.
```

It will:

- infer `rewrite` vs `chat`
- default to `medium`
- preserve the user's language unless asked to switch

### Help command

```text
/mean-help
```

It will:

- explain the main command
- explain `low / medium / high`
- show common examples

### Intensity shortcuts

```text
/mean-girl-low She really loves to perform.
/mean-girl-high She keeps sounding weightless while talking down to people.
```

### Explicit mode commands

```text
/mean-girl-rewrite She keeps trying to steal the spotlight.
/mean-girl-chat My ex texted me again.
```

## 7. Using the subagent

If you installed the subagent, you can also use:

```text
Use the mean-girl subagent to rewrite at medium mean level: She is painfully average but so confident
Use the mean-girl subagent to reply at high mean level to: My ex texted me again
```

This is useful when:

- you already have your own slash-command system
- you want mean-girl to behave like a dedicated style subagent

## 8. If your repo path is not `./vendor/mean-girl`

The current compatibility layer assumes the repo lives at:

```text
./vendor/mean-girl
```

If you actually keep it somewhere else, for example:

```text
./tools/mean-girl
```

update that path inside:

- `integrations/claude-code/commands/mean-girl.md`
- `integrations/claude-code/commands/mean-help.md`
- `integrations/claude-code/commands/mean-girl-high.md`
- `integrations/claude-code/commands/mean-girl-low.md`
- `integrations/claude-code/commands/mean-girl-rewrite.md`
- `integrations/claude-code/commands/mean-girl-chat.md`
- `integrations/claude-code/agents/mean-girl.md`
- `integrations/claude-code/CLAUDE.example.md`

## 9. Common issues

### `/mean-girl` cannot be found

Check:

- `mean-girl.md` really exists in `.claude/commands/`
- you launched Claude Code from the correct project root
- you started a fresh Claude Code session after copying the files

### Claude does not proactively use the capability

Check:

- `CLAUDE.md` is installed or merged
- the `mean-girl` subagent is installed
- you copied the files into the right project

### You want it meaner

Use:

```text
/mean-girl-high <text>
```

or:

```text
/mean-girl /high <text>
```

## 10. Related docs

- [Install Hub](./install.en.md)
- [Codex Guide](./codex.en.md)
- [OpenClaw Guide](./openclaw.en.md)
- [Claude Compatibility Layer](../integrations/claude-code/README.md)
