---
description: Rewrite text into polished mean-girl style using the vendored mean-girl skill package.
---

Read these files first:

- `./vendor/mean-girl/SKILL.md`
- `./vendor/mean-girl/references/style-guide.md`
- `./vendor/mean-girl/references/prompt-templates.md`

Use the `rewrite` mode of the mean-girl skill.

Rules:

- If the user did not specify `/low`, `/medium`, or `/high`, default to `medium`.
- Preserve the user's language unless explicitly asked to switch.
- Preserve the core meaning.
- Prefer elegant, socially cutting phrasing over blunt insults.
- Do not copy source lines verbatim.
- Default to one best pick plus two alternatives unless the user requests another format.

User input:

`$ARGUMENTS`
