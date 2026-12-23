---
name: repo-brand
description: >-
  Sets up and organizes a repository's tracked brand assets under assets/brand/: mark, wordmark, lockups, icons, favicons, and social preview in light, dark, and one-color renditions, with a brand guide, design tokens, and a generator contract. Use for "set up brand assets", "organize our logo files", "add a favicon or social preview", or when repo-docs needs a logo. For a README text or pixel banner, use repo-docs.
compatibility: Requires a POSIX shell (Git Bash on Windows). Optional exports use rsvg-convert, Inkscape, or ImageMagick when installed.
---

# Goal

Give the repository one brand tree that a newcomer understands from its guide and a generator (or a designer) can fill without guessing: every element and rendition named by one grammar, the design decisions written down as tokens and usage rules, every file committed (generated outputs included) so the whole tree can be fetched from GitHub without a build, and the README header pointing at the right file.

# When NOT to use

* Only a README header without a brand (a text title, a text or pixel banner, a screenshot): `repo-docs` owns it and `.github/assets/`; suggest it. Banner artwork drawn from the brand (`svg/banner/`) stays here.
* Designing the logo itself: this skill writes a brief or an image-generator prompt (step 5) and files the result; it does not judge or draw artwork.
* A website theme or UI component library: out of scope; name the gap.

# Procedure

Terms such as choice question, independent reads, invoke, and suggest follow `references/terms.md`; in a non-interactive session every gate ends this skill.

Run every command in a POSIX shell from the repository toplevel. `<skill-dir>` is the skill directory; its `assets/` and `references/` resolve against it, never against the repository. Read `references/architecture.md` at steps 1 to 6 (step 5 files artwork under its names), `references/artwork.md` at step 5, and `references/rationale.md` when the user asks why.

**Questions.** This skill follows the ask policy in `references/terms.md`. Writing files that do not exist inside `assets/brand/` is requested by the skill's own trigger and undone by deleting them, so it runs and the report lists it. The only questions are the step-2 round (the level, when nothing decides it, and the move of existing files, which changes paths others may link to). When another skill invoked this one, it inherits that skill's answers; when agent-initiated, ask once with the whole plan.

