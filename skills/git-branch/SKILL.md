---
name: git-branch
description: Creates a well-named short-lived branch (feature/*, bugfix/*, hotfix/*, release/*, chore/*) from the right base, and deletes branches after checking that no commits are lost, locally, on origin, or both. Use for "start a branch for X", "what should I call this branch", "delete feature/foo", "clean up merged branches", "delete the remote branch", or tidying up after a merge. To refresh the base first use git-pull; to publish a branch use git-push; to integrate an unmerged one use git-merge.
compatibility: Requires git 2.22 or later.
---

# Create or delete a branch

Both follow the branching model and naming the repository records, in its agent instructions, contributing guide, or similar. With no record, short-lived branches start from and return to origin's default branch, or `develop` where the repository keeps one (hotfixes and releases then land on the default branch).

To delete a branch, read `references/delete.md` and skip the rest of this file.

## Create

A branch is cheap to undo, so create it without asking.

**Name.** Without a recorded or evident convention, follow [Conventional Branch](https://conventionalbranch.org/): `<type>/<description>`, such as `feature/add-login` or `bugfix/proj-123-empty-cart`.

* Types are `feature`, `bugfix`, `hotfix`, `release`, and `chore`. `hotfix` and `release` start a release process, so use them only when the user does.
* The description uses lowercase letters, digits, hyphens, and dots, and carries the issue id when there is one.
* The type says what the work is. Never use an agent or vendor prefix such as `ai/` or `claude/` unless the user asks.

**Command.** Take the base from the user or the calling skill, else from the branching model:

```
git checkout --no-overwrite-ignore -b <name> refs/heads/<base>
```

Without `--no-overwrite-ignore`, git silently replaces an ignored local file, such as `.env`, that the base tracks. The full ref keeps a tag of the same name from being picked. For a detached HEAD or a commit, pass `HEAD` or the SHA instead.

Stop and explain when:

* **the tree is dirty and HEAD is not the base**, since the edits would move onto unrelated history. When HEAD is the base, they come along safely.
* **the name is taken**, locally or on origin (`git ls-remote`, since tracking refs may be stale).
* **a `/` segment differs from an existing branch only in case**: on Windows and macOS, `Feature/a` and `feature/b` share a directory, so the new branch would become `Feature/b`.
* **the repository has no commits**: `git checkout -b` would rename the unborn trunk instead of adding a branch.

Report the name, the base, whether the base is behind origin, and the undo.
