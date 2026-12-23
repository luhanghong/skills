# Contributing

<p><b>English</b> | <a href="docs/i18n/CONTRIBUTING.zh-CN.md">简体中文</a></p>

Thanks for helping improve these skills. This guide covers how to propose a
change and what it must satisfy before it is merged.

By taking part you agree to follow the [Code of Conduct](CODE_OF_CONDUCT.md).
Report security problems privately as described in [SECURITY.md](SECURITY.md),
never in a public issue.

## Ways to Contribute

- **Report a bug**: open an issue with the skill and version, your agent tool,
  what you asked, what happened, and what you expected.
- **Suggest a change**: open an issue first for a new skill or a change in
  what a skill does, so the approach is agreed before you write it.
- **Send a pull request**: fixes to skills, scripts, docs, and translations
  are welcome directly.

## Development Setup

> [!NOTE]
> Requires git 2.22 or later and a POSIX shell (Git Bash on Windows);
> `shellcheck` for linting.

```sh
git clone https://github.com/<you>/skills.git   # your fork
cd skills
git config commit.template .gitmessage
sh scripts/check.sh
```

To try a change, install your clone with `npx skills add .` from its root, or
in Claude Code with `/plugin marketplace add <path to the clone>`, and give
the agent a request the skill should handle.

## Workflow

1. Fork the repository and create a short-lived branch off `main`, named
   `<type>/<short-desc>` (for example `bugfix/merge-message`; the types are in
   `.gitmessage`, Branch Types).
2. Commit one logical change at a time. Use the `.gitmessage` format,
   `<type>(<scope>): <subject>`, with the skill as the scope.
3. Open a pull request against `main`. Give it a title in the same format:
   the pull request is squashed into one commit with that title.
4. CI must pass and the maintainer must approve before it is merged. Split
   unrelated changes into separate pull requests.

## Change Rules

- **Skill authoring**: follow [`AGENTS.md`](AGENTS.md) (Skill authoring).
  `scripts/check.sh` enforces much of it.
- **Test the behavior**: run the changed skill in at least one agent tool and
  say in the pull request what you asked and what it did.
- **Shared terms**: edit `shared/`, never a skill's `references/terms.md`
  copy, then run `scripts/sync-shared.sh`.
- **Plugins**: list a new skill in `.claude-plugin/marketplace.json`, and use
  or run only skills of the same plugin.
- **Docs move with the change**: update README, `CHANGELOG.md` (Unreleased),
  and the translations in `docs/i18n/` in the same pull request. If you do
  not write Chinese, say so and the maintainer will update those files.
- **AI-assisted work** is welcome; you are responsible for what you submit,
  so read and test it first.

## Before You Open a Pull Request

- [ ] `sh scripts/check.sh` prints `all checks passed`.
- [ ] `shellcheck -s sh -S warning scripts/*.sh skills/*/scripts/*.sh` reports nothing.
- [ ] Docs and translations match the change.

## License

Contributions are accepted under the repository's [MIT license](LICENSE).
