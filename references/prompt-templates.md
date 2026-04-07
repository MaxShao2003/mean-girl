# Prompt Templates

Use this file as the product-facing launch surface for `$mean-girl`.

This version is command-first: one main command for everyday use, a few support commands for power users, and a built-in help flow.

## Main Command

Most users should start here:

```text
Use $mean-girl "<text>"
```

What it does:

- auto-detects `rewrite` vs `chat`
- defaults to `MeanLevel: medium`
- uses public/network sources when available
- falls back locally when needed

Examples:

```text
Use $mean-girl "她明明很假还装得很真诚"
Use $mean-girl "我前任又给我发消息了"
Use $mean-girl "把这句话变成更阴阳怪气的 caption：她以为自己赢了"
```

## Help Command

Use this when the user wants the product guide instead of a generated line.

```text
Use $mean-girl /help
```

Expected help output:

- what the main command does
- what `low / medium / high` mean
- when the skill chooses `rewrite` vs `chat`
- 4 to 6 quick examples
- advanced commands for power users

## Level Commands

Use these when the user wants to control meanness but does not want to specify mode.

```text
Use $mean-girl /low "<text>"
Use $mean-girl /medium "<text>"
Use $mean-girl /high "<text>"
```

Examples:

```text
Use $mean-girl /low "她明明很假还装得很真诚"
Use $mean-girl /high "她明明很假还装得很真诚"
Use $mean-girl /high "我前任又给我发消息了"
```

## Explicit Mode Commands

Use these when the user wants to force behavior.

```text
Use $mean-girl /rewrite "<text>"
Use $mean-girl /chat "<message>"
Use $mean-girl /rewrite /high "<text>"
Use $mean-girl /chat /low "<message>"
```

Examples:

```text
Use $mean-girl /rewrite "她总爱抢我风头"
Use $mean-girl /chat "我前任又来找我了"
Use $mean-girl /rewrite /high "她装得特别无辜"
```

## Source Commands

Use these when the user cares where texture comes from.

```text
Use $mean-girl /public "<text>"
Use $mean-girl /local "<text>"
Use $mean-girl /rewrite /public "<text>"
Use $mean-girl /chat /local "<message>"
```

Semantics:

- `/public`: prefer network/public-source retrieval
- `/local`: skip remote retrieval and use seed corpora only

## Structured Launchers

Use these when a product integration wants explicit knobs.

### Structured Auto

```text
Use $mean-girl
Mode: auto
MeanLevel: medium
Language: auto
Output: standard
Source: auto
Safety: standard
Input: "<text>"
```

### Structured Rewrite

```text
Use $mean-girl
Mode: rewrite
MeanLevel: <low|medium|high>
Language: auto
Output: variants
Source: auto
Safety: standard
Context: target is a fake friend / rival / ex / coworker
Input: "<text>"
```

### Structured Chat

```text
Use $mean-girl
Mode: chat
MeanLevel: <low|medium|high>
Language: auto
Output: one-line
Source: auto
Safety: standard
Context: stay in character, keep continuity if the user keeps talking
Input: "<message>"
```

## Conversation Starters

Use these like product starter chips.

### Everyday Starters

- `Use $mean-girl "她明明很普通却很自信"`
- `Use $mean-girl "我前任又给我发消息了"`
- `Use $mean-girl "把这句改得更阴阳怪气一点：她好努力哦"`
- `Use $mean-girl /help`

### Stronger Starters

- `Use $mean-girl /high "她装得很无辜"`
- `Use $mean-girl /high "有人抢我功劳"`
- `Use $mean-girl /rewrite /high "给我 3 个更狠的版本：她以为自己赢了"`
- `Use $mean-girl /chat /high "她又在朋友圈阴阳我"`

## Product Semantics

Treat the shortcuts like this:

- `/help`: show usage instead of generating shade
- `/low`: old default, polished and deniable
- `/medium`: new everyday default, clearly meaner than the old product
- `/high`: strongest supported meanness
- `/rewrite`: force rewriting mode
- `/chat`: force persona reply mode
- `/public`: prefer network/public-source texture
- `/local`: use local seed corpora only

If the user provides no explicit mode:

- quoted or transform-style request -> `rewrite`
- direct address or live conversation -> `chat`

If the user provides no explicit level:

- default to `medium`

## Open-Source Product Notes

If this skill is published openly, keep the public-facing experience simple:

- one obvious main command
- one help command
- three memorable levels
- explicit power-user commands for rewrite/chat
- a local fallback so demos work without private infrastructure

Frontend-oriented preset payloads live in `assets/launcher_presets.json` and validate against `schemas/launcher-presets.schema.json`.
