# OpenClaw Compatibility Layer

This repository already ships as an OpenClaw-compatible skill package.

You can install it in any of these ways:

- workspace install: `your-project/skills/mean-girl`
- user-level install: `~/.openclaw/skills/mean-girl`
- extra search roots through `skills.load.extraDirs`

Important behaviors:

- the root [SKILL.md](../../SKILL.md) includes `user-invocable: true`
- OpenClaw normalizes user-invocable skill names to lowercase letters, digits, and underscores
- that means `mean-girl` is typically exposed as `/mean_girl`
- the generic fallback is always `/skill mean-girl ...`

Recommended validation commands:

```bash
openclaw skills list --eligible
openclaw skills info mean-girl
openclaw skills check
```

Recommended usage:

```text
/mean_girl 她明明很假还装得很真诚
/mean_girl /high 她讲话总轻飘飘地压人
/mean_girl /help
```

Fallback usage:

```text
/skill mean-girl 她明明很假还装得很真诚
/skill mean-girl /help
```

For a config example, see:

- [openclaw.example.json](./openclaw.example.json)
- [OpenClaw 中文教程](../../docs/openclaw.md)
- [OpenClaw English Guide](../../docs/openclaw.en.md)
