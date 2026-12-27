---
name: github-pr
description: >-
  Opens a pull request on GitHub for a branch, with a title and description
  written from the whole change, updates the title and description of an open
  one, or merges it. Use for "open a PR", "create a pull request", "submit this
  for review", "update the PR description", "merge PR 12", or "land this PR".
  To only push a branch use git-push; to merge branches locally use git-merge;
  to publish a version use github-release.
compatibility: Requires git 2.22 or later, the GitHub CLI (gh) logged in, and network access.
---

# Open, update, or merge a pull request

A request for a pull request is consent to push its branch and create it, so do both without asking. It is not consent to merge, request reviewers, add labels, or push the base.

When origin is not on GitHub, stop after giving the title and description as text.

## What it contains

* **Base**: the branch the user names, else the one the repository's recorded branching model says, else the default branch.
* **Head**: when the work sits on the base itself, invoke `git-branch` first. When pending edits belong to the request, invoke `git-commit`; otherwise leave them and say so.
* **An open pull request for this head** (`gh pr list --head <branch>`) is updated, never doubled.

Fetch the base, then read every commit and the full diff since the merge base, not only the last commit. Ask once, showing what you found, when:

* the target repository is not the user's own. In a fork, `gh` targets the parent by default, so always pass `--repo`.
* the range holds commits the request does not explain, such as another branch's work.
* the base is still unclear.

If the user cannot answer, stop.

## Title and description

The title follows the repository's commit format (without one, Conventional Commits), because a squash merge makes it the commit subject.

`gh pr create --body` ignores the repository's template, so look for one yourself (`pull_request_template.md` or a `PULL_REQUEST_TEMPLATE/` directory, in the root, `docs/`, or `.github/`, in any case). Fill in its sections, drop its instruction comments, and tick only what was done.

Without a template, write for a reviewer who has not seen the work: what changes and why, then how it was verified. A few sentences do for a small change; a large one earns headings, its risks, and where to start reading. Do not retell the diff.

* **Claim only what happened.** Name the checks that ran and their result, and say so when none did.
* **Issues** appear only when the user, a commit, or the branch name gives them. `Closes #<n>` works only when the base is the default branch; otherwise write `Refs #<n>` and mention it in the report.
* **No AI attribution** unless the user asks: no generated-with line, co-author, or session link, even when the agent tool adds one by default.
* **Do not wrap paragraphs.** GitHub renders each newline in a description as a line break.
* Name nothing that exists only on this machine, such as home paths.

## Create or update

Invoke `git-push` for the branch, then:

```
gh pr create --repo <owner>/<repo> --base <base> --head <branch> --title '<title>' --body-file - <<'BODY'
<description>
BODY
```

From a fork, the head is `<user>:<branch>`. Open a draft only when the user asks or says the work is unfinished.

To update, read the current description first and keep what others added, such as ticked boxes and images, because `gh pr edit <n> --body-file -` replaces all of it.

## Merge

A request to merge is consent to merge. Ask first only when something speaks against it, such as a check that failed or is still running, or changes a reviewer requested.

* **Missing approval**: GitHub does not let authors approve their own pull request, so read the agent instructions and the contributing guide before calling it blocked. If they let maintainers merge their own and nothing else is in the way, merge with `--admin` and say so in the report. If they say nothing, ask once and offer to record the answer. `--admin` skips failing checks too, so when nobody else could approve, suggest `github-ruleset` to require 0 approvals instead.
* **Method**: the one the repository records, else the one its recent pull requests used, else a merge commit.

Leave the branch in place and suggest `git-branch` to delete it.

## Report

The URL, title, base, and commits included; anything left out; and the undo, `gh pr close <n>`, or the old description after an update. After a merge: the commit, the method, any rule bypassed, and that only a revert undoes it.
