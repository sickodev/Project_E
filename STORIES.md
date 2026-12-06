# V1 Stories

Stories are ordered for one agent session and one commit each. Use strict TDD for logic and server behavior; truck feel is hand-tested. Sizes are rough planning estimates.

## Milestone 1: Drivable Truck on a Hill

### S1.1 Development scene and smoke-test harness
- **As a** developer, **I want** a browser scene and test command that boot reliably, **so that** truck work has a repeatable starting point.
- **Acceptance criteria:** `npm run dev` serves the scene; Playwright loads it and finds the game canvas; test scripts run from the repository root.
- **Test type:** Playwright
- **Test first:** `game-starts.spec.js` — page load shows the canvas without console errors.
- **Files:** `client/src/main.js`, `client/index.html`, `e2e/game-starts.spec.js`, `package.json`
- **Depends on:** None
- **Size:** S
- **Status:** Ready

### S1.2 Rapier 4×4 truck drives and stays grounded on a hill
- **As a** player, **I want** a four-wheel-drive truck with raycast suspension, **so that** I can drive across a test slope.
- **Acceptance criteria:** All four wheel rays produce suspension contact on the test hill; throttle moves the truck forward; the chassis remains above the ground for a 5-second drive (default, change if needed).
- **Test type:** Playwright
- **Test first:** `truck-hill.spec.js` — after throttle input, truck position advances and chassis does not fall through the hill.
- **Files:** `client/src/vehicle/{truck,physics}.js`, `client/src/world/test-hill.js`, `e2e/truck-hill.spec.js`
- **Depends on:** S1.1
- **Size:** M
- **Status:** Blocked by S1.1

### S1.2a Primitive truck model
- **As a** developer, **I want** a low-poly primitive truck model with named wheel meshes, **so that** the vehicle has a consistent, testable visual asset.
- **Acceptance criteria:** `buildTruck.js` returns a `THREE.Group`; the four separate wheel meshes are named `wheel_FL`, `wheel_FR`, `wheel_RL`, and `wheel_RR`; the model origin is at the body center and its forward direction is +Z; geometry stays within the default 3,000 triangle budget.
- **Test type:** Vitest and hand-test for look.
- **Test first:** `buildTruck.test.js` — validates wheel part names and mesh/triangle counts; hand-test model proportions and readability in the scene.
- **Files:** `client/src/vehicle/model/buildTruck.js`, `client/src/vehicle/model/buildTruck.test.js`
- **Depends on:** S1.1
- **Labels:** `needs-art`
- **Size:** S
- **Status:** Blocked until the `needs-art` label is available.

### S1.3 Chase camera and handbrake
- **As a** player, **I want** a chase camera and handbrake, **so that** I can see the route and control slides.
- **Acceptance criteria:** Camera follows the truck without clipping through the test hill; handbrake input reduces rear-wheel motion and can be released to resume driving.
- **Test type:** Playwright
- **Test first:** `truck-controls.spec.js` — camera target follows truck position and handbrake input changes wheel speed.
- **Files:** `client/src/vehicle/{camera,controls}.js`, `e2e/truck-controls.spec.js`
- **Depends on:** S1.2
- **Size:** S
- **Status:** Blocked by S1.2

### S1.4 Flip recovery on R
- **As a** player, **I want** to recover a flipped truck with `R`, **so that** I can continue driving.
- **Acceptance criteria:** Pressing `R` restores an upright orientation at the current safe position; recovery does not reset money or fuel.
- **Test type:** Playwright
- **Test first:** `truck-recovery.spec.js` — flipped truck becomes upright after the recovery key event.
- **Files:** `client/src/vehicle/recovery.js`, `client/src/vehicle/controls.js`, `e2e/truck-recovery.spec.js`
- **Depends on:** S1.2
- **Size:** S
- **Status:** Blocked by S1.2

## Milestone 2: 4 km Map and Tile Streaming