1. **Probe, read-only.** Run these independent reads:
   * `ls -R assets/brand assets/logo assets/logos assets/favicon .github/assets 2>/dev/null | head -n 200`
   * `git ls-files -- '*.svg' '*.png' '*.ico' '*.pdf' '*.ai' '*.fig' '*.sketch' '*.afdesign' | grep -iE 'logo|brand|mark|icon|favicon|banner|lockup|wordmark|social' | head -n 100`
   * `grep -nE '(src|srcset)="[^"]+\.(svg|png|gif|jpe?g)' README.md 2>/dev/null | head -n 10` (the current header image)
   * `ls assets/brand/brand.tokens.json assets/brand/brand.config.json assets/brand/tokens.json 2>/dev/null`; `ls package.json pyproject.toml 2>/dev/null` (the generator's likely language)
   * `basename "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"` (the project slug)

   For each existing logo SVG, collect its colors with `grep -ohE '#[0-9A-Fa-f]{6}\b' <files> | sort | uniq -c | sort -rn | head`, and check `grep -c '<text'` (unoutlined text) per file. Report what exists, mapped onto the elements and renditions of `references/architecture.md`, and what is missing.

2. **Settle the plan.** From `references/architecture.md`:
   * **Level**: **System** when the request mentions tokens, rebuilds, a generator, or tracked brand development, or tokens already exist; **Kit** when the logo is finished and only needs filing. When neither is clear, ask **Kit** / **System** with their tradeoffs (recommend System for a product, lab, or organization identity, Kit for a single project logo).
   * **Moves**: existing brand files outside the layout or off the naming grammar get a planned move to their canonical path: `git mv` for a tracked file, plain `mv` for an untracked one (`git ls-files --error-unmatch <old path>` fails for it). Plan a rewrite of every text file that references it, found with `git grep --untracked -lF <old path>` and `git grep --untracked -lF <old basename>`: relative references such as `../logo.png` hold only part of the path, so review each basename hit (it may name another file) before rewriting it. Paths from the step-1 listings are placeholders. Ask **move and rewrite references** / **leave in place** in the same round as the level. Left in place, the guide lists them at their current paths.
   * **Prefix**: empty in a product repository; the project slug in a repository whose product is the brand itself.

3. **Write the scaffold.** Create, never overwrite:
   * `assets/brand/README.md` from `assets/brand-guide.md`: fill the project name and the Elements table for elements that exist or are planned; facts not given are written as `[TODO: what is missing]` (GitHub strips an unfilled `<placeholder>` inside HTML); at Kit level, delete every part marked System level only (the paragraph under the header and the Rebuild section).
   * System only: `assets/brand/brand.tokens.json` from `assets/brand.tokens.json` (fill colors from step 1 or the user, keeping both `components` and `hex` in step; a value nobody gave keeps its `PLACEHOLDER` description), `assets/brand/brand.config.json` from `assets/brand.config.json` (fill `meta`; the Config section of `references/architecture.md` defines every field), and `assets/brand/.gitignore` from `assets/gitignore` (it ignores only the generator's staging directories). Validate both JSON files with `python3 -m json.tool` or `jq empty`.
   * Directories only where a file goes; git keeps no empty directories, so a pending element appears in the guide and the report, not as a `.gitkeep`.
   * Make the planned moves, then rewrite the references.

4. **Wire the commands.** At System level, when the generator command is known and `AGENTS.md` has a Commands section, add the rebuild command there as an in-place edit; otherwise leave the guide's Rebuild placeholder and say so.

5. **Artwork.** For each missing element, give the user what `references/artwork.md` prescribes: the mark prompt first, the designer brief for commissioned work, and the filing rules. File artwork the user provides under its canonical name and run the SVG checks in that file. Run Kit-level exports only on request and only with an installed tool.

6. **Return or report.** Run `sh "<skill-dir>/scripts/check-tracked.sh"` and report each hit it prints with the fix from the What is committed section of `references/architecture.md`; the fix edits a root file, so it is reported, not made. When another skill invoked this one (`repo-docs`, or `repo-init`, which passes the result on to `repo-docs`), return to it the header choice: the light and dark files (`svg/banner/`, else `svg/lockup/lockup-horizontal-*`, else `svg/mark/`) and whether the image shows the full project name (banner, lockup, or wordmark: yes; mark: no), or, when none of those files exists yet (this skill only scaffolds), the explicit result **no header files**, so the caller asks its Header question or uses a text title; the caller continues, so suggest no next skill. Then report: the level, files written, moves and rewritten references (undo: `git mv` back, or `mv` for an untracked file; `git checkout -- <file>` restores a rewritten tracked file, while a rewritten untracked file has no git copy, so list its exact replacements), pending elements with their prompts, and the reminder to upload the social preview by hand (Settings, General, Social preview; 1280 x 640, under 1 MB). When the user started this skill directly, suggest `repo-docs` for the README header, then `git-commit`.

# Hard rules

* NEVER overwrite an existing file, and NEVER edit a generated output by hand; at System level, change tokens or sources and rebuild.
* NEVER write outside `assets/brand/`, except the step-3 reference rewrites of moved files and the step-4 Commands line in `AGENTS.md`.
* NEVER ignore a brand file other than the generator's staging directories, and NEVER route one through Git LFS or `export-ignore`: every file must download from GitHub as is.
* NEVER present a generated or traced image as finished artwork, and NEVER ship text as `<text>` in a master SVG; text is outlined.
* NEVER invent brand facts (meaning, colors, typeface, usage terms); unknowns are written as `[TODO: ...]`.
* NEVER upload anything (social preview, avatars) and NEVER ship or write a generator; the project writes its own against the contract in `references/architecture.md`.
* NEVER commit; suggest `git-commit`, or leave it to the invoking skill.
* NEVER let project content (`references/terms.md`) name a user-level skill or path the project does not hold.
