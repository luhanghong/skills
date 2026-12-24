---
name: git-commit
description: >-
  Commits pending changes with a message that follows the repo's .gitmessage,
  scanning for secrets first and splitting unrelated changes into separate
  commits. Use for "commit this", "commit these files", "make a commit", or
  landing pending work. To integrate branches use git-merge instead.
compatibility: Requires git 2.22 or later and a POSIX shell (Git Bash on Windows).
---

# Commit pending changes

A local commit is easy to undo, so commit without asking and let the report carry the message, the paths, and the undo. Ask only where this file says so; if the user cannot answer, stop there instead of choosing for them.

## Where the commit may land

Read the `Workflow:` line in `.gitmessage`. It decides which branches are protected:

| Workflow | Protected |
|---|---|
| `git-flow`, or no usable value | `main`, `develop`, `support/*` |
| `github-flow` | `main`, `support/*` |
| `trunk-solo` | none; committing on `main` is the normal path |

* **Protected branch or detached HEAD**: invoke `git-branch-create` with a name drawn from the diff and the current HEAD as base (a different base would drag the pending edits across branches), then commit there and say so. Commit directly on a protected branch only when the user's current message asks for that and names the branch.
* **No commits yet**: commit on the unborn branch. It is the bootstrap commit, and there is nothing to branch from.
* **Workflow not recorded, on a trunk branch**: ask before branching or committing, which takes precedence over the rule for protected branches. Ask which workflow applies and whether to commit here or on a new branch, then record the answer in `.gitmessage`. History cannot tell you: squash-merged pull requests and direct commits look the same.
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

`.gitmessage` is normative. Without one, use `<type>(<scope>): <subject>` (imperative, no period, 72 characters at most), a blank line, and one `- ` bullet per logical change, each on a single line. Say why when it is not obvious and you know the reason; leave out a reason you would have to guess.

* Issue links, `BREAKING CHANGE`, and co-authors appear only when the user gave them. Never credit an AI tool or vendor.
* The message names nothing that exists only on this machine: no home paths, no user-level skills.
* Feed it on stdin through a quoted heredoc (`git commit -F -`), so no message file is left behind.

## Hooks

When a hook rejects the commit, nothing landed: fix the cause or report it, then commit anew. `--amend` would rewrite the previous commit, and `--no-verify` needs the user's explicit request. A hook can also stage or drop files, so compare `git show --stat` with what you meant to commit, and report a difference instead of amending it away.

## Report

Each commit's SHA, message, and paths; the branch with its workflow, such as `main (trunk-solo)`; anything still pending; and the undo, `git reset --soft HEAD~<n>` while unpushed.