### S2.1 Load the one-island, one-road prototype map
- **As a** developer, **I want** the hand-authored 4 km × 4 km map loaded from data, **so that** roads and terrain are not hardcoded in gameplay code.
- **Acceptance criteria:** Prototype contains one island and one road; map loader reads noise/height, biome, road, POI, and race data from the agreed map directory; road splines carve/flatten terrain; invalid bounds or missing assets fail with a useful error.
- **Test type:** Vitest
- **Test first:** `map-loader.test.js` — valid fixture loads its bounds and road; missing road data returns a validation error.
- **Files:** `client/src/world/{map-loader,map-schema}.js`, `client/public/map/{noiseTexture.png,biomes.png,roads.json,pois.json,races/}`
- **Depends on:** S1.1
- **Size:** M
- **Status:** Blocked by S1.1

### S2.2 Tile coordinate and load-set logic
- **As a** developer, **I want** pure tile indexing and load-set functions, **so that** streaming decisions are deterministic and testable.
- **Acceptance criteria:** With 256 m tiles (default, change if needed), tile-to-world-to-tile round-trips preserve indices; tiles-to-load for a position and radius contains the current tile and every intersecting tile within a 4-tile radius (default, change if needed); negative and edge coordinates behave consistently.
- **Test type:** Vitest
- **Test first:** `tiles.test.js` — every sampled index round-trips and the computed load set includes the expected radius boundary.
- **Files:** `client/src/world/tiles.js`, `client/src/world/tiles.test.js`
- **Depends on:** S2.1
- **Size:** S
- **Status:** Blocked by S2.1

### S2.3 Stream terrain tiles and distant LOD
- **As a** player, **I want** nearby terrain streamed with distant terrain rendered at lower detail, **so that** I can drive across the prototype map smoothly.
- **Acceptance criteria:** Entering a tile loads it and leaving the load radius unloads it; only the 3×3 tile neighborhood around the truck has Rapier terrain colliders; distant tiles use LOD; crossing a tile seam has no visible or collision gap.
- **Test type:** Playwright
- **Test first:** `tile-streaming.spec.js` — drive across a tile boundary and assert adjacent terrain stays visible and collision-supported.
- **Files:** `client/src/world/tile-plan.js`, `client/src/render/{world-streamer,terrain-lod}.js`, `e2e/tile-streaming.spec.js`
- **Depends on:** S2.2
- **Size:** M
- **Status:** Blocked by S2.2

### S2.4 Validate map placement and spawn safety
- **As a** developer, **I want** map validation for land, slope, roads, races, and spawn, **so that** authored content cannot place the player or interactions in invalid locations.
- **Acceptance criteria:** POIs are on land and under the configured slope cap (15° default, change if needed); race checkpoints lie on land or road; spawn is above water; prototype road graph is connected; invalid fixtures fail with the relevant entity ID.
- **Test type:** Vitest
- **Test first:** `map-validation.test.js` — a POI on water or over the slope cap and a spawn below water are rejected.
- **Files:** `client/src/world/map-validation.js`, `client/src/world/map-validation.test.js`, `client/public/map/{pois.json,races/}`
- **Depends on:** S2.1
- **Size:** M
- **Status:** Blocked by S2.1

## Milestone 3: Fuel, Money, Scrap, and Upgrades

### S3.1 Basic driving HUD
- **As a** player, **I want** speed, fuel, money, and race status visible, **so that** I can understand my current state while driving.
- **Acceptance criteria:** HUD updates speed/fuel/money from game state; race status is hidden outside a race; HUD remains readable at the prototype resolution.
- **Test type:** Playwright
- **Test first:** `hud.spec.js` — changing exposed speed/fuel/money state updates the corresponding HUD values.
- **Files:** `client/src/{main,hud}.js`, `e2e/hud.spec.js`
- **Depends on:** S1.1
- **Size:** S
- **Status:** Blocked by S1.1

### S3.2 Full-tank start and fuel drain
- **As a** player, **I want** to start with a full tank and use fuel while driving, **so that** fuel is a simple driving resource.
- **Acceptance criteria:** New player starts at `fuelCapacity`; fuel decreases only while driving; fuel never drops below zero; drain rate is a configuration value.
- **Test type:** Vitest
- **Test first:** `fuel.test.js` — a new state starts full and driving for one simulated second decreases fuel without going negative.
- **Files:** `client/src/economy/fuel.js`, `client/src/economy/fuel.test.js`
- **Depends on:** S1.2
- **Size:** S
- **Status:** Blocked by S1.2

