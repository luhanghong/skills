---
name: github-ruleset
description: >-
  Protects branches and release tags on GitHub with rulesets that fit the
  repository and the OpenSSF and SLSA standards, records them in
  .github/rulesets/, applies them after one confirmation, and finds where the
  files and GitHub differ. Use for "protect main", "set up branch protection",
  "add a tag ruleset", "require CI before merging", "stop people from moving
  release tags", or "do our rulesets match GitHub". To merge a pull request
  use github-pr; to create a release tag use git-tag.
compatibility: Requires the GitHub CLI (gh) logged in as an administrator of the repository, and network access.
---

# Protect branches and tags with rulesets

A ruleset lives twice: on GitHub, and as `.github/rulesets/<name>.json`, where changes can be reviewed. GitHub does not read the file, so every change goes to both. When they differ, neither is right by default: show the difference and let the user say which was intended.

Fit the rules to how the repository works, from its recorded branching model, its people, its checks, and what is live now, classic branch protection included.

## Names

A ruleset is named after what it protects, in kebab-case, and the file after the ruleset: `main` (or whatever the default branch is called), `release-tags`, `develop`, `support-branches`. Rename one that is called something else, such as `protect-main`, with a `PUT` on its id, because deleting it first leaves the branch open and loses the history.

## Defaults

* **Default branch**: target `~DEFAULT_BRANCH`, so a renamed branch stays protected. No force push, no deletion, and no bypass for anyone.
* **Changes land through pull requests**: require one, by the recorded merge method, with its checks passing on a branch that is up to date. With several maintainers, also 1 approval, stale approvals dismissed, and the last push approved by someone else. With one maintainer, 0 approvals: nobody can approve their own pull request, and a bypass to get around that would skip failing checks too.
* **Commits go directly to the branch**: keep it that way, and name the control this leaves unmet.
* **Release tags**: no move and no deletion, except for tags that move on purpose. When the repository publishes GitHub releases, offer immutable releases as well, since no ruleset protects the attached files.

Suggest a rule beyond these only for a reason found in the repository.

## Standards

Say which controls the result meets, which it does not, and why, so that a gap is the user's choice and not a surprise:

* [OSPS Baseline](https://baseline.openssf.org/): AC-03.01 no direct commits, AC-03.02 no deletion, QA-03.01 checks pass, QA-07.01 approval by someone other than the author, which a lone maintainer cannot meet.
* [SLSA source track](https://slsa.dev/spec/v1.2/source-requirements): no force push, and tags that cannot be moved or deleted.
* [OpenSSF Scorecard](https://github.com/ossf/scorecard/blob/main/docs/checks.md#branch-protection), Branch-Protection: any bypass actor counts as administrators being exempt.

## Ask once, then apply

Show each ruleset as a difference from what is live, what will stop working and for whom, bots included, and the standards above. Without an answer, change nothing.

Keep the old live version as the undo, apply the files with `gh api --input`, and read back what now applies to the branch. Never test a rule by trying the push it forbids. Two things in the answers mislead:

* GitHub leaves `bypass_actors` out for a user who cannot edit the ruleset, so a file made from that answer hides the bypass list.
* GitHub adds default parameters the file does not hold. Those are not a difference.

## Report

What is protected, the controls left unmet, the files to commit (`git-commit`), and the undo.
