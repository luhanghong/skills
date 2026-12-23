# Artwork: briefs, prompts, and exports

Loaded from `repo-brand/SKILL.md` at step 5, and from `repo-docs` when a README header needs a logo that does not exist yet. This skill never draws final artwork; it hands the user a brief or a prompt and files the result.

## Which element to make first

Make the **mark** first: every other element is built from it. Image generators draw symbols well and lettering badly, so generate the mark, then set the name in a real typeface in a vector editor and convert it to outlines for the wordmark and lockups. A pure wordmark identity (no symbol) skips the mark and starts from the typeface.

## Prompt: mark (no text)

Fill every `<...>`, then give it to the user for the image generator of their choice:

```text
A minimal, modern logo mark for "<project name>", <one-line purpose>.
Concept: <one concrete visual idea tied to the purpose, for example a folded
map for a navigation tool>. Style: <flat vector | geometric | pixel art>,
simple bold silhouette, at most <2 or 3> colors from this palette: <hex list>.
Square 1:1 canvas, 1024x1024, centered with generous padding, transparent
background. Must stay recognizable at 16x16 and read well on both white and
near-black backgrounds. No text, no letters, no watermark, no photo realism,
no gradients that turn muddy at small sizes, no drop shadow.
```

## Prompt: banner or hero image (name included)

Only when the user wants an illustrated header rather than a lockup; tell them generated lettering often needs fixing by hand.

```text
A wide banner for the README of "<project name>", <one-line purpose>.
Show the exact text "<NAME AS DRAWN>" once, large and legible, in a clean
geometric sans serif, beside or over <visual idea>. Aspect 2:1 (1280x640),
<palette hex list>, flat vector style, plain background that works on
<light | dark> pages, no other words, no watermark.
```

## Designer brief

For a commissioned identity, give the designer `references/architecture.md` (elements, renditions, naming, sizes) plus: the project's purpose and audience, three words for the intended character, colors to use or avoid, where the logo will appear (README, app icon, robot body, paper figures, print), and the deliverables: master SVGs with outlined text for every element and rendition, and the source file.

## Filing the result

* Vector files go to `svg/<element>/` under the names in `references/architecture.md`; a raster-only result (most generators) goes to `source/` as the reference image, and the SVG is traced or redrawn from it (Inkscape Trace Bitmap, or by hand). Never ship a traced raster with thousands of nodes as the master: simplify it first.
* Check each SVG: `grep -cE '<(image|script|foreignObject)|xlink:href="http' <file>` prints `0`, and `grep -c '<text' <file>` prints `0` (text must be outlined).

## Exports without a generator (Kit level)

Detect a tool with `command -v rsvg-convert inkscape magick`. On Windows, `convert` is the system disk utility, never ImageMagick; use `magick`.

| Output | rsvg-convert (librsvg) | Inkscape 1.x |
|---|---|---|
| PNG at a width (the `<px>` in its name) | `rsvg-convert --width=1200 --output=out-1200.png in.svg` | `inkscape --export-type=png --export-width=1200 --export-filename=out-1200.png in.svg` |
| PDF | `rsvg-convert --format=pdf --output=out.pdf in.svg` | `inkscape --export-type=pdf --export-filename=out.pdf in.svg` |

`favicon.ico` from two PNGs: `magick favicon-32.png favicon-16.png favicon.ico`. A maskable icon puts the mark inside the central 409 px circle of a 512 px tile filled with the background color.

Run an export only when the user asks for it and the tool is installed; otherwise render the commands. Exports overwrite files of the same name, so render the list of files they write first.
