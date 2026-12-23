# /// script
# requires-python = ">=3.10"
# dependencies = ["fonttools==4.69.1", "resvg-py==0.5.0"]
# ///
"""Rebuild the brand files from their tracked inputs.

Usage, from the repository root (uv or pipx installs the pinned packages):
  uv run assets/brand/scripts/build.py            rebuild svg/ and png/
  uv run assets/brand/scripts/build.py --check    write nothing; compare

Inputs:  brand.tokens.json (colors), brand.config.json (name, renditions,
         export sizes), source/mark.json (geometry), fonts/ (letter shapes).
Outputs: every file under svg/ and png/. Unchanged inputs give identical
         bytes. Nothing is written unless every step succeeds.
Exit status: 0 done or up to date, 1 failure or --check difference,
2 usage error.
"""
import json
import sys
from pathlib import Path

import resvg_py
from fontTools.pens.boundsPen import BoundsPen
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont

BRAND = Path(__file__).resolve().parent.parent
WORDMARK_FONT = "AlegreyaSans-ExtraBold.ttf"
TAGLINE_FONT = "AlegreyaSans-Medium.ttf"


def load(name):
    return json.loads((BRAND / name).read_text(encoding="utf-8"))


TOKENS, CONFIG, MARK = load("brand.tokens.json"), load("brand.config.json"), load("source/mark.json")
GRID = MARK["grid"]
HALF = [tuple(p) for p in MARK["seam"]]
SEAM = HALF + [(GRID - x, GRID - y) for x, y in reversed(HALF)]


def color(path):
    group, name = path.split(".")
    return TOKENS["color"][group][name]["$value"]["hex"]


def luminance(value):
    channels = [int(value[i:i + 2], 16) / 255 for i in (1, 3, 5)]
    r, g, b = (c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in channels)
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def check_colors():
    """Stop when a token's hex and components differ or contrast is too low."""
    for group in ("neutral", "primary", "accent"):
        for name, token in TOKENS["color"][group].items():
            value = token["$value"]
            if [round(c * 255) for c in value["components"]] != list(bytes.fromhex(value["hex"][1:])):
                sys.exit(f"color.{group}.{name}: hex and components differ")
    for front, back, least in (
        ("primary.light", "neutral.paper", 3), ("accent.light", "neutral.paper", 3),
        ("primary.dark", "neutral.night", 3), ("accent.dark", "neutral.night", 3),
        ("primary.light", "accent.light", 3),   # the two pieces of the mark
        ("primary.dark", "primary.light", 4.5),  # link preview text
    ):
        a, b = sorted((luminance(color(front)), luminance(color(back))), reverse=True)
        ratio = (a + 0.05) / (b + 0.05)
        if ratio < least:
            sys.exit(f"contrast {front} on {back} is {ratio:.2f}, needs {least}")


def num(value):
    return f"{value:.2f}".rstrip("0").rstrip(".")


def points(path):
    return " ".join(f"{num(x)},{num(y)}" for x, y in path)


def shifted_seam(distance):
    """The seam moved sideways (positive: toward the first piece), mitered."""
    path = [(HALF[0][0], -GRID)] + SEAM[1:-1] + [(SEAM[-1][0], 2 * GRID)]
    lines = []
    for (x0, y0), (x1, y1) in zip(path, path[1:]):
        dx, dy = x1 - x0, y1 - y0
        length = (dx * dx + dy * dy) ** 0.5
        lines.append((x0 - distance * dy / length, y0 + distance * dx / length, dx, dy))
    corners = []
    for (x0, y0, dx, dy), (u0, v0, du, dv) in zip(lines, lines[1:]):
        cross = dx * dv - dy * du
        if abs(cross) < 1e-9:
            continue
        t = ((u0 - x0) * dv - (v0 - y0) * du) / cross
        corners.append((x0 + t * dx, y0 + t * dy))
    return [(corners[0][0], 0)] + corners + [(corners[-1][0], GRID)]


def polygon(fill, path):
    return f'<polygon fill="{fill}" points="{points(path)}"/>'


def first_piece(seam):
    return [(0, 0)] + seam + [(0, GRID)]


def second_piece(seam):
    return [(GRID, 0)] + seam + [(GRID, GRID)]


def ink(rendition):
    return {"black": "#000000", "white": "#ffffff"}.get(rendition) or color(f"primary.{rendition}")


def mark(rendition):
    fill = ink(rendition)
    if rendition in ("black", "white"):
        half = MARK["gap"] / 2
        return [polygon(fill, first_piece(shifted_seam(half))),
                polygon(fill, second_piece(shifted_seam(-half)))]
    # The second piece runs slightly under the first, so no background shows
    # through the seam where both edges are antialiased.
    return [polygon(color(f"accent.{rendition}"), second_piece(shifted_seam(0.6))),
            polygon(fill, first_piece(SEAM))]


