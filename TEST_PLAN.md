# Test plan

## Automated

`game/tests/test_runner.gd` validates:

- 1,000 deterministic seeds;
- graph and mandatory-zone reachability;
- unique evidence signature;
- valid anchor and containment;
- any allowed three-tool loadout retaining a solution path;
- action budget;
- deterministic regeneration;
- retry/fallback reporting;
- new save, save/load, missing optional fields, migration hook, corrupt primary with valid backup, settings, and active-case restoration.

Each run writes `game/test-reports/generator-seeds.csv` with all 1,000 seeds, generation time, retry count, failure category, and result. The report is generated locally and intentionally ignored by Git.

`game/tests/view_smoke.tscn` mounts payload-driven UI views and a generated investigation with project autoloads enabled:

```sh
godot --headless --path game res://tests/view_smoke.tscn
```

## Manual desktop

- Chrome, Firefox, Safari where available.
- Mouse, keyboard, resizing, refresh, offline reload, cached reload.
- Console errors and failed asset requests.

Verified in the in-app Chromium browser: responsive launcher rendering, launcher DOM/accessibility structure, exported WebAssembly boot, and first-tap game screen rendering. Canvas interaction and offline reload still require manual browser/device checks.

## Real mobile

The required iPhone and Android checks are tracked in `MOBILE_TEST_MATRIX.md`. They remain unpassed until performed on actual hardware.

## Acceptance

No critical errors, no known save loss, no known unsolvable case, a complete coherent case, and honest documentation of unverified mobile behavior.
