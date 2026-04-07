# Claude Code Compatibility Layer

This directory provides ready-to-copy templates for Claude Code CLI.

It includes:

- `commands/mean-girl.md`
- `commands/mean-help.md`
- `commands/mean-girl-high.md`
- `commands/mean-girl-low.md`
- `commands/mean-girl-rewrite.md`
- `commands/mean-girl-chat.md`
- `agents/mean-girl.md`
- `CLAUDE.example.md`

Recommended vendored path:

```text
./vendor/mean-girl
```

Install flow:

1. Vendor this repository into `./vendor/mean-girl`
2. Copy `commands/*` into `.claude/commands/`
3. Copy `agents/mean-girl.md` into `.claude/agents/`
4. Optionally merge `CLAUDE.example.md` into project `CLAUDE.md`

Recommended user-facing flow:

- `/mean-girl <text>` for the main auto command
- `/mean-help` for the quick guide
- `/mean-girl-high <text>` when the default is not mean enough
- `/mean-girl-rewrite <text>` and `/mean-girl-chat <text>` for explicit control

See:

- [Claude Code 中文教程](../../docs/claude-code.md)
- [Claude Code English Guide](../../docs/claude-code.en.md)
