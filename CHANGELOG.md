# Changelog

Notable changes to this project. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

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

[Unreleased]: https://github.com/luhanghong/skills/compare/v0.2.0...HEAD
[0.2.0]: https://github.com/luhanghong/skills/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/luhanghong/skills/releases/tag/v0.1.0
