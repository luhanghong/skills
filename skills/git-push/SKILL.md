---
name: git-push
description: Pushes a local branch to origin, the current branch by default or any local branch the user names. Use for "push", "push main", "push feature/foo", "force push feature/foo", publishing a branch, or sharing commits. For tags use git-tag; when origin has commits the branch lacks, use git-pull or git-merge first.
compatibility: Requires git 2.22 or later and a POSIX shell (Git Bash on Windows).
---

# Goal

Publish a local branch to `origin` safely. The skill performs the push only.

# When NOT to use

* There is nothing committed yet: `git-commit`.
* The remote has commits the local branch lacks: `git-pull` (clean fast-forward) or `git-merge` (divergence), then re-run this skill.
* The user needs a new branch first: `git-branch-create`.

# Procedure

Terms such as choice question, independent reads, invoke, and suggest follow `references/terms.md`; in a non-interactive session every gate ends this skill.

Run every command in this skill in a POSIX shell; the redirections used across this skill family are POSIX syntax and break under PowerShell. Read `references/rationale.md` when the user asks why the skill works this way.

1. **Resolve target branch.**
   * A branch named by the user in the current turn wins ("push main", "push feature/foo").
   * Else default to the current branch: `git branch --show-current`. Empty output means detached; an unborn zero-commit branch prints its name normally. Unlike `git symbolic-ref --short HEAD`, it never prints a disambiguated `heads/<branch>` when a tag shares the branch name.
   * If no name was given AND HEAD is detached, STOP and ask with a choice question which local branch to push. Do not guess.
   * **Exact name check**, before any other step, for `<branch>`, including the current branch (skip only when `<branch>` is the current branch and `git rev-parse --verify --quiet HEAD` prints nothing, as on an unborn branch): require `[ "$(git for-each-ref --format='%(refname)' "refs/heads/<branch>")" = "refs/heads/<branch>" ]`. On failure, STOP: list the local branches whose names match ignoring case (`git for-each-ref --format='%(refname:lstrip=2)' refs/heads/ | grep -ixF -- <branch>`), or say there is no local `<branch>`. When `<branch>` is the current branch, suggest `git checkout <exact-name>`.

