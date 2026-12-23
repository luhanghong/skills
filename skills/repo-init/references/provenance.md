# Repository provenance: a template or starter clone

Loaded from `repo-init/SKILL.md` at step 2 when the directory is a clone of a template, a starter, or another project. Read it before asking. The Hard rules in `SKILL.md` remain in force throughout.

## Detection

* Origin on GitHub: `curl -s https://api.github.com/repos/<owner>/<repo>` and look for `"is_template": true`. A 404 means private or absent and proves nothing; then only the user's word counts.
* The user says the directory came from cloning a template, a starter kit, or someone else's project.

GitHub's **Use this template** button creates a new repository with fresh history and no link back, so such a repository is the user's own and is not a clone.

## Evidence

Render the evidence before the question: the origin URL, `git log --oneline -5`, the total from `git rev-list --count HEAD`, local-only commits from `git log --branches --tags HEAD --not --remotes --oneline`, `git stash list`, `git worktree list --porcelain` (every `worktree` entry after the first is a linked worktree), the local branch and tag names origin lacks, and submodule repositories stored inside `.git` with their local-only commits.

Run `sh "<skill-dir>/scripts/provenance-evidence.sh"` for the last two: it prints each `local-only name:`, or `origin unreachable:` when origin cannot be listed (then every local branch and tag name counts as local-only), and each `submodule repository inside .git:` with its `local-only:` commits.

## Options

Mark **fresh start** recommended only when the conversation has ruled out **this is the template**; otherwise mark none.

* **fresh start**: `rm -rf .git`, then `git init -b main` (older git: `git init && git symbolic-ref HEAD refs/heads/main`). Deletes the inherited history and remote; working files stay. The question text MUST restate what is deleted: every local-only commit on any branch, tag, or detached HEAD, every local-only branch or tag name, every stash entry, the git data of every linked worktree (those directories are left orphaned), and every submodule repository inside `.git` with its local-only commits. When any of these exists, do not proceed until the user confirms it is disposable. Afterwards re-run the step-1 probe: the new repository has no `origin` and no `commit.template`.
* **keep history**: the user wants to merge later updates from the source or has commits of their own. Keep `.git` and rename the remote with `git remote rename origin template` (no question; undo: `git remote rename template origin`), freeing `origin` for the project's own remote, so step 5 offers it. For later updates the user runs `git fetch template`, then suggest `git-merge` with source `template/main`.
* **this is the template**: the repository IS the template or a starter the user maintains. Keep `.git` and `origin`; step 5 leaves the variant lines unrecorded, since a recorded line would ship to every copy, and step 6 is skipped.
* **abort**: STOP; nothing has changed.

## Identity marker

On **fresh start** and **keep history**, the source's identity is residue in the copy: record the origin repository name (the last path segment without `.git`) and the text of the README's first heading as the marker strings for step 6.
