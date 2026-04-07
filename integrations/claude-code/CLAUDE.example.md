# Mean Girl Project Memory

This project uses the vendored `mean-girl` skill package at:

- `./vendor/mean-girl`

When a user asks for mean-girl rewrites, catty tone, shady captions, icy clapbacks, or in-character mean-girl chat, Claude may consult:

- `@./vendor/mean-girl/SKILL.md`
- `@./vendor/mean-girl/references/style-guide.md`
- `@./vendor/mean-girl/references/chat-guide.md`
- `@./vendor/mean-girl/references/prompt-templates.md`

Preferred quick entrypoints:

- `/mean-girl <text>`
- `/mean-help`
- `/mean-girl-high <text>`
- `/mean-girl-rewrite <text>`
- `/mean-girl-chat <message>`

If the `mean-girl` subagent is installed, Claude may also use it for relevant tasks.
