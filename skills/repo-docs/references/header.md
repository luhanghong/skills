# README header

One centered block: the image or title, the tagline, the badges, an optional row of links, and the language switcher. `assets/readme.md` has the markup. Keep the blank lines around the HTML, or GitHub stops rendering the Markdown after it.

| Style | Image | Width |
|---|---|---|
| Text title | none; `<h1>` with one emoji and the name | |
| Pixel banner | `.github/assets/banner-{light,dark}.svg` from the script below | 455 to 640 |
| Logo | a wordmark or lockup, or a symbol | 360 to 480; a symbol 120 to 200 |
| Hero banner | a wide illustration | `100%` |

**Title or no title.** If the image shows the full project name, add no text title, because the name would appear twice. If it shows a symbol or only part of the name, put an `<h1>` with the full name below it, without an emoji.

**Logo outside `<h1>`.** GitHub builds the anchor and the outline entry from the heading's text and ignores `alt`, so an image-only heading leaves both empty. An existing README that does this keeps it unless the user wants the change.

**Images.** `<picture>` with `prefers-color-scheme` for light and dark, a single `<img>` when one file suits both. Set `width`, not `height`, so narrow screens scale it. Copy a user's file into `.github/assets/`, link a URL as it is, and upload nothing to other hosts. From brand assets, use the first that exists of `svg/banner/`, `svg/lockup/lockup-horizontal-*`, and `svg/mark/`.

**Tagline.** One bold sentence on what the project is. It is also the About description.

**Links.** Two to five destinations that the badges do not cover, separated by ` &middot; `.

**Switcher.** Every language in the same order in every README, named in its own language, the current one bold and unlinked. Omit it when there is one language.

## Pixel banner

```
sh "<this skill's directory>/scripts/pixel-banner.sh" --text "<text>" --out .github/assets/banner-light.svg --from "#0969da" --to "#8250df"
```

Run it again for `banner-dark.svg`, with `#58a6ff` and `#d2a8ff`. Up to about 24 characters: letters, digits, space, and `. - _ / : ! ?`. Without arguments it prints its options, `--animate` among them. Other pairs, light then dark:

| Palette | Light | Dark |
|---|---|---|
| Green to teal | `#1a7f37` `#0e8a8a` | `#3fb950` `#39c5cf` |
| Orange to red | `#bc4c00` `#cf222e` | `#f0883e` `#ff7b72` |
| Mono | `#24292f` `#57606a` | `#e6edf3` `#8b949e` |
