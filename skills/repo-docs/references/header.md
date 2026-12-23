# README header

## Contents

- Survey basis
- Styles offered
- Text title or not: what the image shows
- Does the logo go inside `<h1>`?
- Skeleton
- Pixel banner
- Custom images

Loaded from `repo-docs/SKILL.md` at steps 4 and 6. The header is everything above the intro: the image or title, the tagline, the badge row, an optional links row, and the language switcher, in one centered block.

## Survey basis

Headers of 35 high-star repositories (CLI tools, libraries, apps, frameworks, AI and research code), surveyed when this file was written:

| Header style | Count | Examples |
|---|---|---|
| Text title only | 15 | uv, ruff, vscode, zed, pydantic, node, segment-anything |
| Image holding the name, as the title (no text title) | 9 | fastapi, transformers, pytorch, vllm, bat, fzf, rust |
| Image holding the name, plus a text title | 5 | vite, supabase, n8n, llama.cpp |
| Wide banner illustration | 4 | excalidraw, dify, ultralytics, tauri |
| Symbol (no text) above a text title | 2 | bun, ollama |

Of the 20 image headers, 9 wrap the image in `<p align="center">`, 5 in `<div align="center">`, 6 in nothing, and only 1 inside `<h1>`. Six switch light and dark images with `<picture>` and `prefers-color-scheme`; one uses the older `#gh-dark-mode-only` fragment, which GitHub's docs do not mention. Badges are almost all shields.io in the default flat style. A links row (`Docs &middot; Discord &middot; ...`) follows the badges in about a third.

## Styles offered

The step-4 question offers three: **Text title**, **Pixel banner**, and **Image**, plus **keep current** when a non-residue logo exists. **Image** covers the user's own file or URL and the tracked brand assets of `assets/brand/`; its follow-up decides **Logo** or **Hero banner** (the two most common image headers of the survey) unless the file's shape decides it.

| Style | Image | Use when | Survey |
|---|---|---|---|
| **Text title** | none; `<h1>` with one emoji and the name | the default; no logo exists | 15 of 35 |
| **Pixel banner** | `.github/assets/banner-{light,dark}.svg` from `scripts/pixel-banner.sh` | a playful or tool-like look with no design work | this skill's own style |
| **Logo** | the user's wordmark or lockup (name in the image), about 360 to 480 wide; a symbol without text also goes here | the project has a logo | 9 of 35 use a name-bearing logo as the title; 2 more put a symbol above a text title |
| **Hero banner** | a wide 2:1 illustration, `width="100%"` | a product or showcase project with artwork | 4 of 35 |
| **Image** from brand assets | `svg/banner/`, else `svg/lockup/lockup-horizontal-*`, else `svg/mark/` from `assets/brand/`; when they do not exist yet, invoke `repo-brand` (not when it already ran for the caller); when it returns no header files, this style is not available | the project keeps a tracked identity | |

When a logo is wanted but does not exist yet and no brand assets are coming, use **Text title** for this run and keep the image block commented out with its intended path; `SKILL.md` step 4 covers the mark prompt.

## Text title or not: what the image shows

Every image style decides the text title the same way:

* **The image shows the full project name** (compare ignoring case, spaces, `-`, `_`, and `.`): no text title; the name would appear twice. The image's `alt` is the project name.
* **The image shows part of the name or another name** (a short banner text, a wordmark without the model number): a text `<h1>` with the full name under the image (5 of 35 surveyed projects show a name-bearing image plus a title).
* **The image shows no text** (a symbol): a text `<h1>` with the name, without an emoji, under the image.

## Does the logo go inside `<h1>`?

Default: no. The image stands in its own centered block (`<div align="center">`, as in the skeleton, or `<p align="center">`), and only text goes in `<h1>`. This is a default with a tradeoff, not a ban: in upgrade mode, a README that already wraps its logo in `<h1>` keeps it unless the user asks to change it, and the plan names the tradeoff below.

