# Brand asset architecture

## Contents

* Levels
* Tree
* Vocabulary
* Naming
* Config
* Artwork rules
* Sizes
* What is committed
* Generator contract (System)
* Where the brand is applied

Loaded from `repo-brand/SKILL.md` at steps 1 to 6. This is the layout, vocabulary, and naming every brand tree written by this skill follows. It merges what two tracked brand systems converged on (a product repository with its identity under `assets/brand/`, and a dedicated brand repository with `assets/logo/` and `assets/favicon/`) with the CNCF artwork convention (`projects/<p>/<layout>/<variant>/<p>-<layout>-<variant>.svg`) and the favicon and social preview guidance of browsers and GitHub.

## Levels

One layout serves every level, so moving up adds files and never moves them.

| Level | For | Holds |
|---|---|---|
| **Kit** | A project with a finished logo and no need to regenerate it | The guide, hand-made `svg/` files, and any hand-made PNG exports (all committed; no `.gitignore`) |
| **System** | A product, lab, or organization whose identity evolves; several renditions must stay consistent | Everything in Kit, plus `brand.tokens.json`, `brand.config.json`, `.gitignore` (staging only), `source/`, `scripts/`, and generated outputs (every rendition and size, `pdf/`, `ascii/`, `palette/`), all committed |

README-only images (a pixel banner, screenshots, demo GIFs) are not brand assets: they stay in `.github/assets/`, owned by `repo-docs`.

## Tree

```text
assets/brand/
  README.md              brand guide: idea, elements, usage rules, color, type, applying, rebuild
  brand.tokens.json      System: design tokens in the DTCG 2025.10 format (color, dimension, typography)
  brand.config.json      System: meta, element list, renditions, export sizes, copies; the generator's contract
  .gitignore             System: the generator's staging directories only
  source/                editable masters: master SVGs, design-tool files, outlined-font notes
  scripts/               System: the project's generator (any language), never hand-run edits on outputs
  svg/
    mark/                mark-<rendition>.svg               symbol only, no text
    wordmark/            wordmark-<rendition>.svg           the name only, outlined to paths
    lockup/              lockup-horizontal-<rendition>.svg  mark beside the name (primary)
                         lockup-stacked-<rendition>.svg     mark above the name (square spaces)
    icon/                app-icon-light.svg, app-icon-dark.svg  mark on a tile, for app and avatar use
                         favicon.svg                        adaptive (prefers-color-scheme inside the SVG)
    banner/              banner-light.svg, banner-dark.svg  README header at README width
    social/              social-preview-light.svg, social-preview-dark.svg  1280 x 640
  png/                   the svg/ tree rasterized; file name + -<px> (see Naming)
    icon/                app-icon-<rendition>-<px>.png, favicon.ico, apple-touch-icon-180.png,
                         icon-192.png, icon-512.png, icon-maskable-512.png
    social/              social-preview-light.png, social-preview-dark.png  1280 x 640, under 1 MB
  pdf/                   System: one-page vector PDF per SVG, for print, LaTeX, and slides
  ascii/                 System, optional: banner.txt, banner.ansi for CLI tools and boot screens
  palette/               System: palette.json (resolved), brand.css (custom properties, light and dark),
                         <name>.mplstyle (figure color cycle), README.md (swatches and contrast table)
  fonts/                 only when a font file must ship, with its license (for example OFL.txt)
  previews/              optional: guide images (clear space, minimum size, misuse)
```

Domain extras go beside these, each with the same rendition grammar: `svg/glyph/` (sub-brand or module icons, with `glyph/color/` variants), `svg/sticker/`, `print/` (business cards, posters), `slides/` (deck templates), `video/` (intros). Add one only when the project uses it.

## Vocabulary

Elements, named as their files begin: **mark** (symbol, no text), **wordmark** (name only), **lockup** (mark plus name, layout `horizontal` or `stacked`), **app-icon** (mark on a tile, for app and avatar use), **favicon** (browser tab icon), **banner** (README header artwork), **social-preview** (link preview card). Directories group them: `svg/icon/` holds `app-icon` and `favicon`, and `svg/social/` holds `social-preview`; every other element has a directory of its own name.

Renditions, by the background they are made for:

