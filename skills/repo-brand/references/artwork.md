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

* Vector files go to `svg/<element>/`. A raster-only result goes to `source/`, and the SVG is redrawn or traced from it and simplified.
* A master SVG has no `<text>`, `<image>`, `<script>`, `<foreignObject>`, or external link.

## Exports at Kit level

Only on request, with an installed tool, after listing the files that would be overwritten. `rsvg-convert` and Inkscape both write PNG and PDF; `magick favicon-32.png favicon-16.png favicon.ico` builds the icon. On Windows, `convert` is a disk utility, not ImageMagick.
