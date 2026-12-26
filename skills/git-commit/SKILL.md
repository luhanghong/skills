---
name: git-commit
description: >-
  Commits pending changes with a message in the repo's own format or
  Conventional Commits, scanning for secrets first and splitting unrelated
  changes into separate commits. Use for "commit this", "commit these files",
  "make a commit", or landing pending work. To integrate branches use git-merge instead.
compatibility: Requires git 2.22 or later and a POSIX shell (Git Bash on Windows).
---

# Commit pending changes

A local commit is easy to undo, so commit without asking and let the report carry the message, the paths, and the undo. Ask only where this file says so; if the user cannot answer, stop there instead of choosing for them.

## Where the commit may land

A branch is protected when changes reach it only through a pull request. The repository's agent instructions or contributing guide say so.

* **Protected branch or detached HEAD**: invoke `git-branch` with a name drawn from the diff and the current HEAD as base (a different base would drag the pending edits across branches), then commit there and say so. Commit directly on a protected branch only when the user's current message asks for that and names the branch.
* **No commits yet**: commit on the unborn branch. It is the bootstrap commit, and there is nothing to branch from.
* **Nothing recorded, on the default branch or `develop`**: on GitHub, a `pull_request` rule in `gh api repos/{owner}/{repo}/rules/branches/<branch>` means protected. Otherwise ask once whether to commit here or on a new branch, and offer to record the answer as one sentence in `AGENTS.md`. An empty rule list and the history prove nothing: squash-merged pull requests and direct commits look the same.
* **Merge in progress** (`MERGE_HEAD`): suggest `git-merge`. Any other operation in progress is the user's to finish or abort.

Branch names compare ignoring case: on Windows and macOS, `Main` is `main`.

## What goes in

* Paths the user named, and nothing else. `git commit -F - -- <path>...` leaves the rest of the index as it was.
* Otherwise the staged set when only part of the work is staged, else every pending change.
* Split unrelated changes into separate commits, unless the user asked for one. Do not split when the index holds hunks the user picked by hand (a file with both staged and unstaged edits): restaging whole files would discard that choice.

Stage what you will commit by name and scan all of it before the first commit:

```
sh "<this skill's directory>/scripts/scan-secrets.sh" --staged
```

When splitting, commit each group by its paths (`git commit -F - -- <path>...`, with both paths of a rename), because a plain `git commit` would put everything staged into the first commit.

On a finding, first unstage the flagged files (`git reset -q -- <path>`), because `git commit` takes the whole index; if one holds hunks the user picked, ask before touching it. Then commit the clean files, ask per file about the rest, and suggest a `.gitignore` rule for what stays out. If a file changes after the scan, stage and scan it again, since committing by path takes its current content. A secret that was ever pushed needs rotating.

## Message

Follow the format the repository records or its history plainly keeps. Otherwise use [Conventional Commits](https://www.conventionalcommits.org/): `<type>(<scope>): <subject>`, imperative, no period, 72 characters at most, with an optional scope.

* Types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`. A dependency bump is `build(deps)`, a security fix is `fix`.
* A body is free-form, wrapped at 72 columns, and says why when that is not obvious. Leave it out when the subject says it all, and leave out a reason you would have to guess.
* A change that breaks users gets `!` before the colon and a `BREAKING CHANGE: <what to do>` footer.
* Issue links and co-authors appear only when the user gave them. Never credit an AI tool or vendor unless the user asks, even when the agent tool adds a trailer by default.
* The message names nothing that exists only on this machine: no home paths, no user-level skills.
* Feed it on stdin through a quoted heredoc (`git commit -F -`), so no message file is left behind.

## Hooks

When a hook rejects the commit, nothing landed: fix the cause or report it, then commit anew. `--amend` would rewrite the previous commit, and `--no-verify` needs the user's explicit request. A hook can also stage or drop files, so compare `git show --stat` with what you meant to commit, and report a difference instead of amending it away.

## Report

Each commit's SHA, message, and paths; the branch; anything still pending; and the undo, `git reset --soft HEAD~<n>` while unpushed.