### S3.3 Gas station refill interaction
- **As a** player, **I want** to refill at a gas station, **so that** I can continue driving after using fuel.
- **Acceptance criteria:** Only a gas-station POI refills fuel; refill caps at `fuelCapacity`; repeated refill while full does not change state; fuel pricing remains configuration-driven.
- **Test type:** Vitest
- **Test first:** `refuel.test.js` — partial fuel becomes full and a full tank remains unchanged after refill.
- **Files:** `client/src/economy/refuel.js`, `client/src/poi/gas-station.js`, `client/src/economy/refuel.test.js`
- **Depends on:** S2.4, S3.2
- **Size:** S
- **Status:** Blocked by S3.2

### S3.4 Scrap pickup, inventory, and money reward
- **As a** player, **I want** to collect scrap into a simple inventory and earn money, **so that** exploration gives me upgrade funds.
- **Acceptance criteria:** One pickup increments its inventory count exactly once and applies its configured money reward exactly once; duplicate interaction cannot duplicate the reward.
- **Test type:** Vitest
- **Test first:** `scrap-pickup.test.js` — collecting one scrap item increments count and balance once; a second collect is rejected.
- **Files:** `client/src/{economy/inventory.js,poi/scrap-pickup.js}`, `client/src/economy/scrap-pickup.test.js`
- **Depends on:** S2.4
- **Size:** S
- **Status:** Blocked by S2.4

### S3.5 Buy engine, tire, and suspension upgrades
- **As a** player, **I want** to buy engine, tire, and suspension upgrades, **so that** I can improve my truck.
- **Acceptance criteria:** Each upgrade type can be purchased from an upgrade-shop POI; purchase changes the matching level and balance once; insufficient balance leaves both unchanged; costs come from configuration.
- **Test type:** Vitest
- **Test first:** `upgrades.test.js` — each upgrade increments only its own level and insufficient balance makes no state change.
- **Files:** `client/src/economy/upgrades.js`, `client/src/poi/upgrade-shop.js`, `client/src/economy/upgrades.test.js`
- **Depends on:** S3.4
- **Size:** M
- **Status:** Blocked by S3.4

## Milestone 4: Solo Time Trial

### S4.1 Time-trial route and checkpoint validation
- **As a** developer, **I want** ordered, validated time-trial route data, **so that** a run can only finish after valid checkpoints.
- **Acceptance criteria:** Route has a start marker and at least one checkpoint; checkpoint IDs are unique and ordered; checkpoints are on land or road; invalid routes fail map validation.
- **Test type:** Vitest
- **Test first:** `time-trial-route.test.js` — skipping or reordering a checkpoint prevents route completion.
- **Files:** `client/src/race/{route,checkpoint-validation}.js`, `client/public/map/races/`, `client/src/race/time-trial-route.test.js`
- **Depends on:** S2.4
- **Size:** S
- **Status:** Blocked by S2.4

### S4.2 Start, time, finish, and reward a solo time trial
- **As a** player, **I want** to start and finish a time trial, **so that** I can race a route and earn money.
- **Acceptance criteria:** Start marker begins timing; valid checkpoints advance progress; finish records elapsed time and applies one configured money reward; invalid checkpoint order cannot finish.
- **Test type:** Playwright
- **Test first:** `time-trial.spec.js` — marker start followed by all ordered checkpoints produces one result and one reward.
- **Files:** `client/src/race/time-trial.js`, `client/src/poi/race-marker.js`, `e2e/time-trial.spec.js`
- **Depends on:** S4.1, S3.1
- **Size:** M
- **Status:** Blocked by S4.1

## Milestone 5: Sprint and Race Lobby

### S5.1 Local race lobby and countdown
- **As a** player, **I want** a sprint lobby and countdown at a race marker, **so that** the start is clear and consistent.
- **Acceptance criteria:** State transitions `lobby → countdown → running`; countdown lasts 3 seconds (default, change if needed); controls cannot advance the route before running; cancel/exit returns to free drive.
- **Test type:** Vitest
- **Test first:** `race-lobby.test.js` — lobby cannot enter running before countdown completes.
- **Files:** `client/src/race/{lobby,countdown}.js`, `client/src/race/race-lobby.test.js`
- **Depends on:** S4.2
- **Size:** S
- **Status:** Blocked by S4.2

