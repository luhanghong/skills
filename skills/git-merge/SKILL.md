---
name: git-merge
description: >-
  Merges a source branch into a target, always with a merge commit whose
  message follows the repo's .gitmessage, and concludes a merge left in
  progress. Use for "merge X into Y", "merge X", "finish the merge", or the
  divergence merge that git-pull or git-push suggests. Local only; to publish
  the result use git-push.
compatibility: Requires git 2.22 or later and a POSIX shell (Git Bash on Windows).
---

# Merge branches

"merge X" targets the current branch. A local merge is easy to undo, so run it without asking, except here:

* **Protected target.** A merge commit there is a direct commit. "merge X into main" names the target and is consent enough; when the target was only the current branch, ask once. The protected set follows the `Workflow:` line in `.gitmessage`: `main`, `develop`, `support/*` under `git-flow` or with no usable value; `main`, `support/*` under `github-flow`; none under `trunk-solo`. Compare names ignoring case. The alternative is a pull request.
* **Source or target is missing or ambiguous.** Ask. A detached HEAD is not a target.

If the user cannot answer, stop.

## Before merging

Stop, with the reason and the way forward, when:

* the tree is dirty: suggest `git-commit`. Stashing would hide work, and merging would mix it in.
* a local side is behind or has diverged from origin. Fetch each side first with `git fetch --no-tags origin +refs/heads/<branch>:refs/remotes/origin/<branch>`, since a plain fetch misses branches in a single-branch clone. Merging a stale tip forces a second integration before the next push. Suggest `git-pull`, or this skill with source `origin/<branch>`. Continue only if the user said to merge the local refs as they are, and repeat the warning in the report. This does not apply to the target when the source is its own `origin/<target>`.
* there is nothing to merge.

Check out the target with `git checkout --no-overwrite-ignore <target>`, then run:

```
sh "<this skill's directory>/scripts/files-in-the-way.sh" refs/heads/<target> <source-ref>
```

`git merge` silently overwrites ignored files, such as a local `.env`, that the source adds, and no flag prevents it for a real merge. If the script lists paths, stop: the user can back them up first, or take them out of the source branch.

## Merge

```
git merge --no-ff --no-commit <source-ref>
git commit -F - <<'MSG'
merge(<scope>): integrate <source> into <target>

- <one bullet per major theme, on a single line>
MSG
```

`.gitmessage` is normative for the message. Keep the header within 72 characters by shortening the source name first. Summarize themes, not every commit. Never credit an AI tool or vendor, and name nothing that exists only on this machine.

**Conflicts**: list the files and stop. Resolve them only when the user asks, showing how each was settled. `git merge --abort` is theirs to choose too, since it discards resolutions.

**A failed hook** leaves the merge in place; fix the cause and commit again, without `--no-verify`.

**Finishing a merge in progress** (`MERGE_HEAD` exists): check that it is the merge the user means and that nothing is unmerged, apply the protected-target rule, then run only the commit.

## Report

The merge commit, what it brought in, the message, and the undo while unpushed, `git reset --keep <old-tip>`. Where it fits, suggest `git-branch-delete` for a merged short-lived source, or `git-tag` after a `release/*` or `hotfix/*` lands on `main`.
