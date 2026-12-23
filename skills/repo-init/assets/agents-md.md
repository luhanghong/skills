# Agent Instructions

Instructions for every AI agent tool working in this repository. This file is
the single source of instructions; a tool-specific file such as `CLAUDE.md`
only imports it.

## Project

[TODO: project name and one-line description]

## Commands

[TODO: build, test, and run commands, once established]

## Conventions

- Commits and branches follow `.gitmessage` (see its `Workflow:` and
  `Adopted:` lines).
- `README.md` and `CONTRIBUTING.md` are canonical English; each translation
  in `docs/i18n/<NAME>.<locale>.md` changes in the same change set.
- `.github/settings.yml` (the GitHub About panel) and
  `.github/rulesets/*.json` (GitHub rulesets) are records GitHub does not
  read: change the file first, then apply it on GitHub by hand; copy a
  change made on GitHub back into the file.
- When a change makes a doc inaccurate, fix the doc in the same change set.

## Layout

- `AGENTS.md` (this file): instructions. Tools that do not read it get a
  thin adapter that imports it, never a copy.
- `.agents/skills/<name>/SKILL.md`: project-specific skills, when the
  project has any. A tool that reads skills only from its own directory
  gets a relative link, `.<tool>/skills -> ../.agents/skills`.
