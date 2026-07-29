# Technical plan

## Verified environment

- Godot: `4.6.3.stable.official.7d41c59c4`
- Node: `22.22.2`
- Renderer: Godot Compatibility
- Web: single-threaded WebAssembly/WebGL 2 export

## Separation

- `ContentDatabase`: authored definitions only.
- `CaseGenerator`: deterministic pure-data truth, graph, clues, validation, retries, fallback.
- `GameState`: runtime and persistent profile state.
- `SaveService`: schema validation, primary/backup writes, migration hooks.
- Views: presentation and user interaction.
- `LocationCanvas`: visual assembly and grid-aware navigation.
- `SignalShiftCanvas`: direct movement, collision, virtual joystick, universal action, order queue, workstation processing, surge hazards, scoring, and compact custom-drawn HUD.

## Generation

1. Hash seed and select truth.
2. Build a connected 4×3 zone graph with 6–9 meaningful nodes.
3. Select location-compatible authored module tags.
4. Place the anchor and signature evidence.
5. Add one fair decoy and pressure events.
6. Validate reachability, loadout alternatives, uniqueness, budget, and overlap.
7. Retry deterministic sub-seeds; use a known-safe authored fallback after the cap.

The headless test runner does not instantiate graphical scenes.

## Web/PWA

Godot produces the actual game PWA under `/game/`. The root Sites application is only a lightweight launch surface and host. The Godot manifest owns the installed-game start URL and offline cache.

The official Godot 4.6.3 WebAssembly runtime is 37.7 MB, above Sites' 25 MiB single-asset limit. Production packaging splits that generated file into two sub-limit chunks without altering the local export. The Worker streams the chunks in deterministic order at `/game/index.wasm`; an automated SHA-256 test proves the deployed bytes reconstruct the original runtime exactly.

## Deferred backend

The slice uses a local UTC seed provider behind the same interface intended for a future signed server seed. Competitive rewards, leaderboards, and device-clock trust are intentionally absent.

## Signal Shift runtime

The primary arcade round is deterministic from the UTC daily seed. Package tickets use three icon-defined recipes. Keyboard and touch vectors feed the same continuous movement path; the mobile action button and keyboard action feed the same pickup/hold/drop/deliver state machine. Practice uses a profile-derived seed, longer timers, and no station surges.
