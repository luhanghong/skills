# Delete a branch

Delete a named, merged, local branch without asking; its tip SHA in the report restores it. Everything that could lose commits needs the user's consent.

The default branch, `develop`, and `support/*` are never deleted, locally or on origin. Compare names ignoring case: on Windows and macOS, `git branch -d Main` deletes `main`.

## Is it merged?

The base is the branch it integrates into. Fetch first, pruning so that a branch already gone from origin does not count:

```
git fetch origin --prune --no-prune-tags --no-tags '+refs/heads/*:refs/remotes/origin/*'
```

Then test containment in the base, using full refs so a tag of the same name cannot answer. A failed `git log` range also prints nothing, so check the exit status before reading empty output as "merged".

* **In the local base**: merged.
* **Only in `origin/<base>`**: also safe, but say that the local base is behind.
* **Neither**: list the commits that would be lost and ask. The answer must name the force delete and the branch. "Force delete `<branch>`" in the request is enough, unless some commits exist only in this clone. A squash-merged branch lands here too, so say so when a merged pull request explains it.

`git branch -d` checks against the upstream or HEAD, not the base, so it can refuse a branch you have just proven merged. Then `-D` is right; say why in the report. For any other refusal, look again instead of escalating.

A branch checked out here or in another worktree stays; the user switches away first.

## On origin

Delete origin's copy only when the request mentions it. "Only on origin" keeps the local branch. Ask when origin's copy holds commits that would survive nowhere else, typically a colleague's push: for a remote-only delete, commits on no local branch; otherwise, commits not in the base.

```
git push --force-with-lease=refs/heads/<branch>:<remote-sha> origin --delete refs/heads/<branch>
```

The lease, bound to the SHA you just checked, makes origin refuse when someone pushed since. If that happens, check again from the start. When deleting both copies, do the remote first, so a failure leaves the local one.

## Several branches

For "clean up merged branches", list every merged short-lived local branch with its base, leave out the current one and those in worktrees, and ask once for the whole list, since the user named none of them. For several named branches, delete the merged ones and put the remaining questions in one round; consent for an unmerged branch covers that branch alone.

Quote names taken from a listing: git allows `$`, backticks, and `;` in them.

## Report

What was deleted, what was kept and why, whether origin's copy remains, and the undo: `git branch <branch> <tip-sha>`, or `git push origin <sha>:refs/heads/<branch>`.
