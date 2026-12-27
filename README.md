<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/brand/svg/lockup/lockup-horizontal-dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="assets/brand/svg/lockup/lockup-horizontal-light.svg">
  <img alt="skills" src="assets/brand/svg/lockup/lockup-horizontal-light.svg" width="340">
</picture>

<p><b>Everyday engineering skills for any coding agent</b></p>

<p>
  <a href="LICENSE"><img alt="License" src="https://img.shields.io/badge/license-MIT-blue"></a>
  <a href="https://github.com/luhanghong/skills/releases"><img alt="Release" src="https://img.shields.io/github/v/release/luhanghong/skills"></a>
  <a href="https://github.com/luhanghong/skills/actions/workflows/check.yml"><img alt="check" src="https://github.com/luhanghong/skills/actions/workflows/check.yml/badge.svg?branch=main"></a>
  <a href="https://github.com/luhanghong/skills/commits/main"><img alt="Last commit" src="https://img.shields.io/github/last-commit/luhanghong/skills"></a>
  <a href="https://agentskills.io"><img alt="Agent Skills" src="https://img.shields.io/badge/Agent%20Skills-open%20format-8250df"></a>
  <a href="#-quick-start"><img alt="Claude Code plugins" src="https://img.shields.io/badge/Claude%20Code-plugins-D97757?logo=claude&logoColor=white"></a>
  <a href="CONTRIBUTING.md"><img alt="PRs welcome" src="https://img.shields.io/badge/PRs-welcome-brightgreen"></a>
  <a href="https://www.conventionalcommits.org"><img alt="Conventional Commits" src="https://img.shields.io/badge/Conventional%20Commits-1.0.0-FE5196?logo=conventionalcommits&logoColor=white"></a>
  <!-- Reserved badge: uncomment once skills.sh lists this repository.
  <a href="https://skills.sh/luhanghong/skills"><img alt="skills.sh" src="https://skills.sh/b/luhanghong/skills"></a>
  -->
</p>

<p>🌐 <b>English</b> | <a href="docs/i18n/README.zh-CN.md">简体中文</a></p>

</div>

