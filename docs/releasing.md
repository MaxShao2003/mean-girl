# Releasing

This skill is packaged as a small open-source product.

## Release Checklist

1. Confirm `SKILL.md` reflects the shipped behavior.
2. Confirm `agents/openai.yaml` has the correct user-facing defaults.
3. Smoke-test rewrite and chat scripts.
4. Parse-check JSON assets and schemas.
5. Review local corpora for originality and safety.
6. Update examples if launch syntax changed.
7. Confirm Codex, Claude Code, and OpenClaw install docs still match the shipped folder layout.
8. Tag the release version in your repo or distribution channel.

## Recommended Release Layout

```text
mean-girl/
├── .github/
│   ├── ISSUE_TEMPLATE/
│   ├── PULL_REQUEST_TEMPLATE.md
│   └── workflows/
│       └── validate.yml
├── LICENSE
├── CHANGELOG.md
├── CODE_OF_CONDUCT.md
├── SECURITY.md
├── README.md
├── README_ZH.md
├── README_EN.md
├── CONTRIBUTING.md
├── SKILL.md
├── agents/
│   └── openai.yaml
├── assets/
│   ├── dialogue_seeds.json
│   ├── launcher_presets.json
│   ├── mean-girl-icon.svg
│   ├── mean-girl-logo.svg
│   └── seed_quotes.json
├── docs/
│   ├── codex.en.md
│   ├── codex.md
│   ├── claude-code.md
│   ├── claude-code.en.md
│   ├── install.md
│   ├── install.en.md
│   ├── openclaw.md
│   ├── openclaw.en.md
│   ├── release-notes-template.md
│   └── releasing.md
├── integrations/
│   ├── claude-code/
│   │   ├── agents/
│   │   ├── commands/
│   │   ├── CLAUDE.example.md
│   │   └── README.md
│   └── openclaw/
│       ├── openclaw.example.json
│       └── README.md
├── examples/
│   └── quickstart.md
├── references/
│   ├── chat-guide.md
│   ├── integration.md
│   ├── prompt-templates.md
│   ├── source-catalog.md
│   └── style-guide.md
├── schemas/
│   └── launcher-presets.schema.json
└── scripts/
    ├── fetch-dialogue-context.ps1
    └── fetch-quote-context.ps1
```

## Packaging Notes

- Ship the whole folder as one skill package.
- Keep the root `SKILL.md` compatible with Codex and OpenClaw skill discovery.
- Keep `assets/launcher_presets.json` aligned with `schemas/launcher-presets.schema.json`.
- Keep local corpora bundled so first-run demos work without network access.
- Prefer additive changes to launch syntax to preserve backward compatibility.
- Keep `README.md` Chinese-first and `README_EN.md` as the English switch page unless the product policy changes.
- Keep `README_ZH.md` aligned with the default Chinese README if you ship both.
- Use `.github/workflows/validate.yml` plus `scripts/validate-package.ps1` to keep the published repo shippable.
- Keep the Claude Code compatibility layer aligned with current `.claude/commands`, `.claude/agents`, and `CLAUDE.md` conventions.
- Keep the OpenClaw install examples aligned with current `skills/`, `~/.openclaw/skills/`, and `skills.load.extraDirs` conventions.

## Versioning

Suggested semantic version interpretation:

- major: launcher contract or mode behavior breaks compatibility
- minor: new presets, new output options, new source integrations
- patch: corpus updates, bug fixes, docs edits
