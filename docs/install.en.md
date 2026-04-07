# Install Hub

This document is the main installation hub for `mean-girl`. The product currently supports three hosts:

- Codex
- Claude Code
- OpenClaw

## Platform Matrix

| Host | Recommended install pattern | Main entrypoint | Detailed guide |
| --- | --- | --- | --- |
| Codex | copy into `~/.codex/skills/mean-girl` | `Use $mean-girl "<text>"` | [Codex Guide](./codex.en.md) |
| Claude Code | vendor the repo and copy `.claude/commands/` plus `.claude/agents/` assets | `/mean-girl <text>` | [Claude Code Guide](./claude-code.en.md) |
| OpenClaw | copy into `skills/mean-girl`, `~/.openclaw/skills/mean-girl`, or load via `skills.load.extraDirs` | `/mean_girl <text>` or `/skill mean-girl <text>` | [OpenClaw Guide](./openclaw.en.md) |

## Fastest path by host

### If you are using Codex

1. Copy the full repository into `~/.codex/skills/mean-girl`
2. Start a fresh Codex session
3. Run:

```text
Use $mean-girl "She is fake and still acting sincere."
```

### If you are using Claude Code

1. Vendor the repo into `your-project/vendor/mean-girl`
2. Copy `integrations/claude-code/commands/*` into `your-project/.claude/commands/`
3. Optionally copy `integrations/claude-code/agents/mean-girl.md` into `your-project/.claude/agents/`
4. Run:

```text
/mean-girl She is fake and still acting sincere.
```

### If you are using OpenClaw

1. Copy the repo into `your-project/skills/mean-girl` or `~/.openclaw/skills/mean-girl`
2. Start a fresh OpenClaw session
3. Run:

```text
/mean_girl She is fake and still acting sincere.
```

If the dedicated slash command is not exposed, use:

```text
/skill mean-girl She is fake and still acting sincere.
```

## What to do first after install

No matter which host you use, start with the help command:

- Codex: `Use $mean-girl /help`
- Claude Code: `/mean-help`
- OpenClaw: `/mean_girl /help` or `/skill mean-girl /help`

Then test two common cases:

- rewrite: `She is fake and still acting sincere.`
- chat: `My ex texted me again.`

## Validate package integrity

Run from the skill root:

```powershell
./scripts/validate-package.ps1
```

## Continue Reading

- [Codex Guide](./codex.en.md)
- [Claude Code Guide](./claude-code.en.md)
- [OpenClaw Guide](./openclaw.en.md)
- [Commands Guide](./commands.en.md)
