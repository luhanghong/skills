---
name: repo-init
description: >-
  Bootstraps a repository in any directory, empty or existing: git init or a detached template clone, the baseline git files, AGENTS.md with the branching model and commit conventions, and CLAUDE.md, then offers scaffolding and hand-offs to repo-brand, repo-docs, and repo-env-py. Use for "set up this repo", "initialize a new project", "add our git conventions here", or a first session in a fresh directory.
compatibility: Requires git 2.22 or later and a POSIX shell (Git Bash on Windows).
---

# Set up a repository

Look at what exists, then fill the gaps. Adding a missing file or an unset local setting needs no question; the report lists it with its undo. Existing files stay as they are, apart from the edits named here.

Stop when `git rev-parse --show-prefix` prints something, because the directory then lies inside another repository, and never initialize the home directory or a filesystem root.

## Where the history comes from

* **No repository**: `git init -b main`, or before git 2.28 `git init` and `git symbolic-ref HEAD refs/heads/main`.
* **The project's own history**: leave it.
* **A clone of a template or starter** (the user says so, or `https://api.github.com/repos/<owner>/<repo>` reports `"is_template": true`): ask which applies.
  * **Fresh start** deletes `.git` and initializes again. This is the one irreversible step, so the question lists what would be lost: local-only commits, stashes, linked worktrees, and what `sh "<this skill's directory>/scripts/provenance-evidence.sh"` prints (branch and tag names origin lacks, submodule repositories inside `.git`). Without an answer, stop. Where symlinks are off, restage the skills adapter below and a linked `CLAUDE.md` the same way afterwards, since the old index held their link mode.
  * **Keep history** renames the remote to `template`, which frees `origin`.
  * **This is the template**: keep everything, and leave the branching model unrecorded, since every copy would inherit it.

  After the first two, the template's name in README, LICENSE, and other documents is residue. Pass it to `repo-docs` as such.

## Baseline

Copy what is missing from this skill's `assets/`:

| Asset | Target | Fill in |
|---|---|---|
| `gitattributes` | `.gitattributes` | |
| `gitignore` | `.gitignore` | the languages in use, see below |
| `agents-md.md` | `AGENTS.md` | the `[TODO: ...]` lines, only with known facts; leave out the Conventions about files the project neither has nor gets in this run |
| none | `CLAUDE.md` | the single line `@AGENTS.md`, see below |

**Languages in `.gitignore`.** The asset holds only what every project ignores. For each language or framework the project uses, append the rules from the template GitHub maintains (`https://raw.githubusercontent.com/github/gitignore/main/<Name>.gitignore`, such as `Python` or `Node`) under a heading with its name; offline, write the few rules you are sure of. A rule that hides a file the project needs loses it silently, so leave out what the project does not produce, and check broad names: `lib/` in the Python template also hides a source directory called `lib`. In a directory that already held files, report what the result hides (`git status --ignored`).

**`CLAUDE.md`.** Claude Code before 2.1.277 does not read `AGENTS.md`, and later versions skip it by default where a `CLAUDE.md` exists. The import line works in all of them, with one limit to report when the project has subprojects: a session started in a subdirectory loads the root import only after the user approves it. Do not link the two instead: where git checks links out as text files, as on Windows by default, Claude Code would read only the file name.

If the two are already one file through a symbolic link, in either direction, leave it: a line written to the link lands in `AGENTS.md`. This includes a link whose target is still missing.

A `CLAUDE.md` link checked out as a text file (`git ls-files -s` shows mode 120000) gives Claude Code no instructions in this checkout, so report it and offer to replace it with the import line. Run `git rm --cached CLAUDE.md` before adding the new file, because git otherwise keeps the link mode and other checkouts get a broken link.

If any other existing `CLAUDE.md` does not import `AGENTS.md`, offer to add the line.

**Skills adapter.** Claude Code reads project skills only from `.claude/skills`. When the project has `.agents/skills` and no `.claude/skills`, link it. If `.claude/skills` exists, leave it and report it when it is not this link, since `ln` would put a second link inside it:

```
mkdir -p .claude && MSYS=winsymlinks:nativestrict ln -s ../.agents/skills .claude/skills
```

Without that `MSYS` value, Git Bash silently copies the directory. Where links are not permitted, write `../.agents/skills` to the file without a newline and stage it as a link, so other checkouts get a real one: `git update-index --add --cacheinfo "120000,$(git hash-object -w .claude/skills),.claude/skills"`. When you create the link, add `/.claude/skills symlink=dir` to `.gitattributes`: Windows links are typed and git records no type.

## Questions

Ask in one round, leaving out what the conversation settled or what does not apply:

* **Branching model**: trunk-based (commit directly to `main`; one maintainer), GitHub flow (every change through a pull request), or git-flow (`develop` plus releases; several supported versions). Record the answer as the sentence in `AGENTS.md`, Conventions, with anything that departs from the named conventions. Do not pick for the user, and without an answer leave the line out: agents then ask before they commit to `main`.
* **Scaffolding**: `docs/`, `config/`, `scripts/`; a git-ignored area for cloned reference repositories (`references-readme.md` and `references-gitignore` from `assets/`, as `references/README.md` and `references/.gitignore`); the `origin` remote.
* **Hand-offs**: brand assets (invoke `repo-brand`), documents (invoke `repo-docs`), a Python environment (invoke `repo-env-py`). Run them in that order, so the README can use the brand files, and pass on what is already decided.

Create nothing that was not chosen, and do not commit, push, or change settings on GitHub.

## Report

What was found, written, and recorded, each with its undo. Then suggest `git-commit` for the first commit and, under git-flow, `git branch develop` after it. When origin is or will be on GitHub, also suggest `github-ruleset`, since nothing protects `main` until a ruleset exists.
