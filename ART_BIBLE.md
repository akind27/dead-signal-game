# Art bible

## Visual target

Pure 2D, oblique top-down pixel art at a 640×360 internal landscape resolution. Each location is a dense illustrated diorama. A hidden 4×3 navigation graph maps generated zones onto authored walkable landmarks, so procedural routes remain visible without covering the art in room tiles.

## Rules

- Nearest-neighbor filtering and integer-aligned placement.
- Illustrated environments remain readable at 640×360; the investigator reads at 40×64.
- Bottom-center visual anchoring and ground-position draw order.
- Near-black plum outlines instead of absolute black.
- Muted olive, rust, slate, faded cream, and dusty blue environments.
- Amber identifies human safety and agency equipment.
- Cyan identifies signal activity; magenta identifies dangerous contradiction; acid green identifies Root Signal growth.
- Evidence always uses an icon plus a color.
- Effects are short and restrained; no jump-scare flashes.

## Location identities

- **Old Road motel:** faded burgundy doors, nicotine cream walls, wet asphalt, vacancy-red lamps.
- **North Fields:** ochre soil, corrugated rust, dead grass, sick green growth.
- **Relay Hill:** blue slate concrete, cyan cable light, tower red, black conifers.
- **Headquarters:** warm desk lamps, patched dark wood, paper labels, repaired radio glow.

## UI

Worn field-equipment language: stamped tabs, scratched dark panels, faded paper cards, monospace readouts, and large high-contrast controls. UI chrome never covers the active evidence marker.

## Generated asset provenance

The production environment set in `game/assets/visual/generated/` was generated with OpenAI's built-in image-generation tool on 2026-07-29 and processed locally to the game's native resolution. It contains:

- the converted railway-depot headquarters;
- the abandoned roadside motel;
- the storm-damaged dairy farm;
- the hilltop radio maintenance station;
- the isolated field investigator sprite.

The user-supplied screenshot was used only as a visual-language reference for oblique perspective, pixel readability, outline weight, environmental density, and tactile surface treatment. Every prompt explicitly required an original layout and prohibited copying the reference's farm arrangement, crops, animals, fences, and specific objects.

The high-resolution generated source files are retained locally under the ignored `art_sources/generated/` directory. `game/tools/process_generated_art.py` reproduces the final investigator crop and scale.

## Earlier placeholder provenance

`game/assets/placeholder/generated/dead_signal_key_art.png` was generated with OpenAI’s built-in image-generation tool on 2026-07-29. The user-supplied screenshot was provided only as a broad reference for perspective and pixel readability. The generation prompt explicitly prohibited copying its layout, sprites, animals, structures, fences, and palette arrangement.

`public/og.png` is a purpose-built social preview derived from the original game concept with title and subtitle inside crop-safe margins.

The modular atlas and PWA icons are deterministic original placeholders produced by `game/tools/generate_placeholder_art.py`; they contain no third-party source material.

The remaining tool and artifact icons are replaceable placeholders. The four environment illustrations and investigator are the current production visual direction, not a final commercial sprite atlas.
