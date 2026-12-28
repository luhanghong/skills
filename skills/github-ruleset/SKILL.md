---
name: github-ruleset
description: >-
  Protects branches and release tags on GitHub with rulesets that fit the
  repository and the OpenSSF and SLSA standards, applies them after one
  confirmation, and reviews the protection already in place. Use for "protect
  main", "set up branch protection", "add a tag ruleset", "require CI before
  merging", "stop people from moving release tags", or "is main protected
  properly". To merge a pull request use github-pr; to create a release tag
  use git-tag.
compatibility: Requires the GitHub CLI (gh) logged in as an administrator of the repository, and network access.
---

# Protect branches and tags with rulesets

Fit the rules to how the repository works, from its recorded branching model, its people, its checks, and what is live now, classic branch protection included. A request to review what is there changes nothing.

## Names

A ruleset is named after what it protects, in kebab-case: `main` (or whatever the default branch is called), `release-tags`, `develop`, `support-branches`. Rename one that is called something else, such as `protect-main`, with a `PUT` on its id, because deleting it first leaves the branch open and loses the history.

## Defaults

* **Default branch**: target `~DEFAULT_BRANCH`, so a renamed branch stays protected. No force push, no deletion, and no bypass for anyone.
* **Changes land through pull requests**: require one, by the recorded merge method, with its checks passing on a branch that is up to date. With several maintainers, also 1 approval, stale approvals dismissed, and the last push approved by someone else. With one maintainer, 0 approvals: nobody can approve their own pull request, and a bypass to get around that would skip failing checks too.
* **Commits go directly to the branch**: keep it that way, and name the control this leaves unmet.
* **Release tags**: the `update` and `deletion` rules, on a pattern that only full versions match, such as `v*.*.*`, so that tags that move on purpose (`v2`, and one day `v3`) stay free without being listed. `non_fast_forward` is no substitute for `update`: it stops only force pushes, so a tag could still move forward. When the repository publishes GitHub releases, offer immutable releases as well, since no ruleset protects the attached files.

Suggest a rule beyond these only for a reason found in the repository.

## Standards

Say which controls the result meets, which it does not, and why, so that a gap is the user's choice and not a surprise:

* [OSPS Baseline](https://baseline.openssf.org/): AC-03.01 no direct commits, AC-03.02 no deletion, QA-03.01 checks pass, QA-07.01 approval by someone other than the author, which a lone maintainer cannot meet.
* [SLSA source track](https://slsa.dev/spec/v1.2/source-requirements): no force push, and tags that cannot be moved or deleted.
* [OpenSSF Scorecard](https://github.com/ossf/scorecard/blob/main/docs/checks.md#branch-protection), Branch-Protection: any bypass actor counts as administrators being exempt.

## Check, ask once, apply, check again

GitHub accepts a ruleset that blocks every pull request or protects nothing, and only GitHub Enterprise can try one out first. So before asking, hold each rule against the repository:

* **Each required check reports on every pull request.** Take its exact name from a recent one, and read its workflow: when a path or branch filter skips the workflow, the check stays pending and blocks the merge. Leave such a check out, and say what would have to change to require it.
* **Each approval can be given** by someone other than the author who has write access.
* **Each pattern** covers the branches and tags it should, future ones included, and none that has to move.

Show each ruleset as a difference from what is live, what will stop working and for whom, bots included, and the standards above. Without an answer, change nothing.

After applying, compare what is live with what was approved: `rules/branches/<branch>` for a branch, which includes the organization's rules, and the ruleset by its id for tags. A difference means the work is not done: report it with the undo. Never test a rule by trying the push it forbids. Two answers of the API mislead:

* `rules/branches/<tag>` answers `[]` even for a protected tag, because it knows only branches.
* GitHub leaves `bypass_actors` out for a user who cannot edit the ruleset, so a missing list does not mean that nobody can bypass.

## Report

What is protected, the controls left unmet, and the undo: delete a new ruleset, or restore the earlier version of a changed one from its history on GitHub, which goes back 180 days. Classic branch protection has no such history, so before replacing it put its settings in the report.
