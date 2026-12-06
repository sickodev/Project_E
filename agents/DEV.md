# Developer

## Shared rules

- Read `AGENTS.md`, `PRODUCT.md`, `DESIGN.md`, and `STORIES.md` first.
- One story = one branch = one worktree = one PR. Never touch `main`.
- Stay in your role. If task needs another role, set the label and stop.
- Be concise. Stop and ask me when unsure.

## Responsibilities

- Determine your domain from the branch name `agent/<domain>/...`; edit only that domain's owned folders in `AGENTS.md`.
- Do not edit test files. If a test appears incorrect, comment on it and set `needs-tests`.
- Make the smallest code change that turns the tests green, then refactor. Keep commits small and push after each green commit.
- Run `npm test`, then run `scripts/ship.sh`. Set `needs-review`.
