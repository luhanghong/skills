---
name: git-pull
description: Fast-forwards a local branch from origin, the current branch by default or any local branch the user names; a branch that is not checked out moves without touching the working tree. Use for "pull", "pull main", "pull feature/foo", or updating a branch with new origin commits. When the branch and origin have diverged, use git-merge instead.
compatibility: Requires git 2.22 or later.
---

# Fast-forward from origin

A fast-forward only adds commits the user asked for, so run it without asking. It never merges, rebases, or stashes.

Fetch the branch, then compare it with `refs/remotes/origin/<branch>`. The explicit refspec matters in a single-branch clone, where `git fetch origin <branch>` leaves that ref stale or missing:

```
git fetch --no-tags origin +refs/heads/<branch>:refs/remotes/origin/<branch>
```

* **Only origin has new commits**: fast-forward.
  * Checked out: `git merge --ff-only --no-overwrite-ignore refs/remotes/origin/<branch>`
  * Not checked out: `git fetch . refs/remotes/origin/<branch>:refs/heads/<branch>`, which leaves the working tree alone.
* **Diverged**: show both sides and suggest `git-merge` with source `origin/<branch>` and target `<branch>`.
* **Only local commits**: suggest `git-push`. **Neither**: say it is up to date.
* **No such local branch**: give the `git branch --track` command.

Things that bite:

* `--no-overwrite-ignore` makes git refuse instead of silently replacing an ignored file, such as `.env`, that the incoming commits track. On an unborn branch the flag does nothing, so first check that no incoming path, or a parent of one, already exists on disk.
* When files are in the way, name them and how they differ from the incoming version, and let the user decide; do not delete, move, or stash them.
* On Windows and macOS, `Main` resolves to `main`. If the name's case differs from the real branch, stop and give the exact name.

Report the old and new SHA, the commits received, whether the working tree changed, and the undo: `git reset --keep <old-sha>`, or `git branch -f <branch> <old-sha>` for a branch that is not checked out.
