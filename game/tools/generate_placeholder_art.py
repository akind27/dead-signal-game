"""Generate deterministic, original placeholder pixel art for Dead Signal.

The script uses only Pillow primitives and contains no third-party source art.
Run from the repository root with:
    python3 game/tools/generate_placeholder_art.py
"""

from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
ASSET_ROOT = ROOT / "assets" / "placeholder"
ICON_ROOT = ASSET_ROOT / "icons"
PWA_ROOT = ASSET_ROOT / "pwa"

INK = "#15131a"
DEEP = "#20252b"
SLATE = "#39454a"
CREAM = "#d8cfb2"
OLIVE = "#65705a"
MOSS = "#84935e"
RUST = "#8f4e39"
AMBER = "#e8a84c"
CYAN = "#5fd6ca"
MAGENTA = "#c45b82"
ROOT_GREEN = "#94b85a"


def ensure_dirs() -> None:
    ICON_ROOT.mkdir(parents=True, exist_ok=True)
    PWA_ROOT.mkdir(parents=True, exist_ok=True)


def pixel_icon(name: str, draw_fn) -> None:
    image = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    draw_fn(draw)
    image.save(ICON_ROOT / f"{name}.png")


def outline_box(draw: ImageDraw.ImageDraw, box, fill, outline=INK, width=2) -> None:
    draw.rectangle(box, fill=outline)
    x0, y0, x1, y1 = box
    draw.rectangle((x0 + width, y0 + width, x1 - width, y1 - width), fill=fill)


