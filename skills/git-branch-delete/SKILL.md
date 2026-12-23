---
name: git-branch-delete
description: Deletes a short-lived branch after checking that its integration base holds its commits, locally, on origin as well, or on origin only. Use for "delete feature/foo", "clean up feature/foo", "remove merged branches", "delete the remote branch", or post-merge tidying. To integrate an unmerged branch first use git-merge.
compatibility: Requires git 2.22 or later and a POSIX shell (Git Bash on Windows).
---

# Goal

Remove a short-lived branch that has served its purpose, locally, on `origin` too, or on `origin` only, after proving the commits it carries are already reachable from its integration base. The skill deletes branch refs only; it never touches commits, the working tree, or the index.

# When NOT to use

* The branch has not been integrated yet: `git-merge` first, then return here.
* The user wants the commits gone, not just the ref: out of scope. Deleting a branch does not remove commits, and history rewriting is forbidden across this skill family.
* The branch is `main`, `develop`, or matches `support/*`: refuse per Hard rules.

# Prerequisites

Resolve these before step 1:

1. **Target branch name(s)**. Named by the user in the current turn, or handed over by `git-merge`'s success report. Never infer from "the branch I was just on". With several named targets, read `references/several-targets.md` before step 1. A request to remove merged branches without naming them takes the merged-branch sweep below instead. "Delete this branch" names the current HEAD, which step 1 refuses for a local delete.
2. **Integration base**: the branch the target must already be merged into. Derive it from the `Workflow:` line in `.gitmessage`'s "Workflow Variant" section: under `git-flow`, `feature/*` and `bugfix/*` integrate into `develop` while `hotfix/*` and `release/*` integrate into `main`; under `github-flow` and `trunk-solo` every short-lived type integrates into `main`. When no variant is declared, or the line carries an unrecognized value (such as the shipped `<not recorded>` placeholder), assume `git-flow`. Ask with a choice question when the mapping is still ambiguous.
3. **Scope**: local only, unless the request names the remote copy too ("and on origin", "the remote too", "everywhere": **local and remote**), or asks to remove only origin's copy ("delete origin's feature/foo but keep mine", "unpublish feature/foo", or `git-push`'s undo of a first push: **remote only**). Never widen it on inference; step 6 settles it. The remote-only scope needs no `<base>` and no local branch: it skips the base reads in step 2 and steps 3 and 5.

# Procedure

Terms such as choice question, independent reads, invoke, and suggest follow `references/terms.md`; in a non-interactive session every gate ends this skill.

Run every command in this skill in a POSIX shell; the redirections used across this skill family are POSIX syntax and break under PowerShell. Read `references/rationale.md` in the skill directory when the user asks why the skill works this way.

**Merged-branch sweep** (the request names no target). Read `references/merged-sweep.md` and follow it. The user named none of the branches, so it renders the whole set and asks once (**delete these <n> local branches** / **abort**) before deleting anything; names reach git only inside `scripts/merged-branches.sh`, never through a command you compose.

1. **Refuse unknown, protected, and checked-out targets.** Case matters (`references/rationale.md`, Exact spelling).
   * **Exact name first.** Run `[ "$(git for-each-ref --format='%(refname)' "refs/heads/<branch>")" = "refs/heads/<branch>" ]` (equality, because `for-each-ref` also lists everything under a hierarchy). On a nonzero exit STOP: no branch has exactly that spelling. List the local names that match case-insensitively (`git for-each-ref --format='%(refname:lstrip=2)' refs/heads/ | grep -ixF -e <branch>`) and let the user name the exact one. Remote-only scope with no local branch of that spelling: first require `[ "$(git check-ref-format --branch "<branch>" 2>/dev/null)" = "<branch>" ]` and none of `*`, `?`, `[` in the name (else STOP; see `references/rationale.md`), then run the same equality on `refs/remotes/origin/<branch>` after the step-2 refresh exits 0.
   * Compare protected names case-insensitively: if the lowercased target (`printf '%s' <branch> | tr '[:upper:]' '[:lower:]'`) is `main` or `develop`, or starts with `support/`, STOP.
   * Only when the scope includes the local delete (the remote-only scope may target the current branch): run `git branch --show-current`. If it equals the target, ignoring case, STOP: tell the user to run `git checkout <base>` themselves first (the Prerequisite 2 base), or to ask for the remote-only scope when only origin's copy should go. Do NOT check out anything to enable the deletion.
   * Under the same condition, run `git worktree list --porcelain`. If any entry carries the line `branch refs/heads/<branch>`, ignoring case, the target is checked out in another worktree. STOP and name that worktree's path (its `worktree <path>` line); the user switches it or removes the worktree themselves.

