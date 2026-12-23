---
name: repo-docs
description: >-
  Creates or upgrades the front-page documents GitHub shows: a scenario-shaped README with verified badges, CONTRIBUTING, CODE_OF_CONDUCT, SECURITY, LICENSE, TERMS and CITATION.cff when they apply, docs/i18n translations, and a .github/settings.yml About record. Use for "write a README", "add a license", "add a code of conduct", "add a security policy", "add a contributing guide", "translate the README", or "add badges".
compatibility: Requires git 2.22 or later, a POSIX shell (Git Bash on Windows), and network access to raw.githubusercontent.com (license texts from choosealicense and the SPDX list), contributor-covenant.org, api.github.com, img.shields.io, and the hosts of the badges it checks.
---

# Goal

Leave the repository with the documents GitHub shows as tabs on its home page (README, Code of conduct, Contributing, License, Security), each shaped for the repository's scenario as `references/` prescribes: a README a reader grasps in one screen, legal texts taken verbatim from their canonical sources, and community files that name real contacts. Existing documents keep every fact they hold; only their shape changes.

# When NOT to use

* A one-line fix in an otherwise fine document: edit it directly, and the same line in each translation.
* Brand assets beyond a README header: `repo-brand` owns `assets/brand/`.
* A documentation site, CHANGELOG, issue templates, FUNDING.yml, SUPPORT.md, or a privacy policy: name the gap and stop.
* Choosing a license for a legal or commercial situation: this skill writes the file the user picks; it gives no legal advice.

# Procedure

Terms such as choice question, independent reads, invoke, and suggest follow `references/terms.md`; in a non-interactive session every gate ends this skill.

Run every command in a POSIX shell from the repository toplevel. `<skill-dir>` is the skill directory; its `assets/`, `references/`, and `scripts/` resolve against it, never against the repository. Shell variables do not survive between commands, so every command that uses the download directory starts by recomputing both: `ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; D="${TMPDIR:-/tmp}/repo-docs-$(printf %s "$ROOT" | cksum | cut -d' ' -f1)"`. `$D` holds downloads only, and commands that remove under it write `"${D:?}"`; saved originals never go there (step 7). Read each reference at the step that names it, and `references/rationale.md` when the user asks why.

**Questions.** This skill follows the ask policy in `references/terms.md`. Writing a document that does not exist is requested by the skill's trigger and undone by deleting it, so it runs without a preview and the report shows it. The questions are: the step-4 round, for what the request and the evidence leave open; the step-6 approval, only when the plan changes, moves, or deletes existing content; and the license opt-in in `references/licenses.md`. When invoked by another skill, inherit its answers; when agent-initiated, ask once with the whole plan.

