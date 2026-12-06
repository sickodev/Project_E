# Product Specification

## Vision and Player

A low-poly browser-based 4×4 open-world driving game. Players drive a capable truck across three hand-made islands, collect scrap, manage fuel, improve the truck, and race. The target player wants approachable off-road driving, visible progression, and quick races. Favor readable roads and landmarks over realism.

## Core Loop

Drive and explore → refuel and collect scrap → earn/spend money → improve the truck → find a race marker → complete a sprint or time trial → continue exploring with other players.

## V1 Systems

- **Map:** A fixed hand-made map with three regions: Dunes (3 km × 3 km), Mountains (4.5 km × 4.5 km), and Flatlands/Highway (5 km × 5 km). Prototype first on one 4 km × 4 km island with one road; then add a second island and bridge, followed by the third island. Roads carve/flatten terrain. Bridges connect islands. Water respawns the truck at its last road position or race checkpoint. Stream tiles and use LOD at a distance.
- **Map content:** Store map assets in root `public/map/`; the existing terrain noise map is `public/map/noiseTexture.png`. Keep biome, road, POI, and race data alongside it. Place gas stations, upgrade shops, scrap pickups, and race start markers in map data.
- **Truck:** Rapier raycast 4×4 vehicle with chase camera and handbrake. Press `R` to recover a flipped truck. Engine, tires, and suspension upgrades improve driving.
- **Fuel and economy:** Start with a full fuel tank. Fuel drains while driving; gas stations refill it. Collect scrap into a simple inventory and earn money from it. Spend money on truck upgrades.
- **Races:** Start at world markers. Support sprint and solo time trial routes with ordered checkpoints, a lobby/countdown, finish results, and money rewards.
- **Multiplayer:** Add after solo driving and races work. Colyseus connects players in the same world so they can see one another. The server is authoritative for money and race outcomes.
- **Progress and interface:** Name-only login, SQLite saves, and a basic HUD for speed, fuel, money, and race status.
- **Delivery:** Docker Compose runs the client and server containers; implement it near the end of the milestone sequence.

## Milestones and Acceptance

1. **Drivable truck on a hill:** Playwright loads the scene, applies throttle, and observes the truck move while Rapier keeps it grounded on a test slope. Owner hand-tests controllability.
2. **4 km map and streaming:** Map validation confirms one island, one road, valid bounds, and road carving. Vitest verifies tile selection/load/unload and LOD distance rules; Playwright crosses a tile edge without a visible or collision gap.
3. **Fuel, money, scrap, upgrades:** Vitest verifies fuel drain/refill, scrap inventory, balance changes, and upgrade purchases including insufficient funds. Playwright uses a gas station and upgrade shop.
4. **Solo time trial:** Vitest verifies checkpoint order, timing, finish, and money reward. Playwright starts at a marker, passes checkpoints, and sees results.
5. **Sprint and race lobby:** Vitest covers lobby/countdown/running/finished transitions and payout exactly once. Playwright starts a sprint from a marker, completes checkpoints, and sees the result and reward.
6. **Multiplayer:** Two Playwright clients join the Colyseus world and see each other. Server-room tests prove clients cannot set money or race outcomes.
7. **Saves:** Vitest verifies SQLite load/save for username, money, inventory, and upgrades; a restart test confirms progress persists.
8. **Docker:** `docker compose up --build` starts both services; a Playwright smoke test loads the client and connects to the server.
9. **Three islands and bridges:** Map validation confirms three connected islands and bridge road segments. Playwright can drive across both bridges; tile streaming and truck collision remain valid.

## Backlog

Procedural worlds, 20 km map, fast travel, gears, nitro, hunger, bladder, photos, theft, circuit, drag, rally, cops, entry fee, leaderboards, ghosts, rubberbanding, turns rule, interest radius, sound, Postgres, prices.
