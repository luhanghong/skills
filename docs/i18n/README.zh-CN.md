<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../assets/brand/svg/lockup/lockup-horizontal-dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="../../assets/brand/svg/lockup/lockup-horizontal-light.svg">
  <img alt="skills" src="../../assets/brand/svg/lockup/lockup-horizontal-light.svg" width="340">
</picture>

<p><b>适用于任何编程 agent 的日常工程技能</b></p>

<p>
  <a href="../../LICENSE"><img alt="License" src="https://img.shields.io/badge/license-MIT-blue"></a>
  <a href="https://github.com/luhanghong/skills/releases"><img alt="Release" src="https://img.shields.io/github/v/release/luhanghong/skills"></a>
  <a href="https://github.com/luhanghong/skills/actions/workflows/check.yml"><img alt="check" src="https://github.com/luhanghong/skills/actions/workflows/check.yml/badge.svg?branch=main"></a>
  <a href="https://github.com/luhanghong/skills/commits/main"><img alt="Last commit" src="https://img.shields.io/github/last-commit/luhanghong/skills"></a>
  <a href="https://agentskills.io"><img alt="Agent Skills" src="https://img.shields.io/badge/Agent%20Skills-open%20format-8250df"></a>
  <a href="#-快速开始"><img alt="Claude Code plugins" src="https://img.shields.io/badge/Claude%20Code-plugins-D97757?logo=claude&logoColor=white"></a>
  <a href="CONTRIBUTING.zh-CN.md"><img alt="PRs welcome" src="https://img.shields.io/badge/PRs-welcome-brightgreen"></a>
  <a href="https://www.conventionalcommits.org"><img alt="Conventional Commits" src="https://img.shields.io/badge/Conventional%20Commits-1.0.0-FE5196?logo=conventionalcommits&logoColor=white"></a>
  <!-- Reserved badge: uncomment once skills.sh lists this repository.
  <a href="https://skills.sh/luhanghong/skills"><img alt="skills.sh" src="https://skills.sh/b/luhanghong/skills"></a>
  -->
</p>

<p>🌐 <a href="../../README.md">English</a> | <b>简体中文</b></p>

</div>

