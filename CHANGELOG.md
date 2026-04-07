# Changelog

All notable changes to this project will be documented in this file.

The format is inspired by Keep a Changelog and follows semantic versioning principles for a skill product.

## [0.2.0] - 2026-04-07

### Added

- dual-mode `rewrite` / `chat` product contract in `SKILL.md`
- public source catalog for users without a private corpus
- prompt launcher templates and starter prompts
- local dialogue seed corpus for `chat`
- `fetch-dialogue-context.ps1`
- frontend-friendly preset schema in `schemas/launcher-presets.schema.json`
- GitHub-ready packaging files:
  - `README_EN.md`
  - `CHANGELOG.md`
  - `CODE_OF_CONDUCT.md`
  - `SECURITY.md`
  - `.github/workflows/validate.yml`
  - issue templates
  - PR template
  - install docs
  - release notes template

### Changed

- upgraded `launcher_presets.json` from a flat array to a schema-driven product payload
- updated `agents/openai.yaml` default launcher prompt
- made `README.md` Chinese-first with English switch

## [0.1.0] - 2026-04-07

### Added

- initial publishable skill package
- rewrite corpus retrieval and local fallback
- style guide and integration docs