| Rendition | Meaning | CNCF equivalent |
|---|---|---|
| `light` | full color, for light backgrounds | `color` |
| `dark` | full color, for dark backgrounds | `white-text` |
| `black` | one color, black: one-color print, engraving, stamps | `black` |
| `white` | one color, white: knock-out on dark or photographic backgrounds | `white` |
| `mono` | `currentColor`: inherits text color when inlined in HTML; inside `<img>` it renders black, so never use it in a README | none |
| `adaptive` | one file that switches between its light and dark colors with a `prefers-color-scheme` style block inside the SVG; used only by the favicon | none |

`light` and `dark` name the background, not the artwork's own tone; the guide states this once, because the opposite reading is common.

## Naming

`[<prefix>-]<element>[-<layout>]-<rendition>[-<px>].<ext>`: lowercase ASCII, words joined by `-`, no spaces. `<prefix>` is the project slug, set in `brand.config.json` (`meta.file_prefix`): leave it empty inside a product repository, where the path already says whose logo it is; set it in a dedicated brand repository or a press kit, where files travel alone (CNCF: `kubernetes-horizontal-color.svg`). `<px>` is a raster export's width in pixels, which for square artwork (marks, app icons) is also its edge length; SVG masters and exports at the SVG's own size (`native` in the config) carry no `<px>`.

The web-platform icons keep the names browsers and web app manifests expect and stand outside the grammar: `favicon.svg` (the `adaptive` favicon), `favicon.ico`, `apple-touch-icon-180.png`, `icon-192.png`, `icon-512.png`, and `icon-maskable-512.png`.

## Config

`brand.config.json` (System only) is the generator's contract; tokens hold design values, the config holds build settings:

* `meta`: `name` (the project slug), `display_name`, `wordmark` (the name exactly as drawn), `tagline`, and `file_prefix` (the Naming `<prefix>`; empty for none).
* `level`: always `"system"`, since a kit has no config.
* `elements`: each element, with its layout when it has one (`lockup-horizontal`), mapped to the renditions the generator must produce. A missing configured file fails the build.
* `export.png`: each `svg/` directory mapped to the widths, in pixels, every SVG in it except `favicon.svg` is rasterized to (`<name>-<px>.png` in the matching `png/` directory). `"native"` renders at the SVG's own size and adds no `<px>`; an empty list exports no PNG. The other web-platform icons are fixed outputs (Sizes) and need no entry.
* `export.pdf`: each `svg/` directory mapped to `"vector"` (one single-page vector PDF per SVG, in the matching `pdf/` directory) or `"skip"` (none).
* `export.ico`: each `.ico` file in `png/icon/` mapped to the square layer sizes it holds.
* `export.copies`: an output path inside `assets/brand/` mapped to a path relative to the repository root that receives a copy on every build, for files that must live elsewhere (for example `{"svg/banner/banner-light.svg": "docs/banner-light.svg"}`); `{}` for none.

## Artwork rules

* SVG is the master format. Text is converted to outlines (paths), because an SVG shown through `<img>`, as GitHub does, cannot load web fonts and falls back to whatever font the viewer has.
* Plain filled shapes only: no embedded rasters, no filters, no external references, no scripts. Strokes, clip paths, and masks are acceptable on screen but break laser cutting and embroidery software, so the `black` and `white` renditions avoid them.
* A `viewBox` with no fixed `width` and `height`, or with both matching the artwork, and a `<title>` naming the project for screen readers.
* Clear space and minimum sizes live in the guide and in `brand.tokens.json` (`dimension` tokens), never only in a designer's head.
* Color pairs meet WCAG 2.x contrast where the mark carries meaning: 3:1 for graphical objects against every background they are drawn on, 4.5:1 for small text in a lockup. Logotypes are exempt from the WCAG text rule, so this is good practice, not a legal requirement.

## Sizes

| Output | Size | Why |
|---|---|---|
| `favicon.ico` | 32 x 32, optionally a 16 x 16 layer | legacy browsers; link it with `sizes="32x32"` |
| `favicon.svg` | square vector | modern browsers; a `prefers-color-scheme` style block switches it for dark mode |
| `apple-touch-icon-180.png` | 180 x 180 | iOS home screen |
| `icon-192.png`, `icon-512.png`, `icon-maskable-512.png` | 192, 512, 512 | web app manifest; the maskable variant keeps the mark inside the central 409 px circle |
| `social-preview-*.png` | 1280 x 640, under 1 MB | GitHub's best-display size (minimum 640 x 320; PNG, JPG, or GIF) |
| mark PNGs | 32 to 1024 (2048 for print) | avatars, slides, documents |
| lockup and wordmark PNGs | 1200 and 2400 wide | documents that cannot take SVG |

