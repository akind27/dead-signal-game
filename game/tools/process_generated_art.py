#!/usr/bin/env python3
"""Prepare generated raster art for the game's fixed 640x360 pixel canvas."""

from pathlib import Path

from PIL import Image


ROOT = Path(__file__).resolve().parents[1]
ASSET_DIR = ROOT / "assets" / "visual" / "generated"
SOURCE_DIR = ROOT.parent / "art_sources" / "generated"


def build_investigator() -> None:
    source_path = SOURCE_DIR / "investigator-full.png"
    output_path = ASSET_DIR / "investigator.png"
    source = Image.open(source_path).convert("RGBA")
    alpha_bounds = source.getchannel("A").getbbox()
    if alpha_bounds is None:
        raise RuntimeError(f"No visible pixels in {source_path}")
    cropped = source.crop(alpha_bounds)
    target_height = 64
    target_width = max(1, round(cropped.width * target_height / cropped.height))
    sprite = cropped.resize((target_width, target_height), Image.Resampling.NEAREST)
    sprite.save(output_path, optimize=True)
    print(f"Wrote {output_path.relative_to(ROOT)} ({target_width}x{target_height})")


if __name__ == "__main__":
    build_investigator()
