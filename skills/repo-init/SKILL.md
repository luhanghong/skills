---
name: repo-init
description: >-
  Bootstraps a repository in any directory, empty or existing: git init or a detached template clone, the baseline git files, AGENTS.md, and CLAUDE.md, commit.template, and the workflow and branch-naming variants, then offers scaffolding and hand-offs to repo-brand, repo-docs, and repo-env-py. Use for "set up this repo", "initialize a new project", "add our git conventions here", or a first session in a fresh directory.
compatibility: Requires git 2.22 or later and a POSIX shell (Git Bash on Windows).
---

# Set up a repository

Look at what exists, then fill the gaps. Adding a missing file or an unset local setting needs no question; the report lists it with its undo. Existing files stay as they are, apart from the edits named here.

Stop when `git rev-parse --show-prefix` prints something, because the directory then lies inside another repository, and never initialize the home directory or a filesystem root.

## Where the history comes from

* **No repository**: `git init -b main`, or before git 2.28 `git init` and `git symbolic-ref HEAD refs/heads/main`.
* **The project's own history**: leave it.
* **A clone of a template or starter** (the user says so, or `https://api.github.com/repos/<owner>/<repo>` reports `"is_template": true`): ask which applies.
  * **Fresh start** deletes `.git` and initializes again. This is the one irreversible step, so the question lists what would be lost: local-only commits, stashes, linked worktrees, and what `sh "<this skill's directory>/scripts/provenance-evidence.sh"` prints (branch and tag names origin lacks, submodule repositories inside `.git`). Without an answer, stop. Where symlinks are off, restage the skills adapter below afterwards, since the old index held its link mode.
  * **Keep history** renames the remote to `template`, which frees `origin`.
  * **This is the template**: keep everything, and leave the variant lines unrecorded, since every copy would inherit them.

  After the first two, the template's name in README, LICENSE, and other documents is residue. Pass it to `repo-docs` as such.

## Baseline

Copy what is missing from this skill's `assets/`:

| Asset | Target | Fill in |
|---|---|---|
| `gitmessage` | `.gitmessage` | the project name, from the manifest if there is one, else the directory |
| `gitattributes` | `.gitattributes` | |
| `gitignore` | `.gitignore` | |
| `agents-md.md` | `AGENTS.md` | the `[TODO: ...]` lines, only with known facts; leave out the Conventions about files the project neither has nor gets in this run |
| none | `CLAUDE.md` | the single line `@AGENTS.md`, since Claude Code does not read `AGENTS.md` |

Then set `git config commit.template .gitmessage` in this repository only; ask if it names another file. In a directory that already held files, report what the new `.gitignore` hides (`git status --ignored`), so nothing is missed in the first commit. If an existing `CLAUDE.md` does not import `AGENTS.md`, offer to add the line.

The shipped `.gitattributes` keeps development files out of release archives with `export-ignore`. A template repository needs those lines commented out, because the files are its product.

**Skills adapter.** Claude Code reads project skills only from `.claude/skills`. When the project has `.agents/skills` and no `.claude/skills`, link it. If `.claude/skills` exists, leave it and report it when it is not this link, since `ln` would put a second link inside it:

```
mkdir -p .claude && MSYS=winsymlinks:nativestrict ln -s ../.agents/skills .claude/skills
```

Without that `MSYS` value, Git Bash silently copies the directory. Where links are not permitted, write `../.agents/skills` to the file without a newline and stage it as a link, so other checkouts get a real one: `git update-index --add --cacheinfo "120000,$(git hash-object -w .claude/skills),.claude/skills"`.

## Questions

Ask in one round, leaving out what the conversation settled or what does not apply:

* **Workflow** (`git-flow`, `github-flow`, `trunk-solo`) and **branch naming** (A, B, C), with the tradeoffs from `.gitmessage` and no recommendation. Record the answers on its `Workflow:` and `Adopted:` lines, as in `Workflow: github-flow` and `Adopted: Variant C`. Do not pick for the user: the unrecorded state makes the git skills use the strictest rules.
* **Scaffolding**: `docs/`, `config/`, `scripts/`; a git-ignored area for cloned reference repositories (`references-readme.md` and `references-gitignore` from `assets/`, as `references/README.md` and `references/.gitignore`); protection for `main` on GitHub (read `references/main-protection.md`); the `origin` remote.
* **Hand-offs**: brand assets (invoke `repo-brand`), documents (invoke `repo-docs`), a Python environment (invoke `repo-env-py`). Run them in that order, so the README can use the brand files, and pass on what is already decided.

Create nothing that was not chosen, and do not commit, push, or change settings on GitHub.

## Report

What was found, written, and recorded, each with its undo. Then suggest `git-commit` for the first commit and, under `git-flow`, `git branch develop` after it.
