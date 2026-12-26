# Contributing

<p><b>English</b> | <a href="docs/i18n/CONTRIBUTING.<locale>.md"><endonym></a></p>

Thanks for helping improve <Project Name>. This guide covers how to propose a
change and what a change must satisfy before it is merged.

By taking part you agree to follow the [Code of Conduct](CODE_OF_CONDUCT.md).
Report security problems privately as described in [SECURITY.md](SECURITY.md),
never in a public issue.

## Ways to Contribute

- **Report a bug**: open an issue with what you ran, what you expected, what
  happened, and <the versions and environment that matter here>.
- **Suggest a change**: open an issue first for anything larger than a small
  fix, so the approach can be agreed before you write it.
- **Send a pull request**: <which kinds of change are welcome>.
- **Ask a question**: <Discussions, chat, or the issue tracker>.

## Development Setup

> [!NOTE]
> Requires <prerequisites, with versions>.

```bash
<clone and setup commands>
<test command>
```

## Workflow

1. Fork the repository and clone your fork.
2. Create a short-lived branch off `<base branch>`, named per <the project's
   convention, such as [Conventional Branch](https://conventionalbranch.org/)>.
3. Commit one logical change per commit, with a message in <the project's
   format, such as
   [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/)>.
4. Push to your fork and open a pull request against `<base branch>`. Describe
   what changed and why, and link the issue it resolves.

## Change Rules

- **Style**: <formatter and linter, with the command>.
- **Tests**: <what must be added or pass>.
- **Docs move with the change**: when a change makes a doc inaccurate, fix it
  in the same pull request, translations included.
- <rules from AGENTS.md that contributors must follow>

## Before You Open a Pull Request

- [ ] `<test command>` passes.
- [ ] `<lint command>` reports nothing.
- [ ] Docs and translations match the change.
- [ ] Commit messages follow <the convention>.

## License

Contributions are accepted under the repository's [<license name>](LICENSE).
