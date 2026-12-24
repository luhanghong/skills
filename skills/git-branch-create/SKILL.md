---
name: git-branch-create
description: Creates a short-lived branch (feature/*, bugfix/*, hotfix/*, release/*) named per the repo's .gitmessage rules and cut from the right base. Use when starting a new feature, fix, hotfix, or release, or when asked how to name a branch. To refresh the base from origin first use git-pull; to publish the branch use git-push.
compatibility: Requires git 2.22 or later.
---

# Create a branch

A branch is cheap to undo, so create it without asking and report the name, the base, and the undo.

## Name

`.gitmessage` is normative: its `Adopted:` line names the variant. When unrecorded, follow the existing branches, else use Variant C.

* A: `<type>/<issue-id>-<short-desc>`, with the id lowercased. Ask for an unknown id.
* B: `<type>/<scope>/<short-desc>`
* C: `<type>/<short-desc>`

Lowercase ASCII letters, digits, and `-`, 60 characters at most. Infer the type as `bugfix` for a defect and `feature` otherwise. `hotfix` and `release` start a release process, so use them only when the user does. Fix case, spaces, and underscores in a proposed name yourself; ask when the fix would change its meaning.

Creating `main`, `develop`, or `support/*` is out of scope.

## Base

A base given by the user or the calling skill wins. Otherwise it follows the `Workflow:` line in `.gitmessage`:

| Type | `git-flow`, or no usable value | `github-flow`, `trunk-solo` |
|---|---|---|
| `feature`, `bugfix`, `release` | `develop` | `main` |
| `hotfix` | `main` | `main` |

## Create

```
git checkout --no-overwrite-ignore -b <name> refs/heads/<base>
```

Without `--no-overwrite-ignore`, git silently replaces an ignored local file, such as `.env`, that the base tracks. The full ref keeps a tag of the same name from being picked as the base. When the base is a detached HEAD or a commit, pass `HEAD` or the SHA instead.

Stop and explain when:

* **the tree is dirty and HEAD is not the base**: the edits would move onto unrelated history. Suggest `git-commit` first. When HEAD is the base, pending edits come along safely.
* **the name is taken** locally or on origin (`git ls-remote`, since tracking refs may be stale). For a name on origin, suggest tracking that branch.
* **the name, or a `/` segment of it, differs from an existing branch only in case**: on Windows and macOS, `Feature/a` and `feature/b` share a directory, so the new branch would become `Feature/b`. Offer to rename the old branch or to pick another name.
* **the base is missing locally**: give the `git branch --track` command if origin has it; otherwise ask which base to use, since the recorded workflow does not match the repository.
* **the repository has no commits**: suggest `git-commit`. `git checkout -b` would rename the unborn trunk instead of adding a branch.

Do not refresh the base here; suggest `git-pull` when it is behind origin.
