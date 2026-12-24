# Brand asset architecture

## Levels

| Level | For | Holds |
|---|---|---|
| **Kit** | a finished logo | the guide, hand-made `svg/`, any PNG and PDF exports |
| **System** | an identity that evolves | the same, plus tokens, config, `source/`, `scripts/`, and generated outputs |

Both use the same paths, so links survive a move from Kit to System. Before that move, copy the hand-made SVGs to `source/`, in the same directories: from then on the generator owns `svg/`, and its first build overwrites them. Until that build, `source/` holds the masters and `svg/` stays as it is. README-only images, such as a pixel banner or a demo GIF, stay in `.github/assets/`.

## Tree

```text
assets/brand/
  README.md              brand guide
  brand.tokens.json      System: design tokens, DTCG 2025.10 format
  brand.config.json      System: the generator's contract
  .gitignore             System: the generator's staging directories only
  source/                editable masters
  scripts/               System: the project's own generator
  svg/
    mark/                mark-<rendition>.svg               symbol only
    wordmark/            wordmark-<rendition>.svg           name only
    lockup/              lockup-horizontal-<rendition>.svg  mark beside the name (primary)
                         lockup-stacked-<rendition>.svg     mark above the name
    icon/                app-icon-light.svg, app-icon-dark.svg, favicon.svg
    banner/              banner-light.svg, banner-dark.svg  README header
    social/              social-preview-light.svg, social-preview-dark.svg
  png/                   the svg/ tree rasterized, plus in icon/: favicon.ico,
                         apple-touch-icon-180.png, icon-192.png, icon-512.png,
                         icon-maskable-512.png
  pdf/                   one vector page per exported SVG
  ascii/                 System, optional: banner.txt, banner.ansi
  palette/               System, optional: palette.json, brand.css, <name>.mplstyle, README.md
  fonts/                 only a font that must ship, with its license
```

Add a directory only when it has a file. Extras such as `svg/glyph/`, `print/`, or `slides/` go beside these when the project uses them.

## Names

`[<prefix>-]<element>[-<layout>]-<rendition>[-<px>].<ext>`, lowercase, joined by `-`. `<px>` is the width of a raster export; SVGs and native-size exports have none. The prefix is empty inside a product repository, where the path says whose logo it is, and the project slug where files travel alone, as in a brand repository or press kit. Web icons keep the names browsers expect.

Renditions name the **background**, not the artwork's tone; the guide says so, because it is often read the other way:

* `light`, `dark`: full color, for light and dark backgrounds.
* `black`, `white`: one color, for print, engraving, and knock-outs. No strokes, clip paths, or masks, which break cutting and embroidery software.
* `mono`: `currentColor`, for inline HTML only. In an `<img>`, and so in a README, it renders black.
* `adaptive`: switches by itself with `prefers-color-scheme`. `favicon.svg` is one, without the suffix.

`mono` and `adaptive` take their colors from CSS, so they are SVG only; `favicon.ico` is the exception.

## Artwork

* SVG is the master, with text converted to outlines: an SVG in an `<img>`, as on GitHub, cannot load fonts. No rasters, filters, scripts, or external references.
* A `viewBox`, and a `<title>` with the project's name.
* Contrast of 3:1 for the mark against its backgrounds, and 4.5:1 for small text in a lockup.
* Clear space and minimum sizes are written in the guide and the tokens.

| Output | Size |
|---|---|
| `favicon.ico` | 32 px, optionally also 16; from `favicon.svg` in its light colors |
| `apple-touch-icon-180.png`, `icon-192.png`, `icon-512.png` | from `app-icon-light.svg`, opaque to the edges |
| `icon-maskable-512.png` | the same, with the mark inside the central 409 px circle |
| `social-preview-*.png` | 1280 x 640, under 1 MB; GitHub needs a manual upload |
| mark PNGs | 32 to 1024 |
| lockup and wordmark PNGs | 1200 and 2400 wide |

## Config

* `meta`: `name` (slug), `display_name`, `wordmark` (as drawn), `tagline`, `file_prefix`.
* `level`: `"system"`.
* `elements`: each element, with its layout, mapped to the renditions to produce.
* `export.png`: each `svg/` directory mapped to widths; `"native"` keeps the SVG's size, an empty list exports none. The widths of `svg/icon` are for the app icons; the web icons have the fixed names and sizes above, and are built unless that list is empty.
* `export.pdf`: each `svg/` directory mapped to `"vector"` or `"skip"`.
* `export.ico`: each `.ico` file mapped to its layer sizes.
* `export.copies`: an output mapped to a path outside the tree that receives a copy on each build.

## Generator contract

The project writes its generator in its own language. It:

1. reads the tokens, the config, and `source/`, and writes what the config lists. Shapes come from `source/` and colors from the tokens, so that a changed token recolors every output; the guide says how a master names its token;
2. renders into `assets/brand/.build-<id>/` and replaces the outputs only when every step succeeded. It removes a stale file only when the name is one it writes itself, because any other file may be hand-made;
3. gives byte-identical output for unchanged input, without timestamps or random ids, so that commits show real changes only (cairo, and so `rsvg-convert`, dates its PDFs unless `SOURCE_DATE_EPOCH` is set);
4. fails on a missing element or rendition, low contrast, a PDF with a raster or a second page, or an `svg/` directory without an export rule;
5. runs with one command, documented in the guide and in `AGENTS.md`.

Outputs are never edited by hand, and are committed together with the change that produced them.
