# Artwork

Start with the mark, since the other elements build on it. Image generators draw symbols well and lettering badly, so generate the mark, then set the name in a real typeface and convert it to outlines. A generated or traced image is a draft, not a master.

## Prompt for a mark

```text
A minimal, modern logo mark for "<project name>", <one-line purpose>.
Concept: <one concrete visual idea tied to the purpose>. Style: <flat vector |
geometric | pixel art>, simple bold silhouette, at most <2 or 3> colors from
this palette: <hex list>. Square 1:1 canvas, 1024x1024, centered with generous
padding, transparent background. Recognizable at 16x16, and readable on both
white and near-black backgrounds. No text, no letters, no watermark, no
photo realism, no drop shadow.
```

## Prompt for an illustrated banner

Only when the user prefers it to a lockup. Warn that the lettering often needs fixing by hand.

```text
A wide banner for the README of "<project name>", <one-line purpose>.
Show the exact text "<NAME AS DRAWN>" once, large and legible, in a clean
geometric sans serif, beside or over <visual idea>. Aspect 2:1 (1280x640),
<palette hex list>, flat vector style, plain background that works on
<light | dark> pages, no other words, no watermark.
```

## Brief for a designer

`references/architecture.md`, plus the purpose and audience, three words for the character, colors to use or avoid, where the logo will appear, and the deliverables: SVG masters with outlined text for every element and rendition, and the source file.

## Filing

* Look at the artwork: it shows the right name, and it is not blank or cropped.
* An SVG goes to `svg/<element>/` when it has a `viewBox` and a `<title>`, and no `<text>`, `<image>`, `<script>`, `<foreignObject>`, or external link.
* Anything else, a raster-only result included, goes to `source/` until it is fixed, redrawn, or traced. Tell the user what it lacks. A blank or wrong file stays where it is.

## Exports at Kit level

Only on request. Sizes are in `references/architecture.md` (Artwork) and in `export.png` of `assets/brand.config.json`. Export only from an SVG that exists, and do not compose a missing one. Write the files that do not exist, and ask before replacing one that does, because an export may have been retouched by hand.

Any tool at hand will do. `rsvg-convert` and Inkscape both write PNG and PDF. For `favicon.ico`, render 32 and 16 px and pack them with `magick favicon-32.png favicon-16.png favicon.ico` or an image library such as Pillow. On Windows, `convert` is a disk utility, not ImageMagick. When there is no tool, say which one is missing instead of installing it.
