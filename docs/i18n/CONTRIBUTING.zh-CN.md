# 参与贡献

<p><a href="../../CONTRIBUTING.md">English</a> | <b>简体中文</b></p>

感谢你帮助改进这些技能。本指南说明如何提出改动，以及改动在合并前需要满足的条件。

参与本项目即表示你同意遵守[行为准则](../../CODE_OF_CONDUCT.md)。安全问题请按 [SECURITY.md](../../SECURITY.md) 所述私下报告，不要提交公开 issue。

## 贡献方式

- **报告问题**：提交 issue，写明技能和版本、所用的 agent 工具、你的请求、实际结果和预期结果。
- **提出建议**：新增技能或改变技能行为前，请先提交 issue，方案达成一致后再动手。
- **提交 pull request**：欢迎直接修复技能、脚本、文档和翻译。

## 开发环境

> [!NOTE]
> 需要 git 2.22 或更高版本，以及 POSIX shell（Windows 上为 Git Bash）；代码检查需要 `shellcheck`。

```sh
git clone https://github.com/<you>/skills.git   # your fork
cd skills
git config commit.template .gitmessage
sh scripts/check.sh
```

试用改动时，在克隆目录的根目录运行 `npx skills add .`，或在 Claude Code 中运行 `/plugin marketplace add <path to the clone>`，然后向 agent 提出该技能应当处理的请求。

## 工作流程

1. Fork 仓库，从 `main` 创建短期分支，命名为 `<type>/<short-desc>`（例如 `bugfix/merge-message`；类型见 `.gitmessage` 的 Branch Types）。
2. 每次提交只包含一个逻辑改动，使用 `.gitmessage` 的格式 `<type>(<scope>): <subject>`，以技能名作为 scope。
3. 向 `main` 提交 pull request，标题使用同样的格式：合并时会压缩为一个以该标题命名的提交。
4. CI 通过并经维护者批准后才会合并。互不相关的改动请拆成多个 pull request。

## 改动规则

- **技能编写**：遵循 [`AGENTS.md`](../../AGENTS.md)（Skill authoring），其中大部分由 `scripts/check.sh` 检查。
- **测试行为**：至少在一个 agent 工具中运行改动后的技能，并在 pull request 中说明你的请求和技能的实际行为。
- **共享术语**：修改 `shared/`，不要修改技能中的 `references/terms.md` 副本，然后运行 `scripts/sync-shared.sh`。
- **插件**：新技能要列入 `.claude-plugin/marketplace.json`，并且只使用或运行同一插件中的技能。
- **文档同步更新**：在同一个 pull request 中更新 README、`CHANGELOG.md`（Unreleased）和 `docs/i18n/` 中的翻译。如果你不会中文，请说明，由维护者更新这些文件。
- **AI 辅助**：可以使用，但你要对提交的内容负责，请先阅读并测试。

## 提交 pull request 之前

- [ ] `sh scripts/check.sh` 输出 `all checks passed`。
- [ ] `shellcheck -s sh -S warning scripts/*.sh skills/*/scripts/*.sh` 没有任何报告。
- [ ] 文档和翻译与改动一致。

## 许可证

贡献内容按本仓库的 [MIT 许可证](../../LICENSE)授权。
