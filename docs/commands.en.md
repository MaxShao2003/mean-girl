# Commands Guide

This skill is now designed around one main command plus a few support commands.

## Main Command

Recommended default:

```text
Use $mean-girl "<your text>"
```

Default behavior:

- auto-detect `rewrite` vs `chat`
- default to `medium`
- prefer public/network corpora when available
- fall back to local seeds when remote retrieval is unavailable

Cross-host equivalents:

- Codex: `Use $mean-girl "<text>"`
- Claude Code: `/mean-girl <text>`
- OpenClaw: `/mean_girl <text>`, or `/skill mean-girl <text>` if the dedicated slash command is not exposed

## Support Commands

### 1. Help

```text
Use $mean-girl /help
```

### 2. Level Shortcuts

```text
Use $mean-girl /low "<text>"
Use $mean-girl /medium "<text>"
Use $mean-girl /high "<text>"
```

### 3. Force Rewrite

```text
Use $mean-girl /rewrite "<text>"
Use $mean-girl /rewrite /high "<text>"
```

### 4. Force Chat

```text
Use $mean-girl /chat "<message>"
Use $mean-girl /chat /high "<message>"
```

### 5. Source Control

```text
Use $mean-girl /public "<text>"
Use $mean-girl /local "<text>"
```

## Level Guide

### `low`

- the old product default
- polished, deniable, lightly shady

### `medium`

- the new everyday default
- clearly meaner
- better for cold social downgrade

### `high`

- the harshest supported setting
- more passive-aggressive, colder, sharper
- best for fake-friend, ex, fake apology, credit-stealing, and innocent-act scenes

## Recommended Starting Points

No setup thinking:

```text
Use $mean-girl "She is fake and still acting sincere."
```

Need stronger bite:

```text
Use $mean-girl /high "She is fake and still acting sincere."
```

Need an in-character reply:

```text
Use $mean-girl "My ex texted me again."
```

Need the quick guide:

```text
Use $mean-girl /help
```
