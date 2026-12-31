# Changelog

Notable changes to this project. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.10.1] - 2026-12-31

### Changed

- This repository's own `CLAUDE.md` is a regular file that imports `AGENTS.md`,
  no longer a symbolic link, so a checkout without links keeps the
  instructions. No skill changes.

## [0.10.0] - 2026-12-31

### Changed

- `repo-init` writes `CLAUDE.md` as a regular file with the `@AGENTS.md` import
  line again, instead of a symbolic link, which a Windows checkout can turn
  into a text file without the instructions. It still leaves a working link
  between the two as it is, and offers to replace one that was checked out as a
  text file.

### Fixed

- `repo-init` no longer says that Claude Code does not read `AGENTS.md`: it
  does since 2.1.277, where the project has no `CLAUDE.md`.

## [0.9.0] - 2026-12-31

### Changed

- `repo-init` creates `CLAUDE.md` as a symbolic link to `AGENTS.md` and leaves
  an existing link between the two as it is. It writes the `@AGENTS.md` import
  line only where links are not permitted or the project has instructions for
  Claude Code alone.

## [0.8.0] - 2026-12-28

### Changed

- `github-ruleset` works on the live rulesets alone. It no longer writes
  `.github/rulesets/`, which GitHub does not read, and takes its undo from the
  ruleset history GitHub keeps.
- `repo-docs` sets the About panel on GitHub after one confirmation, and no
  longer writes `.github/settings.yml`.
- `repo-init` no longer mentions either file in the `AGENTS.md` it writes.

### Fixed

- `github-issue` no longer adds a contact link for vulnerabilities where GitHub
  already shows its own.

## [0.7.0] - 2026-12-28

### Added

- `github-issue` files, triages, splits, closes, and reopens GitHub issues by
  the repository's own forms and conventions, and builds its issue templates.
  It asks before every write; for a repository the user cannot push to, it
  gives a prefilled link to the form instead.

### Changed

- `repo-docs` suggests `github-issue` for issue templates.

## [0.6.1] - 2026-12-27

### Changed

- `github-ruleset` checks each rule against the repository before it asks: that
  every required check reports on every pull request, that every approval can be
  given, and that no pattern catches a tag that has to move. After applying, it
  compares what is live, tags included, with what was approved.
- `github-ruleset` protects only full version tags such as `v1.2.3` by default,
  so that moving tags such as `v2` stay free.

## [0.6.0] - 2026-12-27

### Added

- `github-ruleset` protects branches and release tags with GitHub rulesets that
  fit the repository and the OpenSSF and SLSA standards, records them in
  `.github/rulesets/`, and applies them after one confirmation.

### Changed

- `repo-init` no longer offers a ruleset file for `main`; it suggests
  `github-ruleset` instead. A repository with one maintainer now gets a pull
  request rule with 0 approvals and no bypass, so that failing checks also block
  its administrator.

## [0.5.0] - 2026-12-27

### Added

- `github-release` releases a version on GitHub, from the version number and
  the changelog to the tag and the published release, after one question. The
  commits, pull requests, and notes carry no AI attribution unless asked.
- `github-pr` merges a pull request on request. It bypasses a missing approval
  only when the repository lets maintainers merge their own pull requests, or
  after asking.

### Changed

- `git-tag` does not ask again before it pushes a tag when the user has already
  approved that version and its notes.

## [0.4.0] - 2026-12-26

### Added

- `github-pr` opens a GitHub pull request, or updates the title and
  description of an open one, without AI attribution unless asked.

### Changed

- **Breaking**: the git skills no longer depend on a `.gitmessage` file. They
  follow the branching model and formats the repository records in `AGENTS.md`
  or its contributing guide, and otherwise use Conventional Commits and
  Conventional Branch. To migrate, state the branching model in `AGENTS.md`;
  when you delete `.gitmessage`, also run `git config --unset commit.template`
  in every clone, or `git commit` fails when it opens the editor.
- **Breaking**: `git-branch` replaces `git-branch-create` and
  `git-branch-delete`.
- The default commit types are the eleven of commitlint's conventional preset.
  `merge`, `deps`, `config`, `env`, `ui`, and `security` are gone, and
  `git-merge` keeps git's own `Merge branch` title.
- Commit bodies are free-form and wrapped at 72 columns. A breaking change is
  marked with `!` and a `BREAKING CHANGE` footer without being asked.
- `repo-init` ships a short `.gitignore` and adds the rules for the languages in
  use from GitHub's templates, so that it no longer hides files such as
  `tests/expected.out`.
- `repo-init` ships a short `.gitattributes`. Source archives now include
  `AGENTS.md` and the other development files.

