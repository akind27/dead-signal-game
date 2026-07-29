# Art bible

## Visual target

Pure 2D, oblique top-down pixel art at a 640×360 internal landscape resolution. Ground uses a square modular grid. Structures and props show a narrow front face to create depth without a true diamond-isometric coordinate system.

## Rules

- Nearest-neighbor filtering and integer-aligned placement.
- 32×32 base tiles; characters read at roughly 24×32.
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

## Placeholder asset provenance

`game/assets/placeholder/generated/dead_signal_key_art.png` was generated with OpenAI’s built-in image-generation tool on 2026-07-29. The user-supplied screenshot was provided only as a broad reference for perspective and pixel readability. The generation prompt explicitly prohibited copying its layout, sprites, animals, structures, fences, and palette arrangement.

`public/og.png` is a purpose-built social preview derived from the original game concept with title and subtitle inside crop-safe margins.

The modular atlas and PWA icons are deterministic original placeholders produced by `game/tools/generate_placeholder_art.py`; they contain no third-party source material.

All placeholder assets are replaceable and are not represented as final commercial art.
