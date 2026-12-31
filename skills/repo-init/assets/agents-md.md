# Agent Instructions

Instructions for every AI agent tool working in this repository. This file is
the single source of instructions; a tool-specific file such as `CLAUDE.md`
only points to it.

## Project

[TODO: project name and one-line description]

## Commands

[TODO: build, test, and run commands, once established]

## Conventions

- [TODO: branching model, one sentence: "GitHub flow: every change reaches
  `main` through a pull request." or "Trunk-based: commit directly to
  `main`."]
- Commit messages follow [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/)
  and branch names follow [Conventional Branch](https://conventionalbranch.org/).
- `README.md` and `CONTRIBUTING.md` are canonical English; each translation
  in `docs/i18n/<NAME>.<locale>.md` changes in the same change set.
- When a change makes a doc inaccurate, fix the doc in the same change set.

## Layout

- `AGENTS.md` (this file): instructions. Tools that do not read it get a
  thin adapter that imports it, never a copy.
- `.agents/skills/<name>/SKILL.md`: project-specific skills, when the
  project has any. A tool that reads skills only from its own directory
  gets a relative link, `.<tool>/skills -> ../.agents/skills`.