2. **Refresh the remote counterpart, then gather state.** First run this on its own; the reads below depend on it:
   ```
   git fetch --no-tags origin +refs/heads/<branch>:refs/remotes/origin/<branch>
   ```
   It writes only `refs/remotes/origin/<branch>`, so the remote-safety reads see what origin holds, not what this clone last fetched. Route by result:
   * Exit 0: the remote branch exists and its tracking ref is current.
   * `couldn't find remote ref` on stderr: the branch is already absent on origin. Treat `refs/remotes/origin/<branch>` as not resolving below, even when a stale copy still exists locally (this fetch does not remove it).
   * `'origin' does not appear to be a git repository`: there is no origin remote; treat the remote counterpart as absent.
   * Anything else (network, auth, proxy): surface stderr verbatim. Classification continues on local refs, the `remote` line renders `unverified (refresh failed)`, and step 6 withholds the remote option.

   Then run these independent reads. Every ref is spelled in full, so a same-name tag cannot make an unmerged branch look merged. Later steps refer to these reads by their short range (for example `<base>..<branch>`).
   * `git rev-parse --verify --quiet refs/heads/<branch>` (exists locally; empty output means it does not).
   * `git rev-parse --verify --quiet refs/heads/<base>` (the base exists locally; empty output means it does not).
   * `git rev-parse --verify --quiet refs/remotes/origin/<branch>` (remote counterpart, may be empty, and counted as not resolving whenever the refresh reported the branch absent; its SHA is the lease value for the step-6 remote delete).
   * `git rev-parse --verify --quiet refs/remotes/origin/<base>` (may be empty).
   * `git log refs/heads/<base>..refs/heads/<branch> --oneline` (commits NOT yet in the base; empty means fully merged).
   * `git log refs/remotes/origin/<base>..refs/heads/<branch> --oneline 2>/dev/null` (commits NOT yet in the base's remote tip; meaningful only when `origin/<base>` exists).
   * `git log refs/remotes/origin/<branch>..refs/heads/<branch> --oneline 2>/dev/null` (commits never pushed; read it ONLY when `origin/<branch>` resolved above, since without that ref the range fails with empty output).
   * `git log refs/heads/<base>..refs/remotes/origin/<branch> --oneline 2>/dev/null` (commits on the remote branch NOT in the base, for example a collaborator's push the local branch never fetched; same condition. Consumed by step 6).
   * `git log --oneline refs/remotes/origin/<branch> --not --branches` (commits no local branch holds; same condition; for the step-6 remote-only scope. Other `origin/*` refs may be stale, so they never count).
   * `git rev-parse --symbolic-full-name <branch>@{upstream} 2>/dev/null` (the target's upstream in full; step 3's valve reference). The short name is correct here (`references/rationale.md`). Decide by the exit code, never by stdout: on exit 128 there is no usable upstream, yet a pruned upstream still prints the literal `<branch>@{upstream}`.
   * `git config --get branch.<branch>.merge` (exit 0 means an upstream is configured, and stdout is its remote ref; consumed by step 3).
   * `git rev-parse refs/heads/<branch>` (tip SHA, recorded for the recovery hint in step 8).

   Treat every `git log` range above as data only when it exits 0; a failed range prints nothing, and that empty output must never be read as "fully merged" or "everything pushed". If the branch does not exist locally, surface that and stop, except in the remote-only scope. `<base>` must pass the step-1 exact-name test too; if it does not exist locally with that spelling, STOP before classifying: report the missing ref, and when `refs/remotes/origin/<base>` resolves, render `git branch --track <base> refs/remotes/origin/<base>` for the user to run themselves (as `git-branch-create` step 6 does), then re-run from step 1; otherwise ask which base the target integrates into.

3. **Classify the target.**
   * **Fully merged** (`git log <base>..<branch>` empty): safe. `git branch -d` will succeed on its own.
   * **Merged upstream only** (`git log <base>..<branch>` non-empty BUT `origin/<base>` exists and `git log origin/<base>..<branch>` is empty): every commit is already reachable from the base's remote tip; only the local `<base>` is behind. This is NOT an unmerged branch, so do not route it into the step-5 force-delete opt-in. STOP and suggest `git-pull` with `<base>` first, then a re-run.
   * **Unmerged** (`git log <base>..<branch>` non-empty and the upstream-only case does not apply): the listed commits exist ONLY on this branch. Deleting the ref leaves them reachable only via reflog, which expires. Requires the step-5 opt-in.
   * **Unpushed** (`origin/<branch>` does not resolve, OR `git log origin/<branch>..<branch>` is non-empty): surface the count alongside the classification. When `origin/<branch>` does not resolve, read `references/unpushed.md` to tell "never pushed" from "upstream deleted on origin". Unpushed plus unmerged MUST be called out explicitly.
   * **Safety-valve prediction** (fully merged targets only). `git branch -d` does NOT check containment in `<base>`: it checks the branch's upstream when its remote-tracking ref resolves, otherwise the current HEAD, and warns when the two disagree. Take the step-2 upstream when that read exited 0 (else `HEAD`, which is also what git uses for a gone upstream) as the valve reference and run `git merge-base --is-ancestor refs/heads/<branch> <reference>` (exit 0 means contained).
     * **Contained**: `-d` passes; the step-6 plan uses `-d`.
     * **Not contained**: `-d` would refuse with "not fully merged" even though containment in `<base>` is proven (`references/rationale.md` lists the common shapes). The step-6 plan uses `-D` for this case and carries a reason line naming the reference and the proof (`git log <base>..<branch>` empty). Do NOT check out `<base>` to make `-d` pass; see Hard rules.

4. **Render the findings inline** before acting:
   ```
   branch  : <branch>            tip <short-sha>
   base    : <base>
   merged  : yes | upstream only (contained in origin/<base>; local <base> behind) | no (<n> commit(s) not in <base>)
   pushed  : yes | no (<n> commit(s) not on origin) | upstream deleted on origin | upstream present on origin, not fetched here | upstream unverified | never pushed (<n> commit(s) beyond <base> exist only here)
   remote  : origin/<branch> exists | exists, holds <n> commit(s) not in <base> | absent | unverified (refresh failed)
   valve   : -d passes (<reference> contains tip) | -D required (<reference> does not contain tip; merged into <base> verified)
   ```
   For the remote-only scope, omit the `merged` and `valve` lines. When not fully merged, list the unmerged commits (the step-2 `<base>..<branch>` read, capped at 10 with an overflow count) so the user sees exactly what the ref is holding. Likewise list the step-2 `<base>..origin/<branch>` commits when non-empty.

5. **Unmerged opt-in.** If the branch is not fully merged, deleting it is heavy to undo (step 3), so require an explicit in-turn opt-in (`references/terms.md`) naming the force delete and the branch. A request that already says so ("force delete `<branch>`", or `-D` for that branch) counts, unless some unmerged commit exists only in this clone (`git log --oneline refs/heads/<branch> --not refs/heads/<base> --exclude=origin/<branch> --remotes=origin` non-empty; drop the `--exclude` only when the step-2 refresh exited 0, since otherwise a stale `origin/<branch>` would count commits origin no longer holds): then only the reflog could recover it, so ask even so, listing those commits. Ask once with a choice question: **force delete `<branch>`** / **stop, merge first**. A generic yes, a plain "delete", or an earlier turn's approval does NOT count. Without one, STOP and suggest `git-merge` first.

6. **Settle the scope and the commands.** No question for the local delete (step 8 prints the recovery command); when agent-initiated (`references/terms.md`), render the commands and ask once (scopes below plus **abort**). Every remote delete is `git push --force-with-lease=refs/heads/<branch>:<remote-sha> origin --delete refs/heads/<branch>`, where `<remote-sha>` is the step-2 `refs/remotes/origin/<branch>` value, spelled out in full in the rendered command. Origin rejects it with `stale info` when the branch moved since step 2; the full `refs/heads/<branch>` keeps a same-name tag on origin from failing it. A remote delete is available ONLY when the step-2 refresh exited 0 and `origin/<branch>` resolved; otherwise report why the remote was left.
   * **local only** (the default): `git branch -d <branch>` (or `-D` when step 5 was opted into, or when the step-3 valve prediction says `-d` would refuse a fully merged branch; the report carries the reason line either way). When `origin/<branch>` exists, the report says it was left in place.
   * **local and remote**, only when the request names the remote: the remote delete, then the local one. A merged remote branch is restored by pushing its SHA, so it needs no question. When the step-2 `<base>..origin/<branch>` read is non-empty, the remote branch holds commits that neither the base nor this clone's branch carries (typically a collaborator's push), and deleting it drops them from origin for good: ask once, offering **local and remote, dropping <n> commit(s) on `origin/<branch>`** (never marked recommended) beside **local only**; a typed "yes, delete `origin/<branch>` with its commits" also counts, a generic yes does not. Without that opt-in, delete locally only and suggest `git-merge` first.
   * **remote only**, only when the request asks for it: the remote delete alone, allowed for the current branch, an unmerged branch, and a branch only origin has. When the step-2 remote-only read is non-empty, the delete drops commits no local branch holds: ask once, offering **remote only, dropping <n> commit(s) on `origin/<branch>`** beside **abort**, under the same opt-in rule.

7. **Execute** the step-6 commands in order: the remote delete first, so a remote failure leaves the local branch intact. If the remote delete fails, do NOT run the local delete. Capture output verbatim. A remote delete rejected with `stale info` means someone pushed to the branch after step 2: the remote branch stays, and the fix is to re-run from step 2 so the new commits are read and classified, never to retry with a fresh SHA.

8. **Report.** Show the commands run, the deleted branch name, the tip SHA recorded in step 2, and the recovery command `git branch <branch> <tip-sha>` (valid until the reflog entry expires). State whether the remote counterpart was deleted (recovery: `git push origin <remote-sha>:refs/heads/<branch>`) or left in place.

# Hard rules

* NEVER act on a target or base whose exact spelling step 1 did not confirm, and compare protected, current, and worktree names ignoring case, so `Main`, `DEVELOP`, and `Support/x` are protected too.
* NEVER delete `main`, `develop`, or anything matching `support/*`, locally or on origin, under any opt-in. This is independent of the workflow variant: `trunk-solo` declaring "Protected: none" relaxes who may commit to a trunk, not whether the trunk may be destroyed.
* NEVER delete the current HEAD or a branch checked out in another worktree locally, and NEVER check out another branch to make a deletion possible. STOP and let the user switch; only the remote-only scope may target them.
* NEVER pass `git branch -D` on a branch step 3 classified as unmerged without the step-5 explicit in-turn opt-in naming that branch, even in a bulk cleanup; one opt-in never covers the set. The only other `-D` is the step-3 valve-prediction case on a FULLY MERGED branch, and the report carries its reason line.
* NEVER delete a remote branch as a side effect of a local deletion, or in the merged-branch sweep. The remote is deleted only when the request names it (step 6).
* NEVER delete a remote branch that holds commits not in `<base>` (local and remote) or on no local branch (remote only) without the step-6 explicit in-turn opt-in naming the remote.
* NEVER delete a remote branch without first refreshing its tracking ref (step 2), and NEVER pass a force flag to `git push`. The one exception is the step-6 remote delete's `--force-with-lease=refs/heads/<branch>:<remote-sha>`, ONLY with the SHA read in step 2; a bare `--force-with-lease`, `--force`, or a `+` refspec stays forbidden.
* NEVER resolve a branch by its short name in a `rev-parse`, `log`, or `merge-base` read; spell `refs/heads/<name>` or `refs/remotes/origin/<name>` so a same-name tag cannot answer instead.
* NEVER classify a target from a `git log` range that exited non-zero, and NEVER classify at all when `<base>` does not resolve locally; step 2 STOPS first.
* NEVER bulk-delete by a pattern of your own (`git branch --merged | xargs git branch -d`). Unnamed targets go only through the merged-branch sweep, which renders the set and asks once before deleting; a silent pattern sweep hides the one branch the user cared about. Named targets follow the steps, where a local delete needs no question.
* NEVER rewrite history, expire the reflog, or run `git gc` to "finish" a deletion.
* If a deletion fails for any reason, report it verbatim and stop. Do not escalate from `-d` to `-D` on failure: step 3 already predicted the valve, so a refusal means a ref moved since the gather. Re-run from step 2.
