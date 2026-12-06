# Project E

Project E is a browser-based, low-poly 4×4 open-world driving game. Development starts with a small playable prototype and grows toward a three-island map, truck upgrades, races, multiplayer, saved progress, and Docker delivery.

## Project goals

The V1 player drives a truck across hand-authored terrain, manages fuel, collects scrap, buys upgrades, and enters sprint or time-trial races. Multiplayer, SQLite saves, and Docker follow the solo driving and race milestones.

The map is fixed and data-driven. The prototype is one 4 km × 4 km island with one road. The full map has Dunes, Mountains, and Flatlands/Highway regions. Roads, biomes, points of interest, and race routes belong in map data, not hardcoded gameplay placement.

Read [PRODUCT.md](PRODUCT.md) for the player-facing scope, [DESIGN.md](DESIGN.md) for technical and visual decisions, [STORIES.md](STORIES.md) for work items, and [AGENTS.md](AGENTS.md) for repository rules.

## Requirements

- WSL2 Ubuntu; keep the checkout under `~/offroad`, not `/mnt/c`.
- Node.js LTS through `nvm`.
- Docker Desktop with WSL integration for the later Docker milestone.

## Quick start

From the project root:

```sh
nvm install --lts
nvm use --lts
npm install
npm run dev
```

Vite prints the local URL when the development server starts. The current checkout is the initial root-level Vite scaffold. The application code and automated test scripts are being established in the first story; `npm test` and `npm run test:e2e` are not available at the root yet.

To check the current scaffold's production build:

```sh
npm run build
```

## Development workflow

Work one story per branch, worktree, and pull request. Never work on `main`. Before starting, read `AGENTS.md`, `PRODUCT.md`, `DESIGN.md`, `STORIES.md`, and the role file for your session. Confirm the story's dependencies are merged. Use the folder ownership table in `AGENTS.md` and stop if work crosses into another domain.

The workflow scripts create and clean up story worktrees and prepare pull requests:

```sh
scripts/new-agent.sh <domain> <story-id> <slug>
scripts/ship.sh
scripts/clean-agent.sh <domain> <story-id>
```

Use the test-first flow for logic and server work: confirm a focused test fails, implement the smallest change to pass it, refactor, and keep existing tests unchanged. Push each green commit. Before opening a PR, rebase on `origin/main`, run the available tests, and use [.github/pull_request_template.md](.github/pull_request_template.md). The project owner merges PRs.

## Planned layout

- `client/src/{world,vehicle,poi,economy,race,net}` — browser game systems.
- `public/map/` — hand-authored map assets and data, including the existing `noiseTexture.png`.
- `server/src/` — Node.js and Colyseus multiplayer and authoritative game rules.
- `e2e/` — Playwright smoke tests and essential multiplayer flows.

Keep `world`, `economy`, and `race` logic pure and free of Three.js and Rapier imports. Use Vitest for deterministic logic and server rooms, Playwright for a small set of browser flows, and hands-on play for truck feel and visual tuning.

## Current milestone

The first story, S1.1, establishes a bootable browser scene and smoke-test harness. See [STORIES.md](STORIES.md) for its acceptance criteria and the dependency order for later work.