def draw_signal_meter(draw: ImageDraw.ImageDraw) -> None:
    outline_box(draw, (6, 7, 25, 27), DEEP)
    draw.rectangle((9, 10, 22, 17), fill="#a9d2b4")
    draw.line((10, 16, 14, 13, 17, 15, 21, 11), fill=CYAN, width=2)
    for x, h in ((10, 3), (14, 5), (18, 8), (22, 11)):
        draw.rectangle((x, 6 - h // 2, x + 2, 6), fill=CYAN)
    draw.rectangle((10, 21, 13, 24), fill=AMBER)
    draw.rectangle((18, 21, 21, 24), fill=RUST)


def draw_recorder(draw: ImageDraw.ImageDraw) -> None:
    outline_box(draw, (7, 5, 24, 28), "#30383d")
    draw.rectangle((10, 8, 21, 12), fill=CREAM)
    draw.line((10, 17, 12, 15, 14, 19, 16, 14, 18, 18, 21, 16), fill=CYAN, width=2)
    draw.rectangle((10, 23, 13, 25), fill=AMBER)
    draw.rectangle((16, 23, 21, 25), fill=SLATE)


def draw_camera(draw: ImageDraw.ImageDraw) -> None:
    outline_box(draw, (4, 10, 27, 25), "#3d4144")
    draw.rectangle((9, 7, 16, 11), fill=INK)
    draw.rectangle((10, 9, 15, 11), fill=RUST)
    draw.ellipse((11, 13, 21, 23), fill=INK)
    draw.ellipse((14, 16, 18, 20), fill=CYAN)
    draw.rectangle((23, 13, 25, 16), fill=AMBER)


def draw_seal(draw: ImageDraw.ImageDraw) -> None:
    draw.ellipse((5, 5, 27, 27), fill=INK)
    draw.ellipse((8, 8, 24, 24), fill=AMBER)
    draw.ellipse((11, 11, 21, 21), fill=DEEP)
    draw.line((16, 9, 16, 23), fill=CREAM, width=2)
    draw.line((9, 16, 23, 16), fill=CREAM, width=2)
    draw.rectangle((14, 14, 18, 18), fill=CYAN)


def draw_evidence(draw: ImageDraw.ImageDraw, color: str, kind: str) -> None:
    draw.ellipse((5, 5, 27, 27), fill=INK)
    draw.ellipse((8, 8, 24, 24), fill=color)
    if kind == "signal":
        draw.line((10, 18, 13, 14, 16, 18, 20, 11, 22, 14), fill=INK, width=2)
    elif kind == "audio":
        for x, h in ((11, 5), (15, 10), (19, 7), (22, 3)):
            draw.rectangle((x, 16 - h // 2, x + 1, 16 + h // 2), fill=INK)
    elif kind == "visual":
        draw.polygon(((9, 16), (14, 11), (20, 11), (24, 16), (20, 21), (14, 21)), fill=INK)
        draw.rectangle((15, 14, 18, 18), fill=CREAM)
    elif kind == "organic":
        draw.line((16, 22, 16, 11), fill=INK, width=2)
        draw.line((16, 16, 11, 13), fill=INK, width=2)
        draw.line((16, 18, 21, 14), fill=INK, width=2)
    elif kind == "memory":
        draw.arc((10, 10, 22, 22), 30, 300, fill=INK, width=2)
        draw.polygon(((10, 10), (15, 10), (11, 14)), fill=INK)
    else:
        draw.rectangle((11, 11, 21, 21), outline=INK, width=2)


def draw_anomaly(draw: ImageDraw.ImageDraw, color: str, form: str) -> None:
    if form == "echo":
        draw.arc((4, 7, 23, 26), 260, 100, fill=color, width=3)
        draw.arc((10, 5, 29, 24), 80, 280, fill=color, width=3)
        draw.rectangle((14, 9, 17, 23), fill=INK)
    elif form == "borrower":
        draw.ellipse((8, 5, 24, 23), fill=INK)
        draw.rectangle((10, 18, 22, 27), fill=INK)
        draw.rectangle((11, 11, 14, 14), fill=color)
        draw.rectangle((19, 9, 22, 12), fill=color)
    else:
        draw.line((16, 27, 16, 9), fill=INK, width=4)
        draw.line((16, 18, 8, 12), fill=INK, width=3)
        draw.line((16, 20, 25, 13), fill=INK, width=3)
        for box in ((5, 8, 12, 14), (21, 9, 28, 15), (12, 4, 20, 11)):
            draw.ellipse(box, fill=color, outline=INK, width=2)


def draw_artifact(draw: ImageDraw.ImageDraw, index: int) -> None:
    colors = (CYAN, AMBER, MAGENTA, ROOT_GREEN, CREAM, RUST)
    color = colors[index]
    outline_box(draw, (7, 7, 25, 25), color)
    if index == 0:
        draw.line((10, 20, 22, 10), fill=INK, width=3)
    elif index == 1:
        draw.ellipse((11, 11, 21, 21), fill=INK)
        draw.ellipse((14, 14, 18, 18), fill=CREAM)
    elif index == 2:
        draw.polygon(((16, 9), (23, 20), (9, 20)), fill=INK)
    elif index == 3:
        draw.line((16, 22, 16, 10), fill=INK, width=2)
        draw.line((16, 16, 11, 12), fill=INK, width=2)
        draw.line((16, 17, 21, 12), fill=INK, width=2)
    elif index == 4:
        draw.rectangle((11, 11, 21, 21), fill=INK)
        draw.rectangle((14, 14, 18, 18), fill=CYAN)
    else:
        draw.line((10, 11, 22, 21), fill=INK, width=3)
        draw.line((22, 11, 10, 21), fill=INK, width=3)


def make_icon_set() -> None:
    pixel_icon("tool-signal-meter", draw_signal_meter)
    pixel_icon("tool-recorder", draw_recorder)
    pixel_icon("tool-camera", draw_camera)
    pixel_icon("tool-seal", draw_seal)
    for kind, color in (
        ("signal", CYAN),
        ("audio", AMBER),
        ("visual", MAGENTA),
        ("organic", ROOT_GREEN),
        ("memory", CREAM),
        ("object", RUST),
    ):
        pixel_icon(f"evidence-{kind}", lambda d, c=color, k=kind: draw_evidence(d, c, k))
    pixel_icon("anomaly-echo", lambda d: draw_anomaly(d, CYAN, "echo"))
    pixel_icon("anomaly-borrower", lambda d: draw_anomaly(d, MAGENTA, "borrower"))
    pixel_icon("anomaly-root-signal", lambda d: draw_anomaly(d, ROOT_GREEN, "root"))
    for index in range(6):
        pixel_icon(f"artifact-{index + 1}", lambda d, i=index: draw_artifact(d, i))


def make_atlas() -> None:
    image = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)

    grounds = ("#4c5148", "#555345", "#414b48", "#615445", "#5b6048", "#3f4544", "#6a5b46", "#4b5440")
    for i, color in enumerate(grounds):
        x = i * 32
        draw.rectangle((x, 0, x + 31, 31), fill=color)
        draw.rectangle((x + 3 + i % 4, 6 + (i * 3) % 17, x + 8 + i % 4, 8 + (i * 3) % 17), fill=INK)
        draw.rectangle((x + 20, 22 - i % 5, x + 25, 24 - i % 5), fill=OLIVE)

    floors = ("#745f4a", "#675744", "#4e5758", "#5d524b", "#6b5c42", "#514b43", "#455052", "#57463e")
    for i, color in enumerate(floors):
        x = i * 32
        draw.rectangle((x, 32, x + 31, 63), fill=color)
        draw.line((x, 32, x + 31, 32), fill=INK, width=2)
        draw.line((x + 15, 34, x + 15, 63), fill="#2b292b", width=1)
        draw.line((x, 47, x + 31, 47), fill="#2b292b", width=1)

    # Wall and boundary modules.
    for i in range(8):
        x = i * 32
        material = (CREAM, RUST, SLATE, "#6f6557")[i % 4]
        draw.rectangle((x + 2, 66, x + 29, 92), fill=INK)
        draw.rectangle((x + 4, 68, x + 27, 88), fill=material)
        draw.rectangle((x + 4, 88, x + 27, 95), fill="#27282a")
        if i % 2:
            draw.line((x + 7, 70, x + 24, 85), fill=RUST, width=2)

    # Props: eight cells per row, each with a distinct readable silhouette.
    for row, names in enumerate(
        (
            ("bed", "desk", "chair", "radio", "tv", "shelf", "table", "lamp"),
            ("generator", "pump", "cabinet", "crates", "barrels", "sign", "machinery", "phone"),
            ("mirror", "photo", "cables", "tree", "pine", "bush", "weeds", "growth"),
        ),
        start=3,
    ):
        for i, name in enumerate(names):
            x, y = i * 32, row * 32
            draw.rectangle((x + 3, y + 25, x + 28, y + 28), fill="#111318")
            if name in {"bed", "desk", "table", "cabinet", "crates", "shelf"}:
                outline_box(draw, (x + 5, y + 9, x + 26, y + 24), RUST if name != "cabinet" else SLATE)
                draw.line((x + 8, y + 15, x + 23, y + 15), fill=CREAM, width=2)
            elif name in {"radio", "tv", "generator", "machinery"}:
                outline_box(draw, (x + 5, y + 8, x + 27, y + 24), DEEP)
                draw.rectangle((x + 9, y + 11, x + 22, y + 16), fill=CYAN)
                draw.rectangle((x + 9, y + 20, x + 12, y + 22), fill=AMBER)
            elif name in {"tree", "pine", "bush", "weeds", "growth"}:
                draw.rectangle((x + 14, y + 16, x + 18, y + 27), fill=RUST)
                color = ROOT_GREEN if name == "growth" else OLIVE
                draw.polygon(((x + 16, y + 4), (x + 5, y + 22), (x + 27, y + 22)), fill=INK)
                draw.polygon(((x + 16, y + 7), (x + 8, y + 20), (x + 24, y + 20)), fill=color)
            elif name == "lamp":
                draw.line((x + 16, y + 10, x + 16, y + 26), fill=INK, width=3)
                draw.ellipse((x + 10, y + 5, x + 22, y + 15), fill=AMBER, outline=INK, width=2)
            elif name == "barrels":
                draw.ellipse((x + 7, y + 8, x + 24, y + 15), fill=RUST, outline=INK, width=2)
                draw.rectangle((x + 7, y + 12, x + 24, y + 25), fill=RUST, outline=INK, width=2)
            elif name in {"mirror", "photo", "sign"}:
                outline_box(draw, (x + 8, y + 5, x + 24, y + 24), CYAN if name == "mirror" else CREAM)
            else:
                draw.line((x + 8, y + 24, x + 23, y + 8), fill=INK, width=4)
                draw.line((x + 10, y + 23, x + 23, y + 11), fill=AMBER, width=2)

    # Four character silhouettes.
    for i, coat in enumerate((AMBER, CREAM, RUST, CYAN)):
        x, y = i * 32, 192
        draw.ellipse((x + 11, y + 4, x + 21, y + 14), fill="#a9724f", outline=INK, width=2)
        draw.rectangle((x + 8, y + 13, x + 24, y + 27), fill=INK)
        draw.rectangle((x + 11, y + 14, x + 21, y + 24), fill=coat)
        draw.rectangle((x + 9, y + 27, x + 14, y + 31), fill=INK)
        draw.rectangle((x + 19, y + 27, x + 24, y + 31), fill=INK)

    # Environmental effect cells.
    effects = (CYAN, "#b8d8df", MAGENTA, ROOT_GREEN)
    for i, color in enumerate(effects, start=4):
        x, y = i * 32, 192
        draw.ellipse((x + 4, y + 4, x + 28, y + 28), outline=INK, width=3)
        draw.arc((x + 7, y + 7, x + 25, y + 25), i * 20, i * 20 + 220, fill=color, width=3)

    # Final row: compact UI glyphs.
    for i, color in enumerate((CYAN, AMBER, MAGENTA, ROOT_GREEN, CREAM, RUST, SLATE, OLIVE)):
        x, y = i * 32, 224
        draw.ellipse((x + 5, y + 5, x + 27, y + 27), fill=INK)
        draw.rectangle((x + 11, y + 11, x + 21, y + 21), fill=color)
        draw.rectangle((x + 14, y + 7, x + 18, y + 25), fill=color)

    image.save(ASSET_ROOT / "placeholder_atlas.png")


def make_pwa_icons() -> None:
    for size in (144, 180, 512):
        image = Image.new("RGB", (size, size), "#11151b")
        draw = ImageDraw.Draw(image)
        scale = size / 64
        def p(box):
            return tuple(round(v * scale) for v in box)
        draw.rounded_rectangle(p((5, 5, 59, 59)), radius=round(8 * scale), fill="#1e282d", outline="#5fd6ca", width=max(2, round(2 * scale)))
        draw.line(p((32, 49, 32, 17)), fill=CREAM, width=max(2, round(3 * scale)))
        draw.line(p((19, 49, 45, 49)), fill=CREAM, width=max(2, round(3 * scale)))
        draw.arc(p((14, 11, 50, 45)), 205, 335, fill=CYAN, width=max(2, round(3 * scale)))
        draw.arc(p((20, 17, 44, 41)), 205, 335, fill=AMBER, width=max(2, round(3 * scale)))
        draw.ellipse(p((28, 25, 36, 33)), fill=MAGENTA)
        image.save(PWA_ROOT / f"icon-{size}.png")


if __name__ == "__main__":
    ensure_dirs()
    make_icon_set()
    make_atlas()
    make_pwa_icons()
    print(f"Generated placeholder art in {ASSET_ROOT}")
