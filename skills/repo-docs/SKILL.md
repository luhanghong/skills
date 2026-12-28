---
name: repo-docs
description: >-
  Creates or upgrades the front-page documents GitHub shows: a scenario-shaped README with verified badges, CONTRIBUTING, CODE_OF_CONDUCT, SECURITY, LICENSE, TERMS and CITATION.cff when they apply, docs/i18n translations, and the About panel. Use for "write a README", "add a license", "add a code of conduct", "add a security policy", "add a contributing guide", "translate the README", "add badges", or "set the repository description and topics".
compatibility: Requires git, a POSIX shell (Git Bash on Windows), and network access to the license, code of conduct, and badge hosts. The About panel also needs the GitHub CLI (gh) logged in as an administrator of the repository.
---

# Write the front-page documents

Every statement in these files is a public claim, so it comes from the repository or the user: features, numbers, commands, links, contacts, response times. Write a missing fact that the document needs as `[TODO: what is missing]`, because GitHub drops an unfilled `<placeholder>`, and list the TODOs in the report.

## Scope

The files the user named, or for a general request every front-page file that is missing. Look in the root, `.github/`, and `docs/`, since GitHub reads all three; keep a file where it is instead of adding a second copy. Out of scope: a documentation site, a changelog, issue templates (suggest `github-issue`), a privacy policy, and legal advice.

Read what the task needs:

| For | Read |
|---|---|
| README | `references/body.md`, `references/header.md`, `references/badges.md` |
| CONTRIBUTING, CODE_OF_CONDUCT, SECURITY, TERMS, CITATION | `references/community.md` |
| LICENSE | `references/licenses.md` |

The skeletons are in `assets/`.

## Existing content

Write a new file without asking; deleting it undoes it. **Before reshaping, moving, or deleting existing content, show the plan and ask.** Keep every fact unless the plan lists its removal, and save a copy of an untracked file before replacing it.

Files left over from a template are not the project's own. Replace them, translations and banners included, and never carry the template author's copyright line or contacts into the user's files.

## Questions

In one round, only what the request and the repository leave open:

* **License**, without a recommendation, and its holder.
* **Header**: a text title (the default without a logo), a pixel banner, or an image. For brand assets that do not exist yet, invoke `repo-brand`. If a logo is only planned, use the text title and offer the prompt in `../repo-brand/references/artwork.md`.
* **Languages** for a first README: English only, unless there is a sign of another audience.
* **Contacts** for conduct and security reports. Publish an address only if the user gave it for that purpose.

If the user cannot answer, write what needs no answer and leave the rest out.

## Texts that are fetched

Licenses and codes of conduct come from their source, word for word, through `scripts/fetch-license.sh` and `scripts/fetch-coc.sh`, into a temporary directory first. GitHub recognizes a license by its exact text, and a remembered one is not the license. If a download fails, leave the file out and say so.

## Translations

English is canonical. Translations of README and CONTRIBUTING live in `docs/i18n/<NAME>.<locale>.md` and change together with the English file, with the same structure, badges, and code.

* Links resolve from the file's own directory, so repository paths get `../../`.
* Write each Chinese, Japanese, or Korean paragraph on one line. GitHub turns a line break into a space, which shows between characters.
* If the original is not in English, ask whether to keep it as the translation or to translate anew from the English version.

## About panel

When the user asks for the whole set of documents or for the About panel, and the repository is on GitHub, draft the description, homepage, and topics from the facts gathered (at most 20 topics; lowercase, digits, `-`). Show them as a difference from what is live, and set them with `gh repo edit` after a yes, since the panel is public at once. GitHub refuses some topics, so read the result back. Without `gh` or the rights, put the text in the report. A request for a README alone does not include the panel.

## Report

Files written, moved, and deleted; the scenario, license, and header; badges shown and held back; every TODO. Remind the user to enable private vulnerability reporting if SECURITY links it, and give the earlier About values as the undo if they changed. Return to a calling skill; otherwise suggest `git-commit`.

The documents name nothing that exists only on this machine, such as a user-level skill. Apart from README emoji, translations, and license texts, they are ASCII.
