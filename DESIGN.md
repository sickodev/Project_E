# Technical and Visual Design

## Architecture

```text
Browser: Vite + vanilla JS + Three.js + Rapier
  map/vehicle rendering, local controls, HUD
       │ Colyseus messages (after solo milestone)
       ▼
Node server: world presence + authoritative race/money rules
       │
       ▼
SQLite database on persistent volume
```

Client code lives in `client/src/{world,vehicle,poi,economy,race,net}`; hand-authored map assets are in root `public/map/`; server code is in `server/src`; browser smoke tests are in `e2e/`. Use Three.js for visuals and Rapier (`@dimforge/rapier3d-compat`) for vehicle and terrain physics. Keep `world`, `economy`, and `race` logic pure: no Three.js or Rapier imports. `window.__game` is development-only for Playwright.

## Map Data and Streaming

- The hand-made map is constant. Its fixed region bounds are Dunes 3 km × 3 km, Mountains 4.5 km × 4.5 km, and Flatlands/Highway 5 km × 5 km. Prototype first on a 4 km × 4 km map with one island and one road; add a second island and bridge, then the third island. Keep all islands, bridges, and roads in one map coordinate system.
- Map files are the source of truth. The existing noise map is `public/map/noiseTexture.png`; use it as the terrain noise input. Keep biome data, `roads.json` (splines/width/type), `pois.json` (gas stations/shops/scrap), and `races/*.json` (start markers/checkpoint routes) under `public/map/`. Never hardcode map positions in code. Road splines carve and flatten terrain.
- Stream 256 m tiles (default, change if needed); load within about 4 tiles of the truck and unload distant tiles. Use LOD meshes for distant terrain. Build Rapier heightfield colliders only for the 3×3 tiles around the truck. Visual terrain, road carving, bridge meshes, and collision must align. Water contact respawns at the last valid road position or race checkpoint.
- Validate map bounds, road connectivity, POI placement, race marker/checkpoint references, tile edges, and bridge collision before committing map data.

## Vehicle

Use a Rapier rigid chassis with four suspension raycasts for the 4×4 truck; render wheel visuals in Three.js. Add a chase camera, handbrake, and `R` flip recovery. Keep input, physics, and camera behavior in vehicle modules. Tune handling by driving the game manually; unit tests should cover deterministic controls/state only, not subjective feel.

## Races

Race data in `races/*.json` defines type, start marker, ordered checkpoints, and reward. V1 supports sprint and solo time trial. Use the state flow `lobby → countdown → running → finished`. Validate checkpoint order and route completion in pure race logic. Award money once when a valid finish occurs. The server owns race results and payouts after multiplayer is introduced.

## Multiplayer and Authority

Add Colyseus after solo play and races work. A world room synchronizes player presence so connected players can see each other. Race messages carry start/checkpoint/finish events; server validates race state and calculates race rewards. Server also owns money changes. Never accept client-supplied balances or race rewards. Name-only login identifies the local player profile; it is not credential-based authentication.

## Data and Saves

- **Player:** `id`, `username`, `money`, `fuel`, `fuelCapacity`, `inventory`, `upgrades`. Initialize fuel to `fuelCapacity` (full tank).
- **Inventory:** simple item/count records, initially scrap.
- **Upgrades:** level per `engine`, `tires`, and `suspension`.
- **Race:** `id`, `type`, `routeId`, `status`, `entrantIds`, `startedAt`, `results`.
- **SQLite tables:** `players(id, username, money, fuel, updated_at)`, `inventory(player_id, item_id, quantity)`, `upgrades(player_id, type, level)`, and `race_results(id, player_id, race_id, route_id, time_ms, reward, created_at)`. Use migrations, foreign keys, and transactions for balance/reward writes. Persist player progress across restarts.

## Testing

- **Vitest:** vehicle state/controls where deterministic; map parsing/validation and tile selection; fuel, scrap, inventory, and upgrade rules; race transitions/checkpoints/rewards; Colyseus room authority; SQLite repositories and migrations.
- **Playwright:** a few smoke flows: load and drive, use a station/shop, finish a time trial/sprint, and verify two clients see each other once multiplayer exists.
- **Hands-on:** truck feel, camera comfort, suspension, terrain/road alignment, and visual readability.
- Follow strict TDD for logic and server behavior: confirm the new test fails, implement to green, refactor, and retain existing tests unchanged.

## Docker and Development

Docker is milestone 8. Use two services: Vite client built and served by nginx; Node/Colyseus server. Mount a persistent SQLite volume and configure the client server URL through environment/config. Develop in WSL2 Ubuntu at `~/offroad`, use Node via nvm, and enable Docker Desktop WSL integration. Do not work under `/mnt/c`.

## Visual Direction

Low-poly geometry, clear silhouettes, broad color blocks, and readable road landmarks. Use warm sand for dunes, muted rock and scrub for mountains, and dark asphalt with pale shoulders for highway areas. Keep HUD minimal: speed, fuel, money, and race status. Use a readable sans-serif UI font.

## Open Questions

- How should the three fixed regions be positioned and connected within the total map bounds?
- What fuel-tank capacity should define the initial full tank?
- Should usernames be unique, and how should a returning player select a saved profile?
