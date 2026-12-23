# Merged-branch sweep

Loaded by `git-branch-delete` when the request asks to remove merged
branches without naming them ("remove merged branches", "clean up merged
branches"). Named targets follow the SKILL.md steps instead.

1. **Bases and types.** Take the bases per Prerequisite 2 and confirm each
   with the step-1 exact-name test:
   * `git-flow`: `develop` with types `feature bugfix`, and `main` with
     `hotfix release`.
   * `github-flow` and `trunk-solo`: `main` with all four types.

   A base that fails the test (for example no local `develop`, because
   `git-flow` was assumed for a repo that has only `main`) skips its pass
   only: note "no local `<base>`; its `<types>` branches were not swept",
   and when `refs/remotes/origin/<base>` resolves, add
   `git branch --track <base> refs/remotes/origin/<base>` for the user to
   run. The other passes continue. When no base passes, report that and
   stop.
2. **List.** Per base run:
   ```
   sh "<skill-dir>/scripts/merged-branches.sh" list <base> <type>...
   ```
   It prints `<tip-sha> <flag> <name>` for each branch fully merged into
   `<base>` (`<flag>` is `-d`, or `-D` when the step-3 valve would refuse),
   `kept <name> (<reason>)` for the current branch and worktree checkouts,
   then `set <id>`. Exit 1 means a git command failed for that base:
   surface stderr, leave that base out as in step 1, and continue with the
   others.
3. **Ask once.** Render every list, with each `kept` line and its reason,
   then ask once: **delete these <n> local branches** / **abort**. With
   nothing to delete, report that and stop without asking.
4. **Delete.** On confirmation, per base run:
   ```
   sh "<skill-dir>/scripts/merged-branches.sh" delete <base> <id> <type>...
   ```
   with that base's `<id>`. Exit 3 means the set changed since listing:
   nothing was deleted, so render the new set it printed and ask again.
   Exit 1 means a deletion failed: report it verbatim and stop; branches
   after it stay.
5. **Report** each `deleted <name> <tip-sha>` line with its recovery
   command (`git branch <name> <tip-sha>`, valid until the reflog entry
   expires), each kept branch with its reason, and any `origin` copy left
   in place, which the user can name in a later request.

Never substitute a listed name into a command yourself: git allows `$`,
backticks, `;`, and `'` in names, so names reach git only inside the
script. The sweep deletes local branches only. Unmerged branches are never
listed, and a local `<base>` behind origin lists fewer: suggest `git-pull`
with `<base>` when that may apply.