### S5.2 Sprint checkpoints, finish, and reward
- **As a** player, **I want** a sprint route with checkpoints and a finish result, **so that** I can race between map locations.
- **Acceptance criteria:** Sprint starts from a mapped marker; checkpoints must be crossed in order; valid finish transitions to results and pays one configured money reward; duplicate finish cannot pay twice.
- **Test type:** Playwright
- **Test first:** `sprint.spec.js` — complete a sprint through ordered checkpoints and assert exactly one result/reward.
- **Files:** `client/src/race/sprint.js`, `client/public/map/races/`, `e2e/sprint.spec.js`
- **Depends on:** S5.1
- **Size:** M
- **Status:** Blocked by S5.1

## Milestone 6: Multiplayer

### S6.1 Colyseus world room and name-only join
- **As a** player, **I want** to join the world with a username, **so that** I can enter multiplayer without account setup.
- **Acceptance criteria:** Server accepts a non-empty username and assigns a player ID; malformed/empty names are rejected; room state contains connected player IDs and display names.
- **Test type:** Vitest
- **Test first:** `world-room.test.js` — valid username joins and empty username is rejected.
- **Files:** `server/src/{rooms/world-room,players}.js`, `server/src/rooms/world-room.test.js`
- **Depends on:** S5.2
- **Size:** M
- **Status:** Blocked by S5.2

### S6.2 See nearby players
- **As a** player, **I want** to see other connected players driving, **so that** the world feels shared.
- **Acceptance criteria:** Two clients in one room receive each other's position and display name; disconnect removes the departed player; remote vehicles interpolate between received updates.
- **Test type:** Playwright
- **Test first:** `multiplayer-presence.spec.js` — two browser clients join and the first observes the second player.
- **Files:** `client/src/net/{world-client,remote-player}.js`, `server/src/rooms/world-room.js`, `e2e/multiplayer-presence.spec.js`
- **Depends on:** S6.1
- **Size:** M
- **Status:** Blocked by S6.1

### S6.3 Server owns money and rejects teleporting
- **As a** developer, **I want** the server to validate money changes and movement, **so that** clients cannot grant themselves money or jump to impossible positions.
- **Acceptance criteria:** Client cannot submit a replacement balance; only valid server-side rewards mutate money; movement exceeding configured speed/displacement limits is rejected and corrected to the last valid position.
- **Test type:** Vitest
- **Test first:** `authority.test.js` — forged balance and impossible position messages leave server state unchanged.
- **Files:** `server/src/{economy,rooms/world-room}.js`, `server/src/authority.test.js`
- **Depends on:** S6.1
- **Size:** M
- **Status:** Blocked by S6.1

### S6.4 Server owns race state and rewards
- **As a** player, **I want** multiplayer race outcomes decided by the server, **so that** race rewards are consistent for everyone.
- **Acceptance criteria:** Server validates lobby/countdown/checkpoint/finish order; clients cannot set placement or reward; each valid finish pays once; invalid or duplicate finish is rejected.
- **Test type:** Vitest
- **Test first:** `race-room.test.js` — forged finish/reward is rejected and a valid finish pays once.
- **Files:** `server/src/rooms/race-room.js`, `server/src/race/`, `server/src/rooms/race-room.test.js`
- **Depends on:** S6.3
- **Size:** M
- **Status:** Blocked by S6.3

## Milestone 7: Saves

### S7.1 SQLite schema and migrations
- **As a** developer, **I want** versioned SQLite tables for player progress, **so that** saves are consistent across releases.
- **Acceptance criteria:** Schema stores username, money, fuel, inventory, and upgrades; migration creates a new database and safely upgrades the prior schema; foreign keys are enabled.
- **Test type:** Vitest
- **Test first:** `migrations.test.js` — empty database migrates to the expected tables and version.
- **Files:** `server/src/db/{migrations,schema}.js`, `server/src/db/migrations.test.js`
- **Depends on:** S6.3
- **Size:** S
- **Status:** Blocked by S6.3

### S7.2 Load and save a name-only player profile
- **As a** player, **I want** my progress saved under my username, **so that** my truck state persists between sessions.
- **Acceptance criteria:** Join loads matching profile or creates a new one with full fuel; money, fuel, inventory, and upgrades persist after disconnect and server restart; no password is required.
- **Test type:** Vitest
- **Test first:** `player-save.test.js` — save, close, and reopen database restores all fields for the username.
- **Files:** `server/src/{players,db/player-repository}.js`, `server/src/db/player-save.test.js`
- **Depends on:** S7.1
- **Size:** M
- **Status:** Blocked by S7.1