1. **Probe, read-only.** Run these independent reads:
   * Documents in `.`, `.github/`, `docs/`, `docs/i18n/` (`ls -a`, matching README, CONTRIBUTING, CODE_OF_CONDUCT, SECURITY, LICENSE, LICENCE, COPYING, NOTICE, TERMS, CITATION); `ls .github/assets assets/brand .github/settings.yml 2>/dev/null`.
   * Copyright lines: `grep -iE -m 3 '^[[:space:]]*copyright[[:space:]]' LICENSE* COPYING* NOTICE* 2>/dev/null`.
   * `git remote get-url origin`, `git config user.name`, `git tag --list 'v*' --sort=-v:refname | head -n 3`, `ls .github/workflows .gitlab-ci.yml .devcontainer 2>/dev/null`.
   * Manifests and tool configs: `pyproject.toml`, `setup.py`, `environment.yml`, `requirements.txt`, `.python-version`, `package.json`, `Cargo.toml`, `go.mod`, `pom.xml`, `build.gradle*`, `CMakeLists.txt`, `package.xml`, `Dockerfile`, `codecov.yml`, `.pre-commit-config.yaml`, `mkdocs.yml`, `.readthedocs.yaml`, `*.ipynb`.
   * Scenario evidence: `grep -oiE 'arxiv\.org/abs/[0-9.]+|doi\.org/[^ )]+|huggingface\.co/[^ )"]+|colab\.research' README* 2>/dev/null | sort -u`.
   * Originals a failed earlier run kept: `ls -d "$D"-orig.* 2>/dev/null` (with `ROOT` and `D` computed first); report each path, which step 7 of that run named.
   * Residue: when the caller or the user passed identity markers (a template's name), `grep -ilF -e <marker> README* CONTRIBUTING* CODE_OF_CONDUCT* SECURITY* LICENSE* docs/i18n/* .github/*.md .github/settings.yml .github/assets/* 2>/dev/null`.

   Parse `<owner>/<repo>` from the origin (GitLab paths may hold subgroups). On GitHub, `curl -s -o /dev/null -w '%{http_code}' https://api.github.com/repos/<owner>/<repo>` (200 public, 404 private or absent, else unknown) and `curl -s -o /dev/null -w '%{http_code}' https://api.github.com/repos/<owner>/.github` (owner defaults). Read `AGENTS.md` (Project, Commands). Report a short summary.

2. **Scope and modes.** In scope: the files the user named; for a general request ("write the docs"), every missing front-page file plus residue. Each gets a mode: **create** (absent, or residue), **upgrade** (a project version exists; reshape it, keep every fact), or **sync** (only translations or switchers change). `.github/settings.yml` joins README on GitHub; on another forge a residue copy is listed for deletion. Residue files (marked by step 1) and their translations and banners are replaced, and so is a residue LICENSE whose copyright line the user does not claim; any other LICENSE follows `references/licenses.md`. A document in `.github/` or `docs/` is upgraded where it is unless the user agrees to a move; never create a second copy GitHub would shadow. A non-English README or CONTRIBUTING: ask its locale, then **keep original** (move it to `docs/i18n/<NAME>.<locale>.md` and draft the English one from it) or **retranslate**; translations found elsewhere are planned moves into `docs/i18n/`. Owner defaults covering a file are offered as **rely on the owner default** (`references/community.md`).

3. **Gather the facts.** Read `references/body.md`, plus `references/community.md` when a community file is in scope. Pick the scenario from the evidence. Collect name, tagline, intro, highlights, setup and test commands, links, topics, and the two contacts from the files and the conversation; ask for what is missing in one free-text message. The `<...>` in templates is fill-in notation: a fact still unknown is written as `[TODO: what is missing]`, because GitHub strips a `<placeholder>` inside HTML as an unknown tag and it would vanish silently.

4. **One round of decisions**, asking only what is open:
   * **Scenario**, when the evidence fits two.
   * **License** (`references/licenses.md`): **MIT**, **Apache-2.0**, **Proprietary**, **other or several** (an SPDX id or expression, or separate code and data licenses); none recommended. Holder and year per that file.
   * **Header** (`references/header.md`): **Text title** (recommended without a logo), **Pixel banner**, **Image** (the user's file or URL, or the brand assets in `assets/brand/`, invoking `repo-brand` when they do not exist; it returns the files and whether they show the full name). After **Image**, ask **Logo** / **Hero banner** unless the file's shape decides it. An existing non-residue logo adds **keep current**, recommended. Every image style decides the text title by what the image shows. A caller that already ran `repo-brand` passes the answer **Image** from brand assets only when it returned header files; otherwise ask this question, where **Image** means only the user's own file or URL. When a logo is wanted but none exists and no brand assets are coming, use **Text title** for this run, keep the image block commented out with its intended path, and give the user the mark prompt from `../repo-brand/references/artwork.md`.
   * **Languages**, on a first README only: **none** (English only; recommended unless the evidence points to a language, such as an existing translation or the user writing in it, which is then recommended instead), **Simplified Chinese (zh-CN)**, **Traditional Chinese (zh-TW)**, **Japanese (ja)**, or typed locales. Otherwise keep the existing set.

   Defaults that are not asked: Contributor Covenant 3.0 (another option of `references/community.md` when the user asks), the badge set below, and the pixel-banner text (the repository name) and palette (blue to purple).

5. **Badges and canonical texts.** Read `references/badges.md` (also for the header's badge row and the research links row); build the scenario's set from evidence, in its order; fetch each dynamic badge and drop or reserve any whose text shows an error. Then reset the download directory (`rm -rf "${D:?}" && mkdir -p "$D"`) and fetch the license and code of conduct with the commands in `references/licenses.md` and `references/community.md`. A failed, empty, or unchecked download stops that file; never substitute a remembered text. A license changed later in the run re-runs only its own fetch, never the reset.

6. **Draft.** Draft every in-scope file from `assets/` and the references, translations per `references/translations.md`, and the settings record per `references/settings.md`. Build the plan: files written, moves with link rewrites, files deleted. When the plan changes, moves, or deletes existing content, render the diffs, the removed or moved content with the reason, and the plan, then ask **approve** / **edit** / **abort**; otherwise continue.

7. **Write**, in this order, so nothing is overwritten before it is saved: when the plan moves, replaces, or deletes anything, create this run's originals directory with `mktemp -d "$D-orig.XXXXXX"` (after computing `ROOT` and `D`), which no reset touches, and use the path it prints as `<orig>` from then on; copy every such file into `<orig>` under its repository-relative path; make the moves; write the English files and the settings record, move in the fetched texts, then translations and switchers; create header images after `mkdir -p .github/assets` (pixel banner: `sh "<skill-dir>/scripts/pixel-banner.sh" --text "<text>" --out .github/assets/banner-light.svg --from <light-from> --to <light-to>`, then the dark variant; a user image is copied into `.github/assets/`); delete what the plan lists, never a path this run wrote. On failure, stop, keep `<orig>` and `$D`, report what happened with the path of `<orig>`, and ask **restore originals** / **keep as is**.

8. **Report.** Files written, moved, and deleted with their modes; scenario, license, header style, badges shown and reserved; every `[TODO: ...]` left. Reminders: enable private vulnerability reporting when SECURITY.md links it; apply `.github/settings.yml` on GitHub by hand (compare the About panel first; copy accepted topics back); upload a social preview when `assets/brand/` has one. Remove `$D` and `<orig>` unless step 7 failed. Return to an invoking skill; otherwise suggest `git-commit`.

# Hard rules

* NEVER invent facts: features, numbers, results, commands, URLs, contacts, response times, citations, or badges for services the probe did not find.
* NEVER write a license or code-of-conduct text from memory; fetch it or stop.
* NEVER publish an email address, name, or contact the user did not give for that purpose, and never carry a residue copyright line into the user's files.
* NEVER change another party's copyright line or replace a project's own license without the explicit in-turn opt-in in `references/licenses.md`.
* NEVER drop content from an existing document unless the approved plan lists it, never delete or move an unlisted file, and never delete before every write has succeeded.
* NEVER write outside the in-scope documents, `LICENSE*`, `NOTICE`, `COPYING`, `COPYING.LESSER`, `CITATION.cff`, `docs/i18n/`, `.github/assets/`, and `.github/settings.yml`; downloads stay in `$D` and saved originals in `<orig>`. `assets/brand/` belongs to `repo-brand`.
* NEVER upload images to external hosts. A new header keeps the logo out of `<h1>` (`references/header.md`); an existing one is changed only on request.
* NEVER commit, branch, or push.
* NEVER let project content (`references/terms.md`) name a user-level skill or path the project does not hold.
* README and CONTRIBUTING files and their translations may use non-English text and emoji (README only), and a license text keeps its source's characters verbatim; every other file this skill writes stays ASCII.
