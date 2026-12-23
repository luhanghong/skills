# skills brand identity

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="svg/lockup/lockup-horizontal-dark.svg">
  <img alt="skills" src="svg/lockup/lockup-horizontal-light.svg" height="72">
</picture>

The identity of the skills repository: a mark, the name, and two flat colors.

## Idea

The mark is a dovetail joint, the woodworker's proof of skill: two pieces cut
to hold each other without glue. It stands for skills that fit into any agent
tool as they are. The seam between the pieces draws an S, which shows most
clearly in the one-color versions.

## Elements

| Path | Contents |
| --- | --- |
| `svg/mark/` | The mark alone, no text |
| `svg/lockup/` | The mark beside the name |
| `svg/social/` | 1280 x 640 link preview |
| `png/` | Rasters of the mark (512 px) and the link preview |
| `fonts/` | The typefaces the build outlines, with their license |

`light` is for light backgrounds and `dark` for dark ones; `black` and
`white` are single color, for one-color print, engraving, and stamps.

## Usage

- **Lockup first**: use the mark alone where the lockup would be under 20 px
  tall, and for avatars.
- **Clear space**: keep a quarter of the mark's height free on every side.
- **Minimum size**: mark 16 px; lockup 20 px tall.
- **Do not** add gradients, shadows, outlines, or rounded corners, open a gap
  in the two-color mark, or stretch, rotate, recolor, or mirror it (mirrored,
  the seam no longer draws an S).

## Color

| Token | Light background | Dark background |
| --- | --- | --- |
| pine (first piece, name) | `#17403a` | `#e4ece4` |
| ochre (second piece) | `#c27c0e` | `#d98f1f` |

Every color keeps at least 3:1 contrast against its background (`#ffffff` or
`#0d1117`). Ochre is for shapes, not for small text.

## Typography

The name is set in Alegreya Sans ExtraBold, whose stems widen toward their
ends as the dovetail does; the link preview's tagline is in Alegreya Sans
Medium. The typeface is by Juan Pablo del Peral (Huerta Tipografica), under
the SIL Open Font License 1.1 (`fonts/OFL.txt`). All text is outlined, so no
font is needed to show the artwork.

## Construction

The mark sits on a 96 x 96 grid and is point-symmetric about its center:
`source/mark.json` holds the upper half of the seam, and the lower half is the
same path turned 180 degrees. The one-color versions open the seam by the
`gap` given there. In the lockup, the letter l is as tall as the mark and
shares its baseline.

## Applying the identity

- **README header**: `svg/lockup/lockup-horizontal-light.svg` and `-dark.svg`.
- **GitHub social preview**: upload `png/social/social-preview-light.png`
  under Settings, General, Social preview; GitHub does not read it from the
  repository.

## Rebuild

```sh
uv run assets/brand/scripts/build.py
```

Every file under `svg/` and `png/` is generated; change an input and rebuild,
never edit an output by hand. Commit the inputs and the rebuilt outputs
together. With `--check` the command writes nothing and fails when an output
does not match its inputs; CI runs it.

| To change | Edit |
| --- | --- |
| Colors | `brand.tokens.json` (`hex` and `components` together) |
| Name, tagline, renditions, PNG sizes | `brand.config.json` |
| Shape of the joint, width of the open seam | `source/mark.json` |
| Typeface | `fonts/`, and the font names in `scripts/build.py` |
| Layout of the lockup and link preview | `scripts/build.py` |

The build needs [uv](https://docs.astral.sh/uv/); `pipx run` with the same
path works too. The script pins its two libraries, and the fonts are in the
repository, so the same inputs give the same files. It stops when a color pair
falls below its contrast minimum.
