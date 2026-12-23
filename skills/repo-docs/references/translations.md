# Translations

Loaded from `repo-docs/SKILL.md` at step 6. English files are canonical; translations follow them.

* Translations live in `docs/i18n/`, one `<NAME>.<locale>.md` per document and language (for example `docs/i18n/README.zh-CN.md`, `docs/i18n/README.ja.md`, `docs/i18n/CONTRIBUTING.zh-CN.md`); the English originals stay where GitHub reads them (the root, unless a file already lives in `.github/` or `docs/`). BCP 47 tags: `zh-CN`, `zh-TW`, `ja`, `ko`, `es`, `fr`, `de`, `pt-BR`, `ru`.
* The same rules apply to `CONTRIBUTING`.
* Links: GitHub resolves relative links from the file's own directory. In a translation, prefix every repository path with `../../` (images, `LICENSE`, `AGENTS.md`, the English original, `../../.github/CONTRIBUTING.md` when that file lives in `.github/`); links to other translations in `docs/i18n/` stay bare file names. In a root file, links to translations start with `docs/i18n/`. Moving a file into `docs/i18n/` rewrites its links the same way, and a link whose target moves in the same run points at the target's new path (a kept Chinese original that was `README.md` becomes `README.zh-CN.md`, not the new English `README.md`).
* Same structure, order, images, badges, and links as `README.md`. A kept original or kept existing translation (`SKILL.md` step 2) is the exception: it keeps its own structure, and only its switcher and links change, until the user asks for a fresh translation. Translate the title, tagline, headings, prose, table text, alert text, and `<summary>` text; keep code blocks, commands, paths, URLs, badge markup, and HTML comments unchanged.
* Keep the proper name recognizable: a descriptive name (such as "Robot Navigation Toolkit") may be translated; a coined name, code name, product name, or command stays as is.
* Write each paragraph and list item of a Chinese, Japanese, or Korean translation on one line: GitHub renders a line break inside a paragraph as a space, which shows up between CJK characters. Put a space between CJK text and adjacent Latin words or code spans.
* The English file is canonical. Change the translations in the same change set as the English file (AGENTS.md, Conventions).
