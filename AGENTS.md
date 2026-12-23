# Agent Instructions

Instructions for every AI agent tool working in this repository. This file is
the single source of instructions; `CLAUDE.md` only imports it.

## Project

skills is a set of everyday engineering skills in the open Agent Skills format
(https://agentskills.io), grouped by topic into plugins. The skills run under any agent tool that reads the format,
such as Claude Code, Codex, Gemini CLI, and OpenCode.

## Commands

- `sh scripts/check.sh`: validate the skill set (frontmatter, sizes, the
  shared terms line, ASCII, reference contents lists, script syntax, shared
  copies in sync, assets free of user-level names), the plugin lists, and the
  root git files against `skills/repo-init/assets/`. Run it before every
  commit; CI runs it too.
- `sh scripts/sync-shared.sh`: copy `shared/*` into every skill's
  `references/`. Run it after editing anything in `shared/`.
- `sh scripts/deps.sh <skill...>`: list a skill and what it depends on.
- `shellcheck -s sh -S warning scripts/*.sh skills/*/scripts/*.sh`: lint, as
  CI does.
- `uv run assets/brand/scripts/build.py`: rebuild the brand files after
  changing their inputs (`assets/brand/README.md`, Rebuild); CI runs it with
  `--check`.

The scripts in `scripts/` are POSIX `sh` (Git Bash on Windows). Run them from any
directory; they locate the repository from their own path.

## Layout

```
skills/<name>/SKILL.md            the skills, one directory each
shared/                           sources copied into every references/
.claude-plugin/marketplace.json   the plugins and their skills
scripts/                          maintenance scripts
assets/brand/                     logo files, their generator, and the guide
.github/                          CI, templates, recorded settings
```

- `skills/` is flat, so sibling paths work however the skills are installed.
  Plugins group them only in `marketplace.json`, by name prefix: `git-*` in
  `git-skills`, `hf-*` in `hf-skills`, `repo-*` in `repo-skills`. Their
  source is `./skills`, so installing one copies no other repository files.
- `skills/*/references/terms.md` files are generated from `shared/terms.md`.
  Never edit a copy; edit the source and run `scripts/sync-shared.sh`.

## Conventions

- Commits and branches follow `.gitmessage`: `github-flow`, branch names per
  Variant C. Every change reaches `main` through a pull request, which lands
  as one squash commit titled like the pull request.
- Repository files are English and ASCII only; `scripts/check.sh` enforces
  this for skills. The exceptions are `README.md`, `CONTRIBUTING.md`, and
  their translations in `docs/i18n/<NAME>.<locale>.md`. Each translation
  changes in the same change set as its English file.
- `.github/settings.yml` and `.github/rulesets/*.json` are records GitHub
  does not read: change the file first, then apply it on GitHub by hand; copy
  a change made on GitHub back into the file.
- Never hardcode a user name, machine path, or tool path in a skill.
- When a change makes a doc inaccurate, fix the doc in the same change set. A
  change users notice gets a line under Unreleased in `CHANGELOG.md`.

## Releases

The whole set shares one version, `vX.Y.Z`. Renaming or removing a skill, or
changing what a skill does without asking, is a breaking change; before 1.0.0
it raises the minor version.

1. In a pull request, rename the Unreleased section of `CHANGELOG.md` to the
   version and date, add a new empty one, and update the links at the end.
2. After it lands, tag that commit on `main` with an annotated tag and push
   the tag.
3. Publish a GitHub release from the tag with the section as its notes.

The `protect-tags` ruleset forbids moving or deleting a `v*` tag: fix a bad
release with a new version.

## Skill authoring

Skills must run under any agent tool, so they follow these rules:

- Frontmatter requires `name` and `description`. The only optional field
  allowed is `compatibility` (Agent Skills specification, at most 500
  characters), for environment needs such as network access or an installed
  program. Frontmatter must be valid YAML: quote a value, or use a block
  scalar such as `>-`, when it contains `: `.
- The description is written in the third person ("Creates ...") and says
  what the skill does, when to use it (the user's trigger phrases), and
  which sibling to use instead where two could match. Gate and policy
  detail stays in the body. It contains no `<` or `>`: Anthropic's skill
  upload rejects them.
- Size follows the Agent Skills specification: `name` at most 64
  characters and equal to its directory name, `description` at most 1024
  characters and about 100 tokens, and SKILL.md under 500 lines with a body
  under 5000 tokens. Keep each body under 4500 tokens as the o200k
  tokenizer counts them, since other tokenizers count more (check.sh does
  not measure tokens). Move detail an agent needs only at one step into
  `references/`, and name the file at that step; gates and Hard rules stay
  in SKILL.md.
- References are one level deep: a reference does not send the agent to a
  second reference; when a step needs two files, SKILL.md names both. A
  reference over 100 lines starts, after its title, with a `## Contents`
  list of its sections. The reasons behind a design live in
  `references/rationale.md`, read when the user asks why, never in
  SKILL.md.
- A multi-line program the agent must run unchanged is a script in
  `scripts/` (POSIX `sh`, `set -eu`, a usage comment, errors on stderr,
  documented exit codes), run as `sh "<skill-dir>/scripts/<name>.sh"`.
- State facts without time-relative words ("now", "currently", a month and
  year); name the version a version-dependent fact holds for.
- Skills need git 2.22 or later and a POSIX shell.
- Every SKILL.md begins its Procedure with this line: "Terms such as choice
  question, independent reads, invoke, and suggest follow
  `references/terms.md`; in a non-interactive session every gate ends this
  skill." The terms themselves live in `shared/terms.md`; extend them there.
- Name capabilities as `shared/terms.md` defines them, never a specific
  tool's feature or tool names.
- A skill may use another skill's file only through a path relative to its
  own directory (`` `../<skill>/...` ``), and may run another skill only by
  writing invoke `` `<skill>` ``. Write both forms exactly so, in
  backticks: `scripts/deps.sh` finds dependencies by these patterns.
- Each plugin installs alone, so a skill uses or runs only skills of its own
  plugin; naming a skill of another plugin with suggest is fine.
  `scripts/check.sh` enforces this. `git-commit` and `hf-upload` therefore
  each carry the sensitive-content rules; change both copies together.
- Files a skill writes into projects live in its `assets/` directory, named
  without a leading dot and never as an instruction file (`gitignore`,
  `agents-md.md`), so they neither act as git files nor load as agent
  instructions inside this repository. `skills/repo-init/assets/` is
  canonical for the baseline git files; this repository's own
  `.gitattributes`, `.gitmessage`, and `.gitignore` are instances of it, and
  `scripts/check.sh` checks that they stay in step.
- Whatever a skill leaves in a project (files, drafted text, commit, merge,
  and tag messages) is project content as `shared/terms.md` defines it: it
  names a skill only when the project tracks that skill, and the agent home
  or another user-level path only when the project's files are about it,
  so a project on a machine with this set installed carries nothing
  user-level. The skills that write project text have a Hard rule citing
  it, and `scripts/check.sh` fails when an asset names a skill of the set
  or `~/.agents`.
- A skill does not assume it lives in the repository it works on. Paths to
  its own files resolve against the skill directory; paths to the project's
  files (`.gitmessage`, `AGENTS.md`) resolve against the project's toplevel.
