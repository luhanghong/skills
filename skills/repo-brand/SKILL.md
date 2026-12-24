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
* **Moves**: files outside the layout get a canonical path. Moving breaks links, so ask, and rewrite every reference in the same change. Search for the basename as well as the path, because relative links hold only part of it. Files that stay put are listed in the guide where they are. A tool or site that is served from its own root, such as MkDocs from `docs/`, keeps a copy there; list the pair in the guide, so that both change together.
* **Renditions**: look at each file before naming it. An existing `logo-dark` is often dark artwork for light pages, which is `light` here.
* **Git rules**: every brand file is committed as a plain blob, so anyone can take it from GitHub without a build. Check that no ignore, LFS, or `export-ignore` rule catches the tree: `git check-ignore -v <file>` and `git check-attr filter export-ignore -- assets/ assets/brand/ <file>`. Without `--` git reads `export-ignore` as a path, and without the trailing slashes it misses a rule such as `assets/ export-ignore`, which drops the whole tree from archives. When a rule catches it, ask to fix the rule, and until then move no file and change no link, since the commit would lack the files the links point to. Nothing below an excluded directory can be brought back alone, so open the path level by level after the rule: `!/assets/`, `/assets/*`, `!/assets/brand/` in `.gitignore`, and the same with `-export-ignore` and `export-ignore` in `.gitattributes`. For LFS, append `/assets/brand/** !filter !diff !merge`.

New files inside `assets/brand/` need no question. If the user cannot answer an open one, leave out what depends on it.

## Write

* `README.md` from `assets/brand-guide.md`. At Kit level, remove the parts marked System only. List only files that exist.
* System only: `brand.tokens.json` and `brand.config.json` from the assets of the same name, and `.gitignore` from `assets/gitignore`. Keep `components` and `hex` of each color in step. When the rebuild command is known, add it to the Commands in `AGENTS.md`.

Do not overwrite existing files; an existing guide gains the files you add, and loses only what the change makes false, such as its level. Do not invent meaning, colors, typefaces, or terms: write `[TODO: ...]`, because GitHub drops an unfilled `<placeholder>`.

Read `references/artwork.md` when artwork is missing, arrives, or needs exporting to PNG, PDF, or `.ico`: it holds the prompts and the brief for the user, the checks before filing, and the export rules.

## Report

The level, what was written and moved with its undo, the elements still missing with their prompts, and a reminder to upload the social preview by hand (Settings, General, Social preview).

When another skill made the call, also return the light and dark header files, the first that exist of `svg/banner/`, `svg/lockup/lockup-horizontal-*`, and `svg/mark/`, and whether they show the full project name; or say that there are none yet. Otherwise suggest `repo-docs` for the README header.
