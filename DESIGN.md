# Dead Signal design

## Locked vertical-slice pillars

1. **Logical investigation:** truth is selected before the map and clues. The journal never invents the answer.
2. **A town that remembers:** residents, artifacts, case outcomes, radio fragments, and one headquarters repair persist.
3. **Short tension:** movement and tool use raise action-driven pressure; leaving early remains a valid outcome.
4. **Authored-feeling generation:** seeded graphs combine constrained modules, validation, deterministic retries, and a safe fallback.
5. **Mobile readability:** landscape, zone-sized targets, tap-to-move, large text, icon-plus-color evidence, and no hover dependency.

## Slice loop

Audio unlock → headquarters → incident board → daily/practice case → three-tool loadout → generated investigation → journal diagnosis → case report → persistent headquarters.

## Content

- Locations: roadside motel, small farm/barn, radio maintenance station.
- Anomalies: The Echo, The Borrower, The Root Signal.
- Residents: Mara Vellis, Tom Arlen, June Calder.
- Tools: Signal Meter, Resonance Recorder, Flash Camera, Seal Kit.
- Persistent rewards: agency reputation, research points, six unique artifacts, three radio fragments.

## Daily design

The featured case derives from the UTC date through `SeedService`. Practice seeds are deterministic from the profile and practice count. No streak is stored. Missing a date can create a short town-summary line but never removes progress.

## Failure

Players may leave voluntarily. The first wrong containment attempt escalates pressure and permits one recovery. A second wrong attempt or maximum pressure produces extraction. Evidence and journal knowledge remain.

## Vertical-slice success criteria

- The player understands the objective from the in-game briefing.
- A case can be solved from evidence rather than guessing.
- All three anomaly signatures feel mechanically distinct.
- A generated case can be restored from a save.
- A previous case changes a resident response.
- Practice remains enjoyable without a daily reward.
