# Installing And Using This Skill In OpenClaw

This guide explains how to install `mean-girl` in OpenClaw and use it like a real product rather than a loose prompt file.

## Key OpenClaw facts

According to the current OpenClaw docs:

- skills can live inside a workspace `skills/` directory
- skills can also live in the user-level `~/.openclaw/skills/`
- additional skill roots can be added through `skills.load.extraDirs` in `openclaw.json`
- discovery can be checked with `openclaw skills list`, `openclaw skills info <name>`, and `openclaw skills check`
- skills can be invoked through `/skill <name> ...`
- `user-invocable` skills are also exposed as user slash commands

This repository now explicitly declares in [SKILL.md](../SKILL.md):

- `user-invocable: true`

So in OpenClaw, `mean-girl` can be used both as a regular skill and as a user-facing slash command.

## 1. Install OpenClaw first

Follow the official OpenClaw install and onboarding flow first.

After that, make sure this works:

```bash
openclaw --help
```

## 2. Choose one install mode

### Option A: workspace install

Best for team-shared project usage.

Copy the full repository into your project like this:

```text
your-project/
├── skills/
│   └── mean-girl/
└── ...
```

The important final path is:

```text
your-project/skills/mean-girl/SKILL.md
```

Benefits:

- travels with the project
- easiest for teammates to reproduce
- no global config changes required

### Option B: user-level install

Best for personal reuse across projects.

Copy the full repository into:

```text
~/.openclaw/skills/mean-girl
```

Benefits:

- install once, reuse everywhere
- no need to vendor a copy into every repo

### Option C: use `skills.load.extraDirs`

If you do not want to move the repository, keep it anywhere you like and point OpenClaw at the parent directory that contains the skill folder.

A common config file location is:

- `~/.openclaw/openclaw.json`

Example config file:

- [integrations/openclaw/openclaw.example.json](../integrations/openclaw/openclaw.example.json)

What matters is that `skills.load.extraDirs` points to a directory that contains `mean-girl/`, for example:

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

If that directory contains:

```text
C:/Users/your-name/Documents/skill-packs/mean-girl/SKILL.md
```

OpenClaw can discover the skill.

## 3. Validate discovery

After installation, run:

```bash
openclaw skills list --eligible
openclaw skills info mean-girl
openclaw skills check
```

If you just copied the folder, start a fresh OpenClaw session before testing.

## 4. How to invoke it in OpenClaw

### Recommended path 1: user slash command

OpenClaw normalizes user-invocable skill names to lowercase letters, digits, and underscores. That means `mean-girl` becomes:

```text
/mean_girl
```

Recommended usage:

```text
/mean_girl She is fake and still acting sincere.
/mean_girl /high She keeps sounding weightless while talking down to people.
/mean_girl /help
```

### Recommended path 2: generic skill command

If your OpenClaw version or surface only exposes the generic skill entrypoint, use:

```text
/skill mean-girl She is fake and still acting sincere.
/skill mean-girl /high She keeps sounding weightless while talking down to people.
/skill mean-girl /help
```

This is the most stable fallback because it does not depend on the individual slash command being rendered.

## 5. Everyday usage patterns

Main command:

```text
/mean_girl She is fake and still acting sincere.
/mean_girl My ex texted me again.
```

Help command:

```text
/mean_girl /help
```

Explicit control:

```text
/mean_girl /rewrite She keeps trying to steal the spotlight.
/mean_girl /chat My ex texted me again.
/mean_girl /low She really loves to perform.
/mean_girl /medium She really loves to perform.
/mean_girl /high She really loves to perform.
/mean_girl /public That compliment was so fake.
/mean_girl /local fake friend polished dismissal
```

## 6. Common OpenClaw issues

### `/mean_girl` does not exist

Check:

- `SKILL.md` is at the skill root
- `SKILL.md` still contains `user-invocable: true`
- you started a new session after installing

If needed, fall back to:

```text
/skill mean-girl <your input>
```

### `openclaw skills info mean-girl` cannot find it

Check:

- the folder name is exactly `mean-girl`
- if you use `skills.load.extraDirs`, it points to the parent directory that contains the skill folder
- you did not point OpenClaw at a single file instead of a directory

### The skill is hidden in the session

If your OpenClaw environment uses a skill allowlist, add `mean-girl` to that allowlist.

## 7. What this repository ships for OpenClaw

- root [SKILL.md](../SKILL.md) now includes invocable skill metadata
- [integrations/openclaw/README.md](../integrations/openclaw/README.md) gives OpenClaw-specific notes
- [integrations/openclaw/openclaw.example.json](../integrations/openclaw/openclaw.example.json) provides a config example
- the command system and `/help` behavior stay aligned with the Codex version

## 8. Related docs

- [Install Hub](./install.en.md)
- [Codex Guide](./codex.en.md)
- [Claude Code Guide](./claude-code.en.md)