Skills that let a coding agent handle the routine work around a codebase, from
committing by the repository's own rules to publishing model weights or
turning a bare directory into a documented repository. They use the open [Agent Skills](https://agentskills.io) format,
so the same files work in Claude Code, Codex, Gemini CLI, OpenCode, and other
tools that read it.

## ✨ Highlights

- 🛡️ **Asks when it matters**: a clear request runs without extra prompts;
  irreversible or unexpected steps, such as a push to a protected branch or an
  upload to a public repository, wait for your answer.
- 🧭 **Follows your repository**: the git skills keep to the branching model and
  formats the project records in `AGENTS.md` or its contributing guide, and
  otherwise use [Conventional Commits](https://www.conventionalcommits.org) and
  [Conventional Branch](https://conventionalbranch.org).
- 🔌 **Any agent tool**: plain Markdown and POSIX shell, with no tool-specific
  commands.
- 📦 **Independent groups**: skills come in groups by topic; install only the
  ones you need.

## 🚀 Quick Start

> [!NOTE]
> Requires git 2.22 or later and a POSIX shell (Git Bash on Windows). A skill
> that needs more, such as network access or Python, says so in its
> `compatibility` field.

**In one sentence**: send this to your coding agent. Add what you want, such as
"only the git skills" or "for this project only":

```text
Install the skills per the README at https://github.com/luhanghong/skills
```

**Any agent tool**, with the [skills CLI](https://github.com/vercel-labs/skills)
(needs Node.js):

```sh
npx skills add luhanghong/skills                     # choose skills and tools
npx skills add luhanghong/skills -y --skill "*"      # all skills
npx skills add luhanghong/skills -y --skill "hf-*"   # one group
```

With `-y`, skills go into the current project; add `-g` to have them in all your
projects.

**Claude Code**, as plugins; install the groups you want:

```text
/plugin marketplace add luhanghong/skills
/plugin install git-skills@luhanghong-skills
/plugin install hf-skills@luhanghong-skills
/plugin install repo-skills@luhanghong-skills
/plugin install task-skills@luhanghong-skills
```

Use either the CLI or the plugins in a given tool, or every skill is listed twice.

> [!TIP]
> Some skills use files of others in their group, so install a whole group
> rather than single skills.

## 💡 Usage

Ask in your own words; the agent picks the skill from its description.

| You say | Skill |
| --- | --- |
| "commit this" | `git-commit` |
| "start a branch for the login fix" | `git-branch` |
| "open an issue for this bug" | `github-issue` |
| "open a PR for this" | `github-pr` |
| "cut a new release" | `github-release` |
| "protect main and the release tags" | `github-ruleset` |
| "upload these weights to HF" | `hf-upload` |
| "set up this repo" | `repo-init` |
| "write a README" | `repo-docs` |
| "before you start, tell me what you think I want" | `task-restate` |

Most tools also run a skill by name, for example `/git-commit` in Claude Code
(`/git-skills:git-commit` when installed as a plugin).

## 🧩 Skills

### git-skills

| Skill | Purpose |
| --- | --- |
| [`git-branch`](skills/git-branch/SKILL.md) | Create a well-named branch from the right base, or delete branches after checking that nothing is lost |
| [`git-commit`](skills/git-commit/SKILL.md) | Scan for secrets, draft the message, and commit, splitting mixed changes |
| [`git-fetch`](skills/git-fetch/SKILL.md) | Refresh origin and report what is ahead and behind |
| [`git-merge`](skills/git-merge/SKILL.md) | Merge with a merge commit and a drafted message |
| [`git-pull`](skills/git-pull/SKILL.md) | Fast-forward a branch from origin |
| [`git-push`](skills/git-push/SKILL.md) | Push a branch, with checks for protected branches and force pushes |
| [`git-tag`](skills/git-tag/SKILL.md) | Create an annotated release tag, and push it on request |
| [`github-issue`](skills/github-issue/SKILL.md) | File, triage, split, and close GitHub issues by the repository's own forms, and build its issue templates |
| [`github-pr`](skills/github-pr/SKILL.md) | Open a GitHub pull request, update its title and description, or merge it |
| [`github-release`](skills/github-release/SKILL.md) | Release a version: number, changelog, tag, and GitHub release, after one confirmation |
| [`github-ruleset`](skills/github-ruleset/SKILL.md) | Protect branches and release tags with GitHub rulesets, and keep the recorded files and GitHub in step |

### hf-skills

| Skill | Purpose |
| --- | --- |
| [`hf-setup`](skills/hf-setup/SKILL.md) | Go from large local files to a Hugging Face repository, with pinned downloads in the consuming project |
| [`hf-upload`](skills/hf-upload/SKILL.md) | Add, replace, rename, and delete files in one atomic commit |
| [`hf-download`](skills/hf-download/SKILL.md) | Download files at a pinned commit |

### repo-skills

| Skill | Purpose |
| --- | --- |
| [`repo-init`](skills/repo-init/SKILL.md) | Turn a directory into a configured repository |
| [`repo-docs`](skills/repo-docs/SKILL.md) | Write README, CONTRIBUTING, LICENSE, and other front-page documents, with translations |
| [`repo-brand`](skills/repo-brand/SKILL.md) | Organize logos, icons, and social previews under `assets/brand/` |
| [`repo-env-py`](skills/repo-env-py/SKILL.md) | Create the Python environment the project declares (uv, venv, conda, or its own tool) |

### task-skills

These come before the work: they settle what to ask for and change no files.

| Skill | Purpose |
| --- | --- |
| [`task-restate`](skills/task-restate/SKILL.md) | Say back what you want and what is only inferred, then wait for your answer |
| [`task-sharpen`](skills/task-sharpen/SKILL.md) | Rewrite a prompt to ask for a deeper result, not a bigger task |
| [`task-reframe`](skills/task-reframe/SKILL.md) | Teach the expert terms for what you are building, with sources, and rewrite your request in them |

## 📚 Documentation

| Topic | Where |
| --- | --- |
| What changed in each version | [`CHANGELOG.md`](CHANGELOG.md) |
| Layout, commands, and skill authoring rules | [`AGENTS.md`](AGENTS.md) |
| Branches, commits, and pull requests | [`CONTRIBUTING.md`](CONTRIBUTING.md) |

## 🤝 Contributing

Bug reports, proposals, and pull requests are welcome; see the
[Contributing guide](CONTRIBUTING.md).

## ⚖️ Legal

- **License**: [MIT](LICENSE)
- **Code of Conduct**: [Contributor Covenant 3.0](CODE_OF_CONDUCT.md)
- **Security**: report problems privately as described in [SECURITY.md](SECURITY.md)
- **Fonts**: the files in `assets/brand/fonts/` are under the [SIL Open Font License 1.1](assets/brand/fonts/OFL.txt)

## ⭐ Star History

<a href="https://www.star-history.com/#luhanghong/skills&Date">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=luhanghong/skills&type=Date&theme=dark">
    <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/svg?repos=luhanghong/skills&type=Date">
    <img alt="Star History Chart" src="https://api.star-history.com/svg?repos=luhanghong/skills&type=Date" width="600">
  </picture>
</a>
