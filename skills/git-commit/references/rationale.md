# Rationale

Why `git-commit` works the way it does. Read this when the user asks why; the steps and Hard rules in SKILL.md are the rules.

* **Stop on an operation in progress (step 2).** During a merge whose result equals HEAD, `git status` is empty and the skill would report a clean tree; a rebase leaves HEAD detached, and the branch rescue would move the half-rebased work onto a new branch; a batch commit during a merge would conclude it with a partial tree. A merge is concluded by `git-merge`, with a merge message; the other operations belong to the user's own `--continue` or `--abort`.
* **Variant before scope (step 3).** Step 4 assumes the commit may land where HEAD points, which only the trunk policy decides.
* **`-uall` and `-z` on the status listing (step 1).** Without them an untracked directory hides its files from the filename check, and unusual path names arrive quoted.
* **No pre-commit question (step 8).** A local commit is undone with `git reset --soft` and reworded on request (step 11), so a confirmation would add a round trip without protecting anything.
* **Only mode for a named set (steps 5 and 9).** `git commit -- <path>...` commits the named paths and leaves every other index entry exactly as staged. Unstaging the other paths instead (`git reset HEAD -- <path>`) would throw away the staged half of a file with both staged and unstaged edits.
* **Commit and check in one shell invocation (step 9).** The check compares the paths staged right before the commit with the paths the commit recorded. A tool that starts a fresh shell per command would lose the first list between two commands and report a mismatch on every commit.