Tradeoff. For `<h1>`: the page gets a top-level heading named by the image's `alt`, which screen readers list. Against: on a rendered GitHub page, a heading that holds only an image gets an empty anchor (`id=""`, permalink `href="#"`) and an entry with empty text in the README outline, because GitHub builds both from the heading's text and ignores `alt`. GitHub also draws its h1 rule under the image, and an `<h1>` nested in the centered `<div>` keeps its 24 px top margin (GitHub zeroes it only for the first direct child). Projects whose header is a wordmark (fastapi, transformers, pytorch, vllm) leave the README with no `<h1>` at all; the sections start at `##`, and screen readers announce the image by its `alt`.

## Skeleton

Keep the blank lines around the HTML: GitHub needs them to render Markdown after the block. Remove the parts a style does not use.

```html
<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="<dark image path>">
  <source media="(prefers-color-scheme: light)" srcset="<light image path>">
  <img alt="<Project Name>" src="<light image path>" width="<width>">
</picture>

<h1><emoji> <Project Name></h1>

<p><b><one-line tagline></b></p>

<p>
  <a href="<link>"><img alt="<label>" src="<badge url>"></a>
  <!-- Reserved badges: uncomment when the service exists.
  <a href="<link>"><img alt="<label>" src="<badge url>"></a>
  -->
</p>

<p><a href="<docs url>">Documentation</a> &middot; <a href="<demo url>">Demo</a> &middot; <a href="<chat url>">Community</a></p>

<p>:globe_with_meridians: <b>English</b> | <a href="docs/i18n/README.<locale>.md"><endonym></a></p>

</div>
```

Rules:

* One image that works on both backgrounds drops the two `<source>` lines. Widths: a wordmark or lockup about 360 to 480, a pixel banner about 455 to 640 (lower it for short text), a symbol about 120 to 200. Set `width`, not `height`, so narrow screens scale it.
* Title: the proper name. A text-only title starts with one emoji that fits the project; a title under an image takes none.
* Tagline: one bold sentence saying what the project is, not how it is built; it is also the settings-record description.
* Badges: one per line, as built at step 5.
* Links row (optional): two to five destinations the badges do not already cover, separated by ` &middot; `. Research code uses this row for Paper, Project Page, Video, Demo, and Hugging Face (or their badge forms from step 5).
* Switcher: the globe, then every language in the same order in every README; the current one bold and unlinked, the others linked, labeled by endonym, separated by ` | `. Omit it when there is only `README.md`.
* Emoji: this skill's templates write GitHub shortcodes (`:sparkles:`) to stay ASCII. GitHub renders shortcodes in Markdown and inside HTML blocks alike, but other renderers (PyPI, editors) show them as text, so convert each to its emoji character when writing the README.

## Pixel banner

`scripts/pixel-banner.sh` draws the text in a 5x7 pixel font with a left-to-right gradient and a soft shadow; run it with no arguments for its usage. The text holds at least one letter or digit and only letters, digits, space, and `. - _ / : ! ?`; letters come out uppercase. Keep it under about 24 characters. `--animate` types the text in letter by letter (browsers on github.com play it; viewers asking for reduced motion get the static banner).

| Palette | Light `--from` / `--to` | Dark `--from` / `--to` |
|---|---|---|
| Blue to purple (default) | `#0969da` / `#8250df` | `#58a6ff` / `#d2a8ff` |
| Green to teal | `#1a7f37` / `#0e8a8a` | `#3fb950` / `#39c5cf` |
| Orange to red | `#bc4c00` / `#cf222e` | `#f0883e` / `#ff7b72` |
| Mono | `#24292f` / `#57606a` | `#e6edf3` / `#8b949e` |

The user may give any other hex colors.

## Custom images

Prefer SVG with outlined text, else PNG with a transparent background. A local file the user gives is copied into `.github/assets/` under a lowercase name without spaces (or, for a tracked identity, filed by `repo-brand`); a URL the user gives is linked as is. Images live in the repository, never on an external host this skill uploads to.
