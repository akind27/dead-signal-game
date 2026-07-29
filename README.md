# Dead Signal — playable vertical slice

Dead Signal is an original, mobile-first paranormal deduction game. This repository contains:

- `game/`: the Godot 4 project and headless tests.
- `public/game/`: the exported Web/PWA build generated from the Godot project.
- `app/`: the very small launch page used for hosted delivery.

The supplied farm screenshot was used only as a broad reference for oblique pixel-art readability. No source art from it is included.

## Required versions

- Godot `4.6.3.stable.official.7d41c59c4` (the installed version used for this slice)
- Node.js `22.22.2` or compatible Node 22

Godot 4 Web export currently requires GDScript for this project. The renderer is Compatibility and the Web preset is single-threaded.

## Run in Godot

```sh
godot --editor --path game
```

Press **F6/F5**, or run:

```sh
godot --path game
```

The first screen is an explicit audio-unlock interaction. The game then opens at the agency headquarters.

## Controls

- Mouse or touch: select, move, inspect, use tools.
- `Esc`: close an overlay or return.
- Arrow keys/WASD: optional investigation navigation.
- `J`: open the investigation journal.

The investigation uses generous zone-sized touch targets rather than pixel-perfect object taps.

## Tests

```sh
godot --headless --path game --script res://tests/test_runner.gd
godot --headless --path game res://tests/view_smoke.tscn
```

The runners validate 1,000 deterministic case seeds, save/backup/migration paths, payload-driven views, and a generated investigation mount. A non-zero exit code means a real failure. The seed run also writes an ignored local report to `game/test-reports/generator-seeds.csv`.

To inspect a particular seed, start the game, enter the headquarters, select **Generator debug**, and submit the seed.

## Export for Web/PWA

Install the matching Godot export templates, then:

```sh
mkdir -p public/game
godot --headless --path game --export-release Web ../public/game/index.html
```

The Web preset enables:

- single-threaded Web export;
- PWA service worker and offline cache;
- standalone display;
- landscape orientation;
- 144, 180, and 512 pixel application icons.

`public/game/` is a generated build directory and is ignored by Git. Run the export command before `npm run build`; the Sites archive contains the resulting game files even though the large WebAssembly binary is not stored in the source repository.

Serve the repository through HTTPS in production. For local export testing:

```sh
python3 -m http.server 8080 --directory public
```

Open `http://localhost:8080/game/`. Do not open `index.html` with `file://`.

## Install the PWA

- Android/Chromium: use the browser’s Install/Add to Home Screen action.
- iPhone/iPad: open the game in Safari, use Share → Add to Home Screen, and enable Open as Web App.

The install flow must still be verified on the specific phones in `MOBILE_TEST_MATRIX.md`; desktop emulation does not count as a mobile pass.

## Offline behavior

After one successful online launch, the generated service worker caches the build. Headquarters, practice cases, the cached active case, and local saves remain available. Browser storage can still be evicted; the game detects unavailable persistence and warns rather than claiming a successful save.

## Save data

The project uses versioned JSON in `user://dead_signal_save.json` plus `user://dead_signal_save.backup.json`. Web exports map `user://` to browser IndexedDB. The primary file is validated before use; a valid backup is offered automatically if the primary is malformed.

## Replace placeholder art

Replace assets under `game/assets/placeholder/` while preserving filenames and dimensions, or update the relevant texture paths. The generated key art’s provenance is recorded in `ART_BIBLE.md`.

## Add content

- New anomaly: add its evidence signature, behaviors, anchors, containment protocol, and pressure events in `game/scripts/autoload/content_database.gd`. The generator tests must still prove a unique solution.
- New room module: add a connector/walkability definition to the location catalog and a matching visual module in `game/scripts/visual/location_canvas.gd`.
- New location family: add its palette, props, residents, anchor compatibility, briefing templates, and at least eight deterministic layout variations.

## Hosting

The root web project packages the exported game for production hosting. Build it with:

```sh
npm run build
```

Production: [play Dead Signal](https://dead-signal-akind.akind10.chatgpt.site)

See `TECHNICAL_PLAN.md`, `TEST_PLAN.md`, `PERFORMANCE_REPORT.md`, and `KNOWN_ISSUES.md` for verified status and limitations.
