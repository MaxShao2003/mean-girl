# Contributing

Thanks for contributing to `mean-girl`.

## Goals

Keep the skill:

- useful as a real Codex skill
- easy to fork and publish
- safe enough for public release
- stylish without becoming generic sarcasm

## Contribution Areas

- better rewrite prompts
- stronger in-character chat behavior
- cleaner public-source integration
- improved local seed corpora
- frontend integrations for launcher presets
- translations and bilingual prompt quality

## Style Principles

- Prefer implication over crude insult.
- Keep outputs concise and quotable.
- Preserve user intent.
- Avoid hateful, threatening, or targeted abusive outputs.
- Treat source corpora as inspiration, not copy.

## File Guide

- `SKILL.md`: core skill behavior and mode contract
- `references/`: human-readable design and source docs
- `scripts/`: retrieval and utility scripts
- `assets/`: local corpora and machine-readable product presets
- `schemas/`: JSON Schema files for integrations
- `examples/`: sample invocations and outputs

## Adding a New Preset

1. Add or update the preset in `assets/launcher_presets.json`.
2. Keep it valid against `schemas/launcher-presets.schema.json`.
3. Add a matching example in `references/prompt-templates.md` or `examples/quickstart.md`.
4. Make sure the preset is understandable without private infrastructure.

## Updating Seed Corpora

- Keep lines short and original.
- Include tags that are useful for retrieval.
- Do not paste copyrighted one-liners from movies or TV shows.
- Prefer synthetic, style-adjacent lines.

## Smoke Tests

Run these from the skill root:

```powershell
./scripts/fetch-quote-context.ps1 -Query "fake friend polished dismissal" -Limit 5 -Provider Local
./scripts/fetch-dialogue-context.ps1 -Query "my ex texted me again" -Limit 5
```

Validate JSON payloads:

```powershell
Get-Content -Raw ./assets/launcher_presets.json | ConvertFrom-Json | Out-Null
Get-Content -Raw ./schemas/launcher-presets.schema.json | ConvertFrom-Json | Out-Null
```

## Pull Request Expectations

- Explain what changed and why.
- Mention whether the change affects `rewrite`, `chat`, or both.
- Note any new source assumptions.
- Include one or two concrete example prompts when behavior changes.

## License

By contributing, you agree that your contributions are licensed under the MIT license in `LICENSE`.