## What is committed

Every file in the tree is committed at both levels, generated outputs included, so anyone can take any rendition and size from GitHub (a raw file URL, the file view, or the source archive) without running a build. The System `.gitignore` (`assets/gitignore` in this skill) ignores only the generator's `.build-*/` staging directories.

* Commit rebuilt outputs in the same commit as the token, config, or source change that produced them, so the tracked outputs always match their inputs.
* Store brand files as plain git blobs, never through Git LFS: GitHub's source archives hold only the LFS pointer files unless the repository opts in, and a pointer is not an image.
* Never edit a generated file by hand: the next build overwrites it. The guide says which files are generated.

Step 6 checks that the project's own rules let every file through: `sh "<skill-dir>/scripts/check-tracked.sh"` from the repository toplevel tests the brand files plus sample paths for outputs that do not exist yet, and prints one line per hit (its header comment lists them): an ignored path with the rule that ignores it (file, line, pattern), a path stored through Git LFS, or a path left out of source archives by `export-ignore`, itself or on a parent directory. Exit 0 means the tree is clean.

Fixing a hit edits the project's root `.gitignore` or `.gitattributes`, outside this skill's scope: report the rule and its fix. An ignore rule: a negation line after it that re-includes the path (`!/assets/brand/**`; when the rule ignores a parent directory such as `assets/`, re-include that directory first, since git does not look inside an ignored directory). Git LFS: `assets/brand/** -filter -diff -merge` in `.gitattributes`, then `git add --renormalize assets/brand` stores the files as plain blobs. `export-ignore` on files: `assets/brand/** -export-ignore`; on a parent directory, narrow or remove that line, since a directory left out of the archive hides every file below it.

## Generator contract (System)

The project writes its own generator in its own language (this skill ships none). The contract the guide documents:

1. Inputs: `brand.tokens.json`, `brand.config.json`, and `source/`. Outputs: every path in the tree above that the config lists.
2. Render into a staging directory (`assets/brand/.build-<id>/`, which the `.gitignore` ignores, or a temporary directory) and replace the outputs only after every step succeeds, so a failed build leaves the previous outputs intact.
3. Produce byte-identical outputs from unchanged inputs (no timestamps, tool versions, or random IDs in PNG, PDF, or ICO metadata), so a rebuild changes only the files its inputs changed and committed outputs do not churn.
4. Fail when a configured element or rendition is missing, a color pair falls below its contrast minimum, a PDF holds a raster or more than one page, or a new `svg/` directory has no export rule.
5. Copy the README header files where `brand.config.json` (`export.copies`) says, so the README follows every rebuild.
6. One command rebuilds everything, documented in the guide's Rebuild section and in the project's `AGENTS.md` (Commands).

## Where the brand is applied

| Use | File |
|---|---|
| README header | `svg/banner/` or `svg/lockup/lockup-horizontal-*` (full name, so it becomes the title), or `svg/mark/` above a text title |
| GitHub social preview | `png/social/social-preview-light.png`, uploaded by hand (Settings, General, Social preview); GitHub does not read it from the repository |
| GitHub organization or user avatar | `png/icon/app-icon-light-512.png` or the mark at 512 |
| Docs site and web app | `svg/icon/favicon.svg`, `png/icon/*`, `palette/brand.css` |
| Papers, slides, print | `pdf/` (LaTeX: `\includegraphics[height=1cm]{assets/brand/pdf/lockup/lockup-horizontal-light.pdf}`), `black` and `white` for one-color print |
| Figures | `palette/<name>.mplstyle` |
| Terminal | `ascii/banner.ansi` |
| Other repositories, sites, and documents | any file through its raw URL, `https://raw.githubusercontent.com/<owner>/<repo>/<ref>/assets/brand/<path>`; pin `<ref>` to a release tag or commit for a link that never changes |
