---
name: git-push
description: Pushes a local branch to origin, the current branch by default or any local branch the user names. Use for "push", "push main", "push feature/foo", "force push feature/foo", publishing a branch, or sharing commits. For tags use git-tag; when origin has commits the branch lacks, use git-pull or git-merge first.
compatibility: Requires git 2.22 or later.
---

# Push a branch

A requested push of an unprotected branch runs without asking. Fetch the branch first, so the comparison describes origin as it is; the explicit refspec also works in a single-branch clone. If origin has no such branch, a leftover `refs/remotes/origin/<branch>` is stale.

```
git fetch --no-tags origin +refs/heads/<branch>:refs/remotes/origin/<branch>
```

Check the cases below, then push:

```
git push --no-follow-tags origin refs/heads/<branch>:refs/heads/<branch>
```

Add `-u` on the first push of the current branch. `--no-follow-tags` overrides a `push.followTags` setting, since tags are published only through `git-tag`; full refs avoid a clash with a tag of the same name.

## Ask first

Show the commits and the exact command, and ask once when any of these holds. If the user cannot answer, stop.

* **The branch is protected.** Ask even when the request named it, because a wrong push there cannot be taken back by force. The answer must name the direct push and the branch. The protected set follows the `Workflow:` line in `.gitmessage`: `main`, `develop`, `support/*` under `git-flow` or with no usable value; `main`, `support/*` under `github-flow`; none under `trunk-solo`. Compare names ignoring case. The alternative to offer is a pull request from a short-lived branch.
* **The branch was deleted on origin** after an earlier push, usually because its pull request merged. Pushing re-creates it; `git-branch-delete` is often what the user wants.
* **origin pushes somewhere else than it fetches** (`git remote get-url --push --all origin` names a different repository than `git remote get-url origin`). The comparison did not cover that server, so name it in the question.
* **A force push would drop commits the user may not know about**: someone else's, or ones that only this fetch brought in. Name them, and offer to bring them into the branch first.
* **The user did not ask for the push.**

## When origin has commits the branch lacks

Stop and suggest `git-pull` when there is nothing local to publish, or `git-merge` with source `origin/<branch>` when both sides have commits. Do not rebase or force your way past it.

A force push needs a request that names both the force push and the branch, and only `feature/*`, `bugfix/*`, `hotfix/*`, and a `release/*` that no `v*` tag contains yet qualify. Never `main`, `develop`, or `support/*`, whatever the workflow or the user says. Bind the lease to the SHA you just compared with, because any background fetch defeats a bare lease. The lease guards only against later pushes, so read what the force push drops first:

```
git push --no-follow-tags --force-with-lease=refs/heads/<branch>:<remote-sha> origin refs/heads/<branch>:refs/heads/<branch>
```

If origin rejects a push (branch protection, a moved branch, a hook), report it verbatim and stop. A fresh SHA would overwrite commits nobody has read.

## Report

The command, the commits that landed (or were dropped by force), the branch with its workflow, such as `main (trunk-solo)`, uncommitted changes that were left out, and the undo: `git-branch-delete` on origin only for a first push, the old SHA for a force push, otherwise a revert.