### Removed

- `repo-init` no longer writes `.gitmessage` or sets `commit.template`.

## [0.3.0] - 2026-12-26

### Added

- `task-skills` plugin, for use before the work starts: `task-restate` says a
  request back and waits, `task-sharpen` rewrites a prompt, and `task-reframe`
  teaches the expert terms for a request.

## [0.2.2] - 2026-12-25

### Changed

- `hf-setup` creates a repo without asking again when the request settles the
  whole design and asks for the repo.
- `hf-download` checks the total size and the free disk space before a large
  download, and tries the other repo type after a 404.
- `hf-upload` asks about an id that resolves under no type, instead of treating
  it as a new repo.

### Fixed

- `hf-upload` reads a root `.gitignore` in the repo before it commits, because
  matching files are dropped without a warning, and compares the result with
  the plan.
- `hf-upload` names `upload_folder` for large folders on `huggingface_hub` 2.x,
  which no longer has `upload_large_folder`.
- `hf-download` explains the 401 of a private repo when logged out.
- The startup check of `hf-setup` accepts uppercase digests, as the fetch script
  does.
- `hf-setup` keeps a filled download directory from breaking a setuptools
  build.

## [0.2.1] - 2026-12-24

### Changed

- `repo-brand` asks to fix an ignore, LFS, or `export-ignore` rule that catches
  the brand files, and changes no link until it is fixed.
- `repo-brand` asks before an export replaces an existing file, and builds
  `favicon.ico` with any image tool at hand.
- The `repo-brand` config template exports app icons at 512 px only; the web
  icons have fixed names, sizes, and sources.

### Fixed

- `repo-brand` finds `export-ignore` rules, directory rules such as
  `assets/ export-ignore` included, which its check could miss.
- `repo-brand` keeps hand-made artwork when a kit moves up to the System level,
  and its generator contract takes every color from the tokens.
- The `repo-brand` token template no longer names a typeface.

## [0.2.0] - 2026-12-24

### Changed

- Every skill is rewritten for capable models: it keeps the decisions, the
  questions that need the user's consent, and the facts that surprise, and
  leaves the rest to the agent. The instructions are about 85 % shorter.
- `git-commit` and `hf-upload` scan for secrets with a script,
  `scan-secrets.sh`, instead of patterns the agent copies.
- `git-merge` resolves conflicts when the user asks for it.
- `git-push` asks before a force push drops commits of someone else, or ones
  that only the latest fetch brought in.
- `repo-docs` picks the closest README scenario itself and names it in the
  report, and writes `.github/settings.yml` only with the whole set of documents
  or on request.

### Removed

- The shared terms file, the rationale files, and the helper scripts whose work
  the agent does directly.
- The check in `repo-init` that finds and repairs damaged skills links.

## [0.1.0] - 2026-12-23

### Added

- `git-skills` plugin: `git-branch-create`, `git-branch-delete`,
  `git-commit`, `git-fetch`, `git-merge`, `git-pull`, `git-push`, and
  `git-tag`.
- `hf-skills` plugin: `hf-setup`, `hf-upload`, and `hf-download`.
- `repo-skills` plugin: `repo-init`, `repo-docs`, `repo-brand`, and
  `repo-env-py`.

[Unreleased]: https://github.com/luhanghong/skills/compare/v0.10.1...HEAD
[0.10.1]: https://github.com/luhanghong/skills/compare/v0.10.0...v0.10.1
[0.10.0]: https://github.com/luhanghong/skills/compare/v0.9.0...v0.10.0
[0.9.0]: https://github.com/luhanghong/skills/compare/v0.8.0...v0.9.0
[0.8.0]: https://github.com/luhanghong/skills/compare/v0.7.0...v0.8.0
[0.7.0]: https://github.com/luhanghong/skills/compare/v0.6.1...v0.7.0
[0.6.1]: https://github.com/luhanghong/skills/compare/v0.6.0...v0.6.1
[0.6.0]: https://github.com/luhanghong/skills/compare/v0.5.0...v0.6.0
[0.5.0]: https://github.com/luhanghong/skills/compare/v0.4.0...v0.5.0
[0.4.0]: https://github.com/luhanghong/skills/compare/v0.3.0...v0.4.0
[0.3.0]: https://github.com/luhanghong/skills/compare/v0.2.2...v0.3.0
[0.2.2]: https://github.com/luhanghong/skills/compare/v0.2.1...v0.2.2
[0.2.1]: https://github.com/luhanghong/skills/compare/v0.2.0...v0.2.1
[0.2.0]: https://github.com/luhanghong/skills/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/luhanghong/skills/releases/tag/v0.1.0
