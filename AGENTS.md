# Repository Guidelines

## V1 Scope and Layout

Build only the V1 4×4 open-world driving game: fixed hand-made three-island map, drivable truck, fuel/economy basics, scrap, upgrades, sprint/time-trial races, then multiplayer, saves, and Docker. Prototype first on one 4 km × 4 km island with one road. Map assets live in root `public/map/`, including the existing `noiseTexture.png`, plus map data for biomes, roads, POIs, and races. Never hardcode road, POI, or race placement in code.

Use `client/src/{world,vehicle,poi,economy,race,net}`, `server/src`, and `e2e/`. Client uses Vite, vanilla JavaScript, Three.js, and Rapier; server uses Node.js and Colyseus; persistence is SQLite. Keep `world`, `economy`, and `race` logic pure and free of Three.js/Rapier imports.

## TDD and Change Rules

- Work on one small step per session. Write a focused failing test, run it to confirm red, make the smallest change to green, refactor, then commit.
- Never edit or weaken existing tests to make them pass. Add regression coverage for fixes.
- Use Vitest for pure logic and server rooms. Keep Playwright to a few smoke tests and essential multiplayer flows. Hand-test truck feel; do not write brittle tests for subjective handling.
- Run `npm test` before reporting implementation work done. Run relevant Playwright smoke tests for browser/multiplayer changes.
- Stop and ask when requirements conflict, a change affects saves or authority boundaries, or a lasting product decision is missing. Otherwise use a reversible default and document it.

## Map, Style, and Validation

Map files are the source of truth for terrain, biome regions, roads, POIs, and race routes. The fixed region bounds are Dunes 3 km × 3 km, Mountains 4.5 km × 4.5 km, and Flatlands 5 km × 5 km. Roads carve/flatten terrain; keep bridge visuals and colliders aligned. Run map validation tests before committing map data. Use ES modules, two-space indentation, semicolons, camelCase values/functions, PascalCase classes, and descriptive kebab-case filenames.

## WSL2, Docker, and Commands

Develop in WSL2 Ubuntu under `~/offroad`, never `/mnt/c`. Use Node via nvm and Docker Desktop with WSL integration enabled.

```sh
nvm install --lts && nvm use --lts   # install/select Node
npm install                          # install dependencies
npm run dev                          # start local development
npm test                             # run Vitest
npm run test:e2e                     # run Playwright smoke tests
docker compose up --build            # build and start client/server
```

Keep scripts in `package.json` aligned with these commands. Codex and Antigravity follow the same rules. Keep commits small and imperative, e.g. `Add sprint checkpoint tests`.

## Multi-agent Workflow

- Roles are defined in `agents/`. At session start, read your role file and follow it.
- One agent owns one story ID from `STORIES.md`, one branch, one git worktree, and one pull request.
- Use branch names `agent/<agent>/<story-id>-<slug>`. Worktrees live in `~/offroad-wt/<agent>-<story-id>`, never inside the repository.
- Never work on `main` or push to `main`. Never force-push except with `--force-with-lease` on your own branch.
- At startup, fetch from origin and create your branch from `origin/main`. Read your story and confirm every item in **Depends on** is merged before starting. If a dependency is not merged, stop and report the blocker.
- Work in small commits: failing test, passing implementation, then refactor. Push after each green commit.
- Before opening a pull request, rebase on `origin/main`, run `npm test`, and confirm no existing test was edited.
- Open the pull request with `gh pr create` using `.github/pull_request_template.md`. Keep one story per pull request and aim for fewer than 400 changed lines unless the story requires more.
- Edit only files in your agent's owned folders. For work outside those folders, open a separate small pull request or ask the project owner.
- Shared files (`package.json`, `main.js`, and documentation) change only in small, dedicated pull requests.
- Do not merge pull requests; the project owner merges them.
- If a rebase conflicts, resolve the conflict and rerun tests. Stop and ask if you are unsure how to resolve it.

### Agent folder ownership

| Agent | Owned folders |
| --- | --- |
| designer | `client/src/vehicle/model`, `client/public/models`, `design/` |
| map | `client/src/world`, `client/public/map` |
| vehicle | `client/src/vehicle` |
| economy | `client/src/economy` |
| race | `client/src/race` |
| net | `server/`, `client/src/net` |
| qa | `e2e/` |
| infra | Dockerfiles, `docker-compose.yml`, `.github/` |

Role instructions are in `agents/ORCHESTRATOR.md`, `agents/ARCHITECT.md`, `agents/DESIGNER.md`, `agents/QA.md`, `agents/DEV.md`, and `agents/WORKFLOW.md`.

Scripts for creating, shipping, and cleaning up agent worktrees live in `scripts/`.