让编程 agent 处理代码库周边的日常工作，例如按仓库自己的规则提交、发布模型权重，或把一个空目录变成文档齐全的仓库。技能采用开放的 [Agent Skills](https://agentskills.io) 格式，同一套文件可用于 Claude Code、Codex、Gemini CLI、OpenCode 以及其他支持该格式的工具。

## ✨ 亮点

- 🛡️ **该问的时候才问**：请求明确就直接执行；不可逆或出乎意料的步骤，例如推送到受保护分支、上传到公开仓库，会等你确认。
- 🧭 **遵循你的仓库**：git 技能遵守项目在 `AGENTS.md` 或贡献指南中记录的分支模型和格式；没有记录时采用 [Conventional Commits](https://www.conventionalcommits.org) 和 [Conventional Branch](https://conventionalbranch.org)。
- 🔌 **不限 agent 工具**：只用 Markdown 和 POSIX shell，不依赖特定工具的命令。
- 📦 **分组独立**：技能按主题分组，只安装需要的即可。

## 🚀 快速开始

> [!NOTE]
> 需要 git 2.22 或更高版本，以及 POSIX shell（Windows 上为 Git Bash）。如果某个技能还需要网络或 Python 等条件，会在其 `compatibility` 字段中说明。

**一句话安装**：把下面这句话发给你的编程 agent，也可以补充要求，例如“只装 git 技能”或“只装到这个项目”：

```text
按 https://github.com/luhanghong/skills 的 README 安装技能
```

**任意 agent 工具**：使用 [skills CLI](https://github.com/vercel-labs/skills)（需要 Node.js）：

```sh
npx skills add luhanghong/skills                     # choose skills and tools
npx skills add luhanghong/skills -y --skill "*"      # all skills
npx skills add luhanghong/skills -y --skill "hf-*"   # one group
```

使用 `-y` 时，技能会装到当前项目；加上 `-g` 则对你的所有项目生效。

**Claude Code**：以插件形式安装，按需选择分组：

```text
/plugin marketplace add luhanghong/skills
/plugin install git-skills@luhanghong-skills
/plugin install hf-skills@luhanghong-skills
/plugin install repo-skills@luhanghong-skills
/plugin install task-skills@luhanghong-skills
```

同一个工具里，CLI 和插件只用一种，否则每个技能会出现两次。

> [!TIP]
> 有些技能会用到同组其他技能的文件，因此请整组安装，不要只装单个技能。

## 💡 使用

用自己的话提出请求即可，agent 会根据描述选择技能。

| 你说 | 技能 |
| --- | --- |
| “提交这些改动” | `git-commit` |
| “为登录修复开一个分支” | `git-branch` |
| “为这个 bug 提一个 issue” | `github-issue` |
| “为这些改动开一个 PR” | `github-pr` |
| “发个新版本” | `github-release` |
| “保护 main 和发布标签” | `github-ruleset` |
| “把这些权重上传到 HF” | `hf-upload` |
| “初始化这个仓库” | `repo-init` |
| “写一份 README” | `repo-docs` |
| “动手前先说说你觉得我想要什么” | `task-restate` |

多数工具也支持按名称运行技能，例如在 Claude Code 中输入 `/git-commit`（以插件安装时为 `/git-skills:git-commit`）。

## 🧩 技能

### git-skills

| 技能 | 用途 |
| --- | --- |
| [`git-branch`](../../skills/git-branch/SKILL.md) | 从正确的基准创建命名规范的分支，或在确认不会丢失提交后删除分支 |
| [`git-commit`](../../skills/git-commit/SKILL.md) | 扫描敏感内容、起草提交信息并提交，混杂的改动会拆分 |
| [`git-fetch`](../../skills/git-fetch/SKILL.md) | 刷新 origin，并报告领先与落后情况 |
| [`git-merge`](../../skills/git-merge/SKILL.md) | 以合并提交的方式合并，并起草信息 |
| [`git-pull`](../../skills/git-pull/SKILL.md) | 从 origin 快进分支 |
| [`git-push`](../../skills/git-push/SKILL.md) | 推送分支，并检查受保护分支和强制推送 |
| [`git-tag`](../../skills/git-tag/SKILL.md) | 创建带注释的发布标签，按要求推送 |
| [`github-issue`](../../skills/github-issue/SKILL.md) | 按仓库自己的表单创建、分诊、拆分和关闭 GitHub issue，并构建 issue 模板 |
| [`github-pr`](../../skills/github-pr/SKILL.md) | 在 GitHub 上创建 pull request，更新其标题和描述，或将其合并 |
| [`github-release`](../../skills/github-release/SKILL.md) | 发布一个版本：确定版本号、整理 changelog、打标签并发布 GitHub release，只确认一次 |
| [`github-ruleset`](../../skills/github-ruleset/SKILL.md) | 用 GitHub ruleset 保护分支和发布标签，并让仓库中的记录与 GitHub 保持一致 |

### hf-skills

| 技能 | 用途 |
| --- | --- |
| [`hf-setup`](../../skills/hf-setup/SKILL.md) | 把本地大文件放进 Hugging Face 仓库，并在使用方项目中配置固定版本的下载 |
| [`hf-upload`](../../skills/hf-upload/SKILL.md) | 用一个原子提交添加、替换、重命名和删除文件 |
| [`hf-download`](../../skills/hf-download/SKILL.md) | 按固定的提交下载文件 |

### repo-skills

| 技能 | 用途 |
| --- | --- |
| [`repo-init`](../../skills/repo-init/SKILL.md) | 把目录变成配置完整的仓库 |
| [`repo-docs`](../../skills/repo-docs/SKILL.md) | 编写 README、CONTRIBUTING、LICENSE 等首页文档及其翻译 |
| [`repo-brand`](../../skills/repo-brand/SKILL.md) | 在 `assets/brand/` 下管理 logo、图标和社交预览图 |
| [`repo-env-py`](../../skills/repo-env-py/SKILL.md) | 按项目声明创建 Python 环境（uv、venv、conda 或项目自带的工具） |

### task-skills

这些技能用在动手之前：先弄清要什么，不改动任何文件。

| 技能 | 用途 |
| --- | --- |
| [`task-restate`](../../skills/task-restate/SKILL.md) | 复述你想要什么，标出哪些只是推断，然后等你答复 |
| [`task-sharpen`](../../skills/task-sharpen/SKILL.md) | 改写 prompt，让它要求更深的结果，而不是更大的任务 |
| [`task-reframe`](../../skills/task-reframe/SKILL.md) | 教你所做之事的专业术语并附来源，再用这些术语重写你的需求 |

## 📚 文档

| 主题 | 位置 |
| --- | --- |
| 各版本的变化 | [`CHANGELOG.md`](../../CHANGELOG.md) |
| 目录结构、命令与技能编写规则 | [`AGENTS.md`](../../AGENTS.md) |
| 分支、提交与 pull request | [`CONTRIBUTING.md`](CONTRIBUTING.zh-CN.md) |

## 🤝 参与贡献

欢迎报告问题、提出建议和提交 pull request，详见[贡献指南](CONTRIBUTING.zh-CN.md)。

## ⚖️ 法律信息

- **许可证**：[MIT](../../LICENSE)
- **行为准则**：[Contributor Covenant 3.0](../../CODE_OF_CONDUCT.md)
- **安全**：按 [SECURITY.md](../../SECURITY.md) 所述私下报告问题
- **字体**：`assets/brand/fonts/` 中的字体文件采用 [SIL Open Font License 1.1](../../assets/brand/fonts/OFL.txt)

## ⭐ Star 历史

<a href="https://www.star-history.com/#luhanghong/skills&Date">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=luhanghong/skills&type=Date&theme=dark">
    <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/svg?repos=luhanghong/skills&type=Date">
    <img alt="Star History Chart" src="https://api.star-history.com/svg?repos=luhanghong/skills&type=Date" width="600">
  </picture>
</a>