## Milestone 8: Docker

### S8.1 Build and run client/server with Compose
- **As a** developer, **I want** client and server containers with persistent SQLite storage, **so that** V1 can run reproducibly.
- **Acceptance criteria:** `docker compose up --build` starts nginx client and Node server; SQLite uses a named volume; client connects using configured server URL; containers report healthy.
- **Test type:** Playwright
- **Test first:** `docker-smoke.spec.js` — browser loads the containerized client and completes a server connection check.
- **Files:** `Dockerfile.client`, `Dockerfile.server`, `docker-compose.yml`, `.dockerignore`, `e2e/docker-smoke.spec.js`
- **Depends on:** S7.2
- **Size:** M
- **Status:** Blocked by S7.2

## Milestone 9: Three Islands and Bridges

### S9.1 Add second island and bridge
- **As a** player, **I want** to drive from the prototype island across a bridge to the second island, **so that** the map expands without a loading break.
- **Acceptance criteria:** Add the 4.5 km × 4.5 km Mountains region (default from product map spec); bridge connects road endpoints; bridge visual and collider align; streaming works across both ends.
- **Test type:** Playwright
- **Test first:** `bridge-crossing.spec.js` — drive across the bridge and remain supported by collision throughout.
- **Files:** `client/public/map/{roads.json,biomes.png}`, `e2e/bridge-crossing.spec.js`
- **Depends on:** S8.1, S2.3
- **Size:** M
- **Status:** Blocked by S8.1

### S9.2 Add third island and bridge connections
- **As a** player, **I want** to drive to the Flatlands/Highway region, **so that** all three map regions are reachable.
- **Acceptance criteria:** Add the 5 km × 5 km Flatlands/Highway region; bridge roads connect it to the existing map; water remains impassable except at bridge road surfaces; water contact respawns at last road or race checkpoint.
- **Test type:** Playwright
- **Test first:** `three-islands.spec.js` — drive over all bridge links and verify water contact respawn.
- **Files:** `client/public/map/{roads.json,biomes.png}`, `client/src/world/water-respawn.js`, `e2e/three-islands.spec.js`
- **Depends on:** S9.1
- **Size:** M
- **Status:** Blocked by S9.1

### S9.3 Validate island road graph and completed map
- **As a** developer, **I want** map validation to prove every island is road-connected, **so that** no authored region is unreachable.
- **Acceptance criteria:** Road graph has three island components joined into one connected graph; tile indices round-trip at map edges; POIs remain on land and below slope limit; race checkpoints lie on land/road; spawn is above water; map validation passes before map data commit.
- **Test type:** Vitest
- **Test first:** `island-connectivity.test.js` — disconnected bridge endpoint fails, connected three-island graph passes.
- **Files:** `client/src/world/map-validation.js`, `client/src/world/island-connectivity.test.js`, `client/public/map/{roads.json,pois.json,races/}`
- **Depends on:** S9.2
- **Size:** S
- **Status:** Blocked by S9.2

## Definition of Done

- New behavior has a failing test written first, then implementation makes it pass.
- Relevant tests are green; run `npm test` before calling implementation done and relevant Playwright smoke tests for browser changes.
- No existing test was edited or weakened to make a change pass.
- Change is one reviewable story and one small commit; update docs when behavior or setup changes.
- Hand-test truck feel; do not substitute automated assertions for subjective handling.

## Backlog (no stories)

Procedural worlds, 20 km map, fast travel, weather, gears, nitro, hunger, burgers, bladder and pee points, photos, theft, circuit, drag, rally, cops, entry fee, leaderboards, ghosts, rubberbanding, turns rule, interest radius, sound, Postgres, prices.

## Open Questions

- The request specifies `client/public/map/`, while the current guides and existing noise map use root `public/map/`; which path is canonical?
- What total map bounds and bridge layout fit the three fixed region dimensions?
- What fuel capacity/drain settings and race reward amounts should V1 use?
- Should usernames be unique, and how should a returning player select a saved profile?
