---
name: repo-brand
description: >-
  Sets up and organizes a repository's tracked brand assets under assets/brand/: mark, wordmark, lockups, icons, favicons, and social preview in light, dark, and one-color renditions, with a brand guide, design tokens, and a generator contract. Use for "set up brand assets", "organize our logo files", "add a favicon or social preview", or when repo-docs needs a logo. For a README text or pixel banner, use repo-docs.
compatibility: Optional exports use rsvg-convert, Inkscape, or ImageMagick when installed.
---

# Organize brand assets

One tree under `assets/brand/` that a newcomer can read and a designer or generator can fill. This skill files, names, and documents artwork. It does not draw logos or write generators.

Read `references/architecture.md` first: it defines the tree, the names, and the two levels.

## Plan

Find the existing logo files, their colors, and everything that links to them, then settle:

* **Level**: Kit for a finished logo that only needs filing; System when tokens and rebuilds are wanted, or tokens already exist. Ask when neither is clear.
* **Moves**: files outside the layout get a canonical path. Moving breaks links, so ask, and rewrite every reference in the same change. Search for the basename as well as the path, because relative links hold only part of it. Files that stay put are listed in the guide where they are.

New files inside `assets/brand/` need no question. If the user cannot answer an open one, stop.

## Write

* `README.md` from `assets/brand-guide.md`. At Kit level, remove the parts marked System only.
* System only: `brand.tokens.json` and `brand.config.json` from the assets of the same name, and `.gitignore` from `assets/gitignore`. Keep `components` and `hex` of each color in step. When the rebuild command is known, add it to the Commands in `AGENTS.md`.

Do not overwrite existing files, and do not invent meaning, colors, typefaces, or terms: write `[TODO: ...]`, because GitHub drops an unfilled `<placeholder>`.

For missing artwork, read `references/artwork.md` and give the user the prompt or brief. When artwork arrives, file it under its canonical name and check it as described there.

Every brand file is committed as a plain blob, so anyone can take it from GitHub without a build. Check with `git check-ignore -v` and `git check-attr filter export-ignore` that no ignore, LFS, or `export-ignore` rule catches the tree, its parent directories included, and report the fix.

## Report

The level, what was written and moved with its undo, the elements still missing with their prompts, and a reminder to upload the social preview by hand (Settings, General, Social preview).

When another skill made the call, also return the light and dark header files, the first that exist of `svg/banner/`, `svg/lockup/lockup-horizontal-*`, and `svg/mark/`, and whether they show the full project name; or say that there are none yet. Otherwise suggest `repo-docs` for the README header.
