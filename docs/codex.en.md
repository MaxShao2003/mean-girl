# Installing And Using This Skill In Codex

This guide explains how to install and use `mean-girl` in the Codex desktop app or Codex CLI.

## Scope

- Codex desktop
- Codex CLI
- Any environment that shares the same local skill package

## 1. Install Codex first

If you do not have Codex CLI yet, follow the OpenAI installation flow:

```bash
npm install -g @openai/codex
```

Then sign in:

```bash
codex --login
```

If you use the desktop app, make sure you have already signed in there as well.

## 2. Install the mean-girl skill

Copy the full repository folder into:

```text
$CODEX_HOME/skills/mean-girl
```

If `CODEX_HOME` is not explicitly set, a common fallback is:

```text
~/.codex/skills/mean-girl
```

A common Windows path is:

```text
C:\Users\<your-name>\.codex\skills\mean-girl
```

On the current machine, the installed example path is:

```text
C:\Users\temp\.codex\skills\mean-girl
```

At minimum, the package should contain:

- `SKILL.md`
- `agents/openai.yaml`
- `assets/launcher_presets.json`
- `schemas/launcher-presets.schema.json`
- `scripts/fetch-quote-context.ps1`
- `scripts/fetch-dialogue-context.ps1`

## 3. Validate the install

Run this from the skill root:

```powershell
./scripts/validate-package.ps1
```

If you edited the repo, start a fresh Codex session so the skill is rediscovered.

If you already copied it into your shared Codex skills directory, you can validate the installed copy too:

```powershell
& "$HOME/.codex/skills/mean-girl/scripts/validate-package.ps1" -Root "$HOME/.codex/skills/mean-girl"
```

## 4. Recommended everyday usage

Use the main product command:

```text
Use $mean-girl "She is fake and still acting sincere."
Use $mean-girl "My ex texted me again."
Use $mean-girl /high "She keeps sounding weightless while talking down to people."
Use $mean-girl /help
```

Default behavior:

- infer `rewrite` vs `chat`
- default to `medium`
- prefer public network sources first
- fall back to local corpora when remote retrieval is unavailable

## 5. Explicit control

If you want to force mode or intensity:

```text
Use $mean-girl /rewrite "She keeps trying to steal the spotlight."
Use $mean-girl /chat "My ex texted me again."
Use $mean-girl /low "She really loves to perform."
Use $mean-girl /medium "She really loves to perform."
Use $mean-girl /high "She really loves to perform."
Use $mean-girl /public "That compliment was so fake."
Use $mean-girl /local "fake friend polished dismissal"
```

## 6. Troubleshooting

### The skill does not show up

Check these first:

- the folder name must be `mean-girl`
- the repo root must contain `SKILL.md`
- you copied the whole package, not only selected files
- you started a fresh Codex session after changing the installed directory

### The command picked the wrong mode

If auto mode is not what you wanted, force it:

```text
Use $mean-girl /rewrite "<text>"
Use $mean-girl /chat "<message>"
```

### It is still not mean enough

Switch to:

```text
Use $mean-girl /high "<text>"
```

`high` prioritizes stronger faux concern, backhanded praise, smiling malice, and social demotion patterns.

## 7. Related docs

- [Install Hub](./install.en.md)
- [Commands Guide](./commands.en.md)
- [Claude Code Guide](./claude-code.en.md)
- [OpenClaw Guide](./openclaw.en.md)
