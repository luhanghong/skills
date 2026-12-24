# <Project Name> brand identity

<!-- Show the lockup, or the mark while there is no lockup; delete this block while there is neither. -->
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="svg/lockup/lockup-horizontal-dark.svg">
  <img alt="<Project Name>" src="svg/lockup/lockup-horizontal-light.svg" height="72">
</picture>

<One sentence: what this identity is for.>

<!-- System level only; delete this paragraph for a hand-made kit. -->
Every file under `svg/`, `png/`, `pdf/`, `ascii/`, and `palette/` is
generated from `brand.tokens.json` and `brand.config.json` by
`scripts/<generator>`; change the tokens and rebuild, never edit an output by
hand.

## Idea

<What the mark shows and why: two or three sentences a newcomer can repeat.>

## Elements

<!-- Keep only the rows of files that exist, here and under Applying the identity. -->

| Path | Contents |
| --- | --- |
| `svg/mark/` | The mark alone, no text |
| `svg/wordmark/` | The name alone, outlined to paths |
| `svg/lockup/` | Mark plus name: `horizontal` (primary) and `stacked` (square spaces) |
| `svg/icon/` | App icons on a tile (`light`, `dark`) and the adaptive `favicon.svg` |
| `svg/banner/` | README header, `light` and `dark` |
| `svg/social/` | 1280 x 640 link preview, `light` and `dark` |
| `png/` | Rasters of the SVGs, width in pixels appended (`-512.png`); `png/icon/` holds `favicon.ico`, `apple-touch-icon-180.png`, and the web app icons |
| `pdf/` | One-page vector PDFs for print, LaTeX, and slides |
| `palette/` | `brand.css`, `palette.json`, figure styles, and the contrast table |

Renditions: `light` is for light backgrounds and `dark` for dark ones; `black`
and `white` are single color, for one-color print, engraving, and stamps;
`mono` uses `currentColor` and is for inline HTML only.

## Usage

- **Primary lockup**: horizontal. Use the stacked lockup only where the space
  is close to square, and the mark alone below the lockup minimum size.
- **Clear space**: keep <clear space, for example a quarter of the mark
  height> free on every side.
- **Minimum size**: mark <16> px; horizontal lockup <20> px tall; stacked
  lockup <32> px tall.
- **Color**: <which color carries the identity, and where the accent may
  appear>.
- **Do not** stretch, rotate, recolor, outline, add effects to, or rebuild
  the mark or the name in another typeface, and do not place the color
  renditions on backgrounds with less contrast than stated under Color.

## Color

| Token | Light background | Dark background |
| --- | --- | --- |
| primary | `<#hex>` | `<#hex>` |
| accent | `<#hex>` | `<#hex>` |
| ink / night | `<#hex>` | `<#hex>` |

Graphical parts of the mark keep at least 3:1 contrast against every
background they are drawn on, and text in a lockup at least 4.5:1.

## Typography

<Wordmark typeface and weight, its license, and the typeface for running
text. The artwork is outlined, so no font file is needed to show it.>

## Applying the identity

- **README header**: `svg/banner/` or `svg/lockup/lockup-horizontal-*`.
- **GitHub social preview**: upload `png/social/social-preview-light.png`
  under Settings, General, Social preview; GitHub does not read it from the
  repository.
- **Avatar**: `png/icon/app-icon-light-512.png`.
- **Web**: `svg/icon/favicon.svg`, `png/icon/favicon.ico` (`sizes="32x32"`),
  `png/icon/apple-touch-icon-180.png`, and the 192 and 512 manifest icons.
- **Print, papers, slides**: `pdf/`; `black` or `white` for one-color print.
- **From anywhere**: every file in this directory is committed, so it can be
  linked or downloaded straight from GitHub through its raw URL; pin the
  link to a release tag or commit when it must not change.

## Rebuild

<!-- System level only; delete this section for a hand-made kit. -->

```sh
<one command that rebuilds every output>
```

Artwork in `source/` names its color tokens as <notation>. Requires <runtime
and tools>. Every output is committed, so nobody needs the build to use the
identity; commit rebuilt outputs together with the token, config, or source
change that produced them.

## License

<The terms for using the marks, when they differ from the repository
license: for example, "The marks are trademarks of <holder> and may not be
used to imply endorsement without permission.">