def text(string, font_name, x, baseline, *, size=None, l_height=None, tracking=0):
    """Outline a string with its ink starting at x; return (path, ink end)."""
    font = TTFont(BRAND / "fonts" / font_name)
    glyphs, names = font.getGlyphSet(), font.getBestCmap()

    def bounds(char):
        pen = BoundsPen(glyphs)
        glyphs[names[ord(char)]].draw(pen)
        return pen.bounds

    scale = l_height / bounds("l")[3] if l_height else size / font["head"].unitsPerEm
    x -= bounds(string[0])[0] * scale
    pen = SVGPathPen(glyphs, ntos=num)
    for char in string:
        glyph = glyphs[names[ord(char)]]
        glyph.draw(TransformPen(pen, (scale, 0, 0, -scale, x, baseline)))
        end = x + bounds(char)[2] * scale if bounds(char) else x
        x += glyph.width * scale + tracking
    return pen.getCommands(), end


def svg(view_box, shapes):
    title = CONFIG["meta"]["display_name"]
    return "\n".join([f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{view_box}" role="img">',
                      f"<title>{title}</title>", *shapes, "</svg>", ""])


def draw_mark(rendition):
    return svg(f"0 0 {GRID} {GRID}", mark(rendition))


def draw_lockup(rendition):
    path, end = text(CONFIG["meta"]["wordmark"], WORDMARK_FONT, GRID + 28, GRID, l_height=GRID, tracking=1)
    return svg(f"0 -4 {num(end)} {GRID + 8}", mark(rendition) + [f'<path fill="{ink(rendition)}" d="{path}"/>'])


def draw_social(rendition):
    """The joint cropped large at the right, the name and tagline at the left."""
    if rendition != "light":
        sys.exit(f"social-preview: no drawing for rendition {rendition}")
    width, height = 1280, 640
    scale = height / GRID
    left = width - height + 40
    seam = [(left + scale * x, scale * y) for x, y in SEAM]
    name, _ = text(CONFIG["meta"]["wordmark"], WORDMARK_FONT, 80, 352, l_height=170, tracking=2)
    lines = [text(line, TAGLINE_FONT, 84, 428 + 44 * i, size=36)[0]
             for i, line in enumerate(CONFIG["meta"]["tagline"])]
    paper = color("primary.dark")
    return svg(f"0 0 {width} {height}", [
        f'<rect width="{width}" height="{height}" fill="{color("accent.light")}"/>',
        polygon(color("primary.light"), [(0, 0)] + seam + [(0, height)]),
        f'<path fill="{paper}" d="{name}"/>',
        f'<path fill="{paper}" d="{"".join(lines)}"/>',
    ])


DRAW = {"mark": ("mark", draw_mark), "lockup-horizontal": ("lockup", draw_lockup),
        "social-preview": ("social", draw_social)}


def build():
    """Return every output as {path relative to the brand directory: bytes}."""
    check_colors()
    outputs = {}
    for element, renditions in CONFIG["elements"].items():
        if element not in DRAW:
            sys.exit(f"brand.config.json: no drawing for element {element}")
        directory, draw = DRAW[element]
        sizes = CONFIG["export"]["png"].get(f"svg/{directory}")
        if sizes is None:
            sys.exit(f"brand.config.json: no export.png entry for svg/{directory}")
        for rendition in renditions:
            image, name = draw(rendition), f"{element}-{rendition}"
            outputs[f"svg/{directory}/{name}.svg"] = image.encode("ascii")
            for size in sizes:
                native = size == "native"
                png = resvg_py.svg_to_bytes(svg_string=image, width=None if native else size, skip_system_fonts=True)
                suffix = "" if native else f"-{size}"
                outputs[f"png/{directory}/{name}{suffix}.png"] = bytes(png)
    return outputs


def main(args):
    if args not in ([], ["--check"]):
        print("usage: build.py [--check]", file=sys.stderr)
        return 2
    outputs = build()
    present = {p.relative_to(BRAND).as_posix() for d in ("svg", "png") for p in (BRAND / d).rglob("*") if p.is_file()}
    changed = sorted(n for n, data in outputs.items() if n not in present or (BRAND / n).read_bytes() != data)
    extra = sorted(present - outputs.keys())
    if not args:
        for name in changed:
            (BRAND / name).parent.mkdir(parents=True, exist_ok=True)
            (BRAND / name).write_bytes(outputs[name])
            print(f"wrote {name}")
    else:
        for name in changed:
            print(f"out of date: {name}")
    for name in extra:
        print(f"not produced by the build, remove it or add it to the config: {name}")
    if extra or (args and changed):
        return 1
    print(f"{len(outputs)} files up to date")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
