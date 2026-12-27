---
name: git-tag
description: >-
  Creates an annotated vX.Y.Z release tag on a merge commit or named commit
  per the repo's release flow, and pushes it to origin on request, after one
  confirmation. Use for "tag this release", "tag v1.2.0", "push the tag", or
  finishing a release/* or hotfix/* integration. To publish branches use
  git-push; for a GitHub release with notes use github-release.
compatibility: Requires git 2.22 or later.
---

# Tag a release

A local tag is easy to delete, so create it without asking. A pushed tag is a promise to every clone: it is never moved, deleted, or force-pushed, and a mistake is fixed by the next version.

## Create

* **Name**: `v<major>.<minor>.<patch>`, with a suffix such as `-rc.1` when the user names one; a scheme the repository records or its tags already follow wins. Derive it when the flow fixes it: a `release/<x.y.z>` merge carries the version, a `hotfix/*` merge bumps the patch. Otherwise ask, offering the next patch, minor, and major.
* **Commit**: the one the user names, else the tip of the default branch after a release or hotfix merge. Resolve it with `<target>^{commit}`, because tagging a tag creates a nested one.
* **Taken**: check locally and with `git ls-remote origin`, since a tag pushed from another clone may not be here. If it exists, stop and show what it points at, unless the request is to push that tag.
* **Placement**: release tags sit on the default branch, local or origin's. Off-trunk needs an answer that names the tag and the commit.

Annotated only, with the message on stdin (`git tag -a <name> <sha> -F -`): a line such as `Release v1.4.0`, then a bullet per headline change since the previous tag when there is more than one. Never credit an AI tool or vendor unless the user asks, and name nothing that exists only on this machine.

## Push

Only when the user asked to publish, and after one question that shows the tag, the commit, and the message, unless they already approved publishing this version with its notes. Run the check below first; when it fails, there is nothing to ask. For a tag that already existed, read these from the tag itself, and refuse a lightweight one.

Pushing a tag uploads every commit it reaches, which would carry an unpushed merge past the protection of the default branch. So require an origin branch that contains the commit, after pruning, because the leftover ref of a deleted branch would pass the check:

```
git fetch origin --prune --no-prune-tags --no-tags '+refs/heads/*:refs/remotes/origin/*'
git branch -r --list 'origin/*' --contains <sha>
```

Without one, keep the tag local and suggest `git-push` for the branch first. If `git remote get-url --push --all origin` names a different repository than origin's fetch URL, name that destination in the question.

```
git push --no-follow-tags origin refs/tags/<name>
```

Never `--tags` or `--follow-tags`, which sweep other tags along.

## Report

The tag, its commit and message, whether it was pushed, and the undo while local, `git tag -d <name>`. Then the next step: when the repository uses git-flow, suggest `git-merge` to bring the release or hotfix back into `develop` (a hotfix also into active `release/*` branches), then `git-branch` to delete it.
