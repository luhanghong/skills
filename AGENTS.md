# Agent Instructions

Instructions for every AI agent tool working in this repository. This file is
the single source of instructions; `CLAUDE.md` only imports it.

## Project

skills is a set of everyday engineering skills in the open Agent Skills format
(https://agentskills.io), grouped by topic into plugins. The skills run under any agent tool that reads the format,
such as Claude Code, Codex, Gemini CLI, and OpenCode.

## Commands

- `sh scripts/check.sh`: validate the skill set (frontmatter, sizes,
  ASCII, reference contents lists, script syntax, the two copies of the secret
  scanner, assets free of user-level names), the plugin lists, and the root
  git files against `skills/repo-init/assets/`. Run it before every
  commit; CI runs it too.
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
.claude-plugin/marketplace.json   the plugins and their skills
scripts/                          maintenance scripts
assets/brand/                     logo files, their generator, and the guide
.github/                          CI, templates, recorded settings
```

- `skills/` is flat, so sibling paths work however the skills are installed.
  Plugins group them only in `marketplace.json`, by name prefix: `git-*` and
  `github-*` in `git-skills`, `hf-*` in `hf-skills`, `repo-*` in `repo-skills`,
  `task-*` in `task-skills`. Their source is `./skills`, so installing one
  copies no other repository files.

## Conventions

- GitHub flow: every change reaches `main` through a pull request, which lands
  as a merge commit titled like the pull request. All its commits stay in the
  history of `main`, so tidy the branch before review.
- Commit messages and pull request titles follow
  [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/), with
  the skill as the scope. Branch names follow
  [Conventional Branch](https://conventionalbranch.org/).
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
changing what a skill does without asking the user first, is a breaking change;
before 1.0.0 it raises the minor version.

1. In a pull request, rename the Unreleased section of `CHANGELOG.md` to the
   version and date, add a new empty one, and update the links at the end.
2. After it lands, tag its merge commit on `main` with an annotated tag and push
   the tag.
3. Publish a GitHub release from the tag with the section as its notes.

The `protect-tags` ruleset forbids moving or deleting a `v*` tag: fix a bad
release with a new version.

## Skill authoring

Write for a capable model. A skill holds what the agent would get wrong
without it; everything else costs context and crowds out judgment.

- **Keep** the decisions this set makes (names, formats, defaults), the
  moments that need the user's consent, and facts that surprise: a flag that
  silently loses a file, a service that reports errors as success.
- **Leave out** what the agent knows, such as ordinary git usage, how to ask a
  question, or how to phrase an error, and steps whose order does not matter.
- **Give the reason** with a rule, in the same sentence, so the agent can judge
  a case the rule did not foresee. State each rule once, where it applies.
- **Be exact only where it is fragile**: a command with a non-obvious flag, a
  destructive step, a required format. Elsewhere, state the goal.
- **Before adding a rule**, name the failure it prevents. When a model stops
  making that mistake, remove the rule.

A gate is worth its interruption when the action is hard to undo, reaches
other people, or goes beyond the request. Say what the answer must name, and
stop when the user cannot answer. Everything else runs, and the report gives
the undo.

Format:

- Frontmatter holds `name`, `description`, and, for real environment needs,
  `compatibility`. It must be valid YAML: use a block scalar such as `>-` for a
  value that contains `: `.
- The description says in the third person what the skill does, when to use it
  (the user's phrases), and which sibling to use instead. About 100 tokens,
  without `<` or `>`, which Anthropic's skill upload rejects.
- Aim for a SKILL.md body under 1000 tokens. Move what only some runs need into
  `references/`, one level deep, and say when to read it. A reference over 100
  lines starts with a `## Contents` list.
- Bundle a script in `scripts/` when the agent would otherwise rebuild the same
  tricky logic on each run: POSIX `sh`, `set -eu`, a usage comment, documented
  exit codes.
- The skills run under any agent tool, so depend on no tool's own features, and
  name a tool only for a fact about which files it reads. They need git 2.22 or
  later.
- State facts without time-relative words, and name the version a
  version-dependent fact holds for.

Boundaries:

- A skill reaches another only as `` `../<skill>/...` `` for a file or invoke
  `` `<skill>` `` to run it, written exactly so, because `scripts/deps.sh` reads
  these patterns. Both stay within a plugin, since each plugin installs alone;
  suggesting a skill of another plugin is fine. For that reason `git-commit`
  and `hf-upload` each carry `scan-secrets.sh`; change both copies together.
- What a skill leaves in a project (files, commit and tag messages) names no
  skill or user-level path the project does not hold, so that it reads the same
  on any machine.
- Files a skill writes into projects live in its `assets/`, without a leading
  dot and never as an instruction file, so they have no effect here.
  `skills/repo-init/assets/` is canonical for the baseline git files, and this
  repository's own copies stay in step with it.
- Paths to a skill's own files resolve against its directory; paths to the
  project's files, against the project's toplevel.