2. **Gather state.** Local reads name the branch as `refs/heads/<branch>`: a tag sharing the short name would otherwise win, and `git log` then silently lists the tag's history. First batch. Run these independent reads:
   * `git status --short` (working-tree state).
   * The split-push-URL check: run `sh "<skill-dir>/scripts/push-url.sh"`. It prints `same`, or one `split <push-url>` line per push URL that differs from the fetch URL after normalizing both. Each `split` line means the push lands somewhere other than the fetch URL every read here describes: record it for step 7. Exit 2 means no origin; the fetch below handles that.
   * `git rev-parse --verify --quiet refs/heads/<branch>` (local branch exists). No output means there is nothing to push: an unborn current branch has no commits yet (suggest `git-commit`), and any other name has no local branch (say so). STOP in both cases, before any range read; a range read against a missing ref exits 128 with empty output that step 5 would misread as "up to date".
   * `git fetch --no-tags origin +refs/heads/<branch>:refs/remotes/origin/<branch>` (refresh the remote ref). The explicit refspec writes `refs/remotes/origin/<branch>` even in a `--single-branch` or shallow clone whose configured fetch refspec does not cover `<branch>`; its `+` force-updates only that remote-tracking ref, as the default refspec does, and `--no-tags` stops the tag auto-follow an explicit refspec would otherwise trigger. An exit 128 with `couldn't find remote ref` is NOT an error here: the branch is absent on origin, either never pushed (first push) or deleted there after an earlier push (a merged PR with auto-delete, or a teammate's cleanup). Tell the two apart with `git rev-parse --verify --quiet refs/remotes/origin/<branch>`: a hit after that failed fetch is a STALE remote-tracking ref (a failed fetch never prunes), and it no longer describes anything on the server. Record both shapes as the first-push case and skip the two `git log` range reads below; without the ref they exit 128 and print nothing, and against a stale ref the about-to-land list comes back empty and step 5 would wrongly report the remote as up to date. An exit with `'origin' does not appear to be a git repository` means the repo has no origin remote: suggest `git remote add origin <url>` (user-run), recommend a transport per `references/remote-setup.md`, and STOP. Any other non-zero exit (network, auth, proxy): surface stderr verbatim and STOP.

   Then, when the fetch succeeded (so `refs/remotes/origin/<branch>` is current), run these independent reads. Spell the remote side in full: a short `origin/<branch>` resolves to a local branch of that name first.
   * `git log refs/remotes/origin/<branch>..refs/heads/<branch> --oneline` (commits about to land).
   * `git log refs/heads/<branch>..refs/remotes/origin/<branch> --oneline` (remote-only commits; non-empty means non-fast-forward).
   * `git rev-parse refs/remotes/origin/<branch>` (the remote tip; a force push binds its lease to this SHA).

   In the first-push case, produce the about-to-land list with `git log refs/heads/<branch> --oneline --not --exclude=origin/<branch> --remotes=origin` instead, capped at 20 lines with an overflow count; there is nothing remote-only to check. It lists only the commits no `origin/*` ref in this clone already reaches, so a branch cut from `main` does not re-list the whole trunk history. The `--exclude` (which must come before `--remotes`, and whose pattern is relative to `refs/remotes/`, so the full form would match nothing) drops a stale `origin/<branch>`, whose commits the server no longer holds on that branch; it is a no-op when that ref does not exist. An empty list is valid: the push only creates `<branch>` on origin at a commit origin already has. With a stale ref, add one line to the step-7 question: `origin/<branch>` is stale, the remote branch is gone, and this push re-creates it (the push refreshes the ref; `git-fetch` prunes stale refs in bulk). When the branch vanished because its PR merged, re-creating it is usually not what the user wants: say so, and suggest `git-branch-delete` for the local leftover.

   A non-zero exit from any of these reads is an error, never an empty list: surface it verbatim and stop.

3. **Protected-branch check.** Read the `Workflow:` line in `.gitmessage`'s "Workflow Variant" section to get the protected set. When no variant is declared, or the line carries an unrecognized value (such as the shipped `<not recorded>` placeholder), assume `git-flow`; do not infer a permissive one here. Nothing infers the variant: `git-commit` (on a trunk branch) and `repo-init` ask the user and record the answer.

   | Variant | Protected set |
   |---|---|
   | `git-flow` | `main`, `develop`, `support/*` |
   | `github-flow` | `main`, `support/*` |
   | `trunk-solo` | none |

   This table is a convenience copy. `.gitmessage`'s "Protected Branches" section is normative; when the two disagree, follow `.gitmessage` and say so.

   Compare names ignoring case: `Main`, `DEVELOP`, and `Support/x` count as protected. If `<branch>` is in that set, the push needs an explicit in-turn opt-in (`references/terms.md`), and step 7 asks for it even when the request named the branch: a protected branch cannot be force-pushed back, so a wrong push is undone only by a revert commit that others may already have pulled. Choosing the step-7 option, or a typed reply naming the direct push and `<branch>`, counts; a generic yes, or an opt-in from an earlier turn, does NOT. When the user declines, refuse and explain the alternatives:
   * Land the commits through a PR or MR instead: move them onto a short-lived branch (`git-branch-create`), push that branch with this skill, and open the PR or MR against `<branch>`.
   * Or re-ask with the explicit in-turn opt-in above. Merging locally first does not help: `<branch>` stays protected, and `git-merge` gates a protected target the same way.

   If the set is empty (`trunk-solo`), skip this check and proceed to step 4. Pushing the trunk is that variant's normal path; the step-10 report still shows exactly what landed.

4. **Refuse on non-fast-forward.** If the step-2 remote-only list is non-empty, the remote has commits the local branch lacks. Unless the force-push exception below applies, STOP, show both lists, and choose the suggestion by local state:
   * About-to-land list empty (no unpublished local commits): suggest `git-pull` with `<branch>`, which fast-forwards cleanly; re-run this skill afterwards.
   * Both lists non-empty (diverged): suggest `git-merge` with source=`origin/<branch>`, target=`<branch>` (a skill argument, which `git-merge` resolves itself); its step 7 owns any checkout. Re-run this skill afterwards.

   **Force-push exception.** The request itself names the force push and `<branch>` ("force push feature/foo"); for this action the request counts as the explicit in-turn opt-in, and nothing else does. Then, instead of stopping:
   * The lowercased `<branch>` must start with `feature/`, `bugfix/`, `hotfix/`, or `release/`. Refuse every other name, and always `main`, `develop`, and `support/*`, under every variant.
   * For `release/*`, run `git tag --list 'v*' --contains <remote-sha>`, with the step-2 remote tip. Any output means a release tag already contains what origin holds: refuse. The read covers the tags this clone knows; say so, and suggest `git-fetch` first when tags may be stale.
   * Step 7 uses the force command, and the step-10 report lists the remote-only commits as dropped from origin.

5. **Refuse when nothing to push.** If the step-2 fetch succeeded, the about-to-land list is empty, and step 4 took no force-push exception, tell the user the remote is already up to date and stop. This never applies to the first-push case, stale ref included: an upstream configured on the local branch says nothing about whether the remote branch still exists.

6. **Handle dirty tree.**
   * `git status --short` non-empty: proceed, and note in the report that uncommitted changes are not part of this push (suggest `git-commit` when HEAD equals the target).

7. **Ask only when needed, then pick the command.** A requested push to an unprotected branch runs without a question: the commits are known, and the step-10 report lists them. Ask once with a choice question (confirm / **abort**) only when one of these holds, rendering the about-to-land list (on first push the capped `git log refs/heads/<branch> --oneline --not --exclude=origin/<branch> --remotes=origin`; when empty, say the push creates `<branch>` on origin at `<sha>` with no new commits) and the exact command first:
   * **Protected branch** (step 3): label the confirm option `push <n> commit(s) to protected <branch>`; choosing it is the step-3 opt-in.
   * **Split push URL** (step 2): show the fetch URL and each push URL above the command, say the commit lists were read from the fetch side, and label the confirm option `push to <push-url>`; a typed reply must name that URL, and a bare "push" does not count.
   * **Re-creating a deleted remote branch** (the step-2 stale-ref case): label the confirm option `re-create <branch> on origin`.
   * **Agent-initiated** (`references/terms.md`).

   When several hold, ask one question whose confirm label covers each. The commands:
   * **First push (never pushed, or re-publish after a remote delete), current HEAD == target**: `git push --no-follow-tags -u origin refs/heads/<branch>:refs/heads/<branch>` (sets or refreshes tracking to `origin/<branch>`).
   * **First push, current HEAD != target**: `git push --no-follow-tags origin refs/heads/<branch>:refs/heads/<branch>`; afterward advise `git branch --set-upstream-to=refs/remotes/origin/<branch> <branch>` if they want tracking on the local ref.
   * **Remote branch present, fast-forward**: `git push --no-follow-tags origin refs/heads/<branch>:refs/heads/<branch>`.
   * **Force push** (the step-4 exception): `git push --no-follow-tags --force-with-lease=refs/heads/<branch>:<remote-sha> origin refs/heads/<branch>:refs/heads/<branch>`, with the step-2 remote tip spelled out in full. Origin rejects it with `stale info` when the branch moved since step 2.

   The full-ref refspec is always present: a bare `<branch>` fails with `src refspec <branch> matches more than one` when a tag shares the name. `--no-follow-tags` is always present: a user-level `push.followTags=true` would otherwise publish every annotated tag reachable from the pushed commits, bypassing `git-tag`'s separate push gate.

8. **Run the push.** Execute the step-7 command exactly. Capture output verbatim.

9. **Handle failures. Do NOT retry blindly.**
   * **Server-side branch protection rejection**: surface the rule output. Do NOT attempt to bypass (no `--force`, no deploy-key swap). The user must disable the rule, push via a PR, or contact a maintainer.
   * **Non-fast-forward or `stale info` rejection** (a race between step 2 and step 8): re-fetch, surface the new divergence per step 4, stop. Never retry a force push with a fresh SHA; a re-run reads and lists the new commits first.
   * **Auth, network, or hook**: surface the error verbatim and stop.

10. **Report success.** Show:
    * The exact command run, the pushed range (`<old-sha>..<new-sha>`) or `[new branch]` on first push, and the commits that landed (the step-2 about-to-land list).
    * The undo: a first push of a short-lived branch is removed with `git-branch-delete` in its remote-only scope, which keeps the local branch; for a first push of a protected name (`main`, `develop`, `support/*`), which `git-branch-delete` never deletes, say that no skill undoes it: the user removes it on the forge by hand, or leaves it; a force push is undone with `git push --no-follow-tags --force-with-lease=refs/heads/<branch>:<new-sha> origin <old-sha>:refs/heads/<branch>`; otherwise a revert commit, or on a short-lived branch a force push requested as in step 4.
    * Branch name and upstream, with the active workflow variant in parentheses (for example `main (trunk-solo)`). Naming it is what makes an unprotected trunk visible; without it a user has no way to notice that nothing is guarding `main`.
    * `git log --oneline -5 refs/heads/<branch>` so the user can confirm what the remote holds.

# Hard rules

* NEVER use `--force` or `--force-with-lease` on `main`, `develop`, or `support/*`, under any workflow variant and with or without an opt-in: `.gitmessage` forbids force push and history rewrite there, including under `trunk-solo`. On other branches, where `.gitmessage` permits it (`feature/*`, `bugfix/*`, `hotfix/*`, and `release/*` before its first release tag, checked in step 4), force-push only through the step-4 exception: an explicit in-turn opt-in naming the force push and `<branch>`, and only as `--force-with-lease=refs/heads/<branch>:<remote-sha>` with the SHA read in step 2. A bare `--force`, a bare `--force-with-lease`, or a `+` push refspec stays forbidden; a generic yes or earlier-turn approval does not count. The `+` on the step-2 fetch refspec is not a push force: it updates only the `origin/<branch>` remote-tracking ref.
* NEVER push tags from this skill. Every push command carries `--no-follow-tags`, so `push.followTags` config cannot sweep tags along; tags go through `git-tag`.
* NEVER push to a branch the active workflow variant protects without the step-7 question answered with an explicit in-turn opt-in naming the direct push and the branch, even when the request named the branch. A generic yes or prior-turn approval does not count. The protected set comes from `.gitmessage`, names match it ignoring case, and an undeclared or unrecognized variant value means `git-flow` (the strictest), never the most permissive.
* NEVER act on a branch name, user-supplied or current, that fails the step-1 exact name check.
* NEVER relax the protected set on inference alone. Only a `Workflow:` line in `.gitmessage`, or an in-turn statement from the user, changes it.
* NEVER read `origin/<branch>` by its short name; spell `refs/remotes/origin/<branch>`.
* NEVER auto-resolve a rejection (non-fast-forward, branch protection, hook failure) by force-pushing, rebasing destructively, deleting commits, or any other workaround. A rejection means STOP-and-explain.
* NEVER recommend `git pull --rebase` as the fix for a non-fast-forward. Rebase rewrites history and is forbidden across this skill family; suggest `git-pull` or `git-merge` per step 4.
* NEVER skip the step-7 question when one of its conditions holds, and NEVER omit the landed commit list from the step-10 report.
* This skill does NOT commit, merge, rebase, or rescue commits onto another branch. Surface the situation and suggest the matching skill (`git-commit`, `git-merge`, `git-pull`, `git-branch-create`) without running it.
* If the push fails for any reason, report the failure verbatim. Let the user diagnose.
