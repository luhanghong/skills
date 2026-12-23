---
name: git-pull
description: Fast-forwards a local branch from origin, the current branch by default or any local branch the user names; a branch that is not checked out moves without touching the working tree. Use for "pull", "pull main", "pull feature/foo", or updating a branch with new origin commits. When the branch and origin have diverged, use git-merge instead.
compatibility: Requires git 2.22 or later and a POSIX shell (Git Bash on Windows).
---

# Goal

Bring a local branch up to date with `origin/<branch>` via fast-forward only. When the requested branch is the current HEAD the pull updates the working tree; otherwise the skill updates the local branch ref without checking it out.

# When NOT to use

* Local and remote have diverged: this skill STOPS and suggests `git-merge` with `origin/<branch>` as the source.
* The user wants local commits published: `git-push`.
* The user wants remote state inspected without integrating anything: `git-fetch`.

# Procedure

Terms such as choice question, independent reads, invoke, and suggest follow `references/terms.md`; in a non-interactive session every gate ends this skill.

Run every command in this skill in a POSIX shell; the redirections used across this skill family are POSIX syntax and break under PowerShell. Read `references/rationale.md` when the user asks why the skill works this way.

1. **Resolve target branch.**
   * A branch named by the user in the current turn wins ("pull main", "pull feature/foo").
   * Else default to the current branch: `git branch --show-current`. Empty output means detached; an unborn zero-commit branch prints its name normally. Unlike `git symbolic-ref --short HEAD`, it never prints a disambiguated `heads/<branch>` when a tag shares the branch name.
   * If no name was given AND HEAD is detached, STOP and ask with a choice question which local branch to pull. Do not guess.
   * **Name format check**, first, for a user-supplied `<branch>`: require `[ "$(git check-ref-format --branch "<branch>" 2>/dev/null)" = "<branch>" ]` (equality also rejects `@{-1}`, which the command expands) and that the name contains none of `*`, `?`, `[`. On failure, STOP: `<branch>` is not a valid branch name. Step 2 puts the name into a fetch refspec, where `feature/*` becomes a glob that force-updates every matching `origin/*` tracking ref.
   * **Exact name check**, before any other step, for `<branch>`, including the current branch (skip only when `<branch>` is the current branch and `git rev-parse --verify --quiet HEAD` prints nothing, as on an unborn branch): require `[ "$(git for-each-ref --format='%(refname)' "refs/heads/<branch>")" = "refs/heads/<branch>" ]`. On failure, list the names that match ignoring case: local branches (`git for-each-ref --format='%(refname:lstrip=2)' refs/heads/ | grep -ixF -- <branch>`) and the current branch, which may be unborn. Any match: STOP, name the matches, and ask for the exact name (for the current branch, suggest `git checkout <exact-name>`); a case variant resolves to another branch's ref on a case-insensitive filesystem (Windows, default macOS). No match: `<branch>` does not exist locally in any case; continue to step 2, whose missing-branch route applies.

2. **Gather state for the target branch.** Local reads name the branch as `refs/heads/<branch>`: a tag sharing the short name would otherwise win, and `git log` then silently lists the tag's history. First batch. Run these independent reads:
   * `git status --short` (working-tree state).
   * `git rev-parse --verify --quiet refs/heads/<branch>` (local branch exists). No output means either an unborn branch (`<branch>` is the step-1 current branch and has zero commits) or a branch that does not exist locally.
   * `git fetch --no-tags origin +refs/heads/<branch>:refs/remotes/origin/<branch>` (refresh the remote ref). The explicit refspec writes `refs/remotes/origin/<branch>` even in a `--single-branch` or shallow clone whose configured fetch refspec does not cover `<branch>`; its `+` force-updates only that remote-tracking ref, as the default refspec does, and `--no-tags` stops the tag auto-follow an explicit refspec would otherwise trigger. Route a non-zero exit before proceeding:
     * `couldn't find remote ref` (exit 128): `<branch>` is absent on origin, so there is nothing to pull. When the local probe found it, it was never pushed: say so, suggest `git-push` to publish it, and STOP. When the probe also missed, the name exists on neither side: say so and STOP.
     * `'origin' does not appear to be a git repository`: the repo has no origin remote. Suggest `git remote add origin <url>` (user-run), recommend a transport per `../git-push/references/remote-setup.md`, and STOP.
     * Anything else (network, auth, proxy): surface stderr verbatim and STOP.

   Route the local-branch probe before any range read, since a range read against a missing ref exits 128 with empty output that would look like "up to date":
   * **Missing locally, not the current branch** (only reached when the step-1 exact name check found no case variant): say `<branch>` has no local branch, render `git branch --track <branch> refs/remotes/origin/<branch>` for the user to run themselves, and STOP. `git-branch-create` does not fit: it only creates new `<type>/...` names and refuses `main`, `develop`, and `support/*`. The created branch already sits at the remote tip with tracking set, so a re-run of this skill reports it up to date.
   * **Unborn current branch**: every commit on `origin/<branch>` is incoming and nothing is local-only. Read the incoming list with `git log refs/remotes/origin/<branch> --oneline`, capped at 20 lines with an overflow count, and go to step 4 (step 3 does not apply).

   Otherwise, after the fetch completes, run these independent reads. Spell the remote side in full: a short `origin/<branch>` resolves to a local branch of that name first.
   * `git log refs/heads/<branch>..refs/remotes/origin/<branch> --oneline` (incoming commits).
   * `git log refs/remotes/origin/<branch>..refs/heads/<branch> --oneline` (local-only commits).

   A non-zero exit from either read is an error, never an empty list: surface it verbatim and stop.

3. **Classify and refuse on no-op or non-fast-forward.**
   * **Both lists empty**: already up to date with `origin/<branch>`. STOP and say so.
   * **Only local-only non-empty**: local is ahead, remote has nothing new. STOP; suggest `git-push` if they want to publish.
   * **Both lists non-empty (divergence)**: integration would need a non-fast-forward merge. STOP, show both lists, and suggest `git-merge` with source=`origin/<branch>`, target=`<branch>`; its step 7 owns any checkout. This skill runs no checkout and never produces the merge commit itself.
   * **Only incoming non-empty**: fast-forward is possible; proceed.

4. **Handle dirty tree.**
   * Current HEAD equals the target AND `git status --short` non-empty: proceed without asking. git refuses the fast-forward when a local edit touches an incoming file (step 7 handles that), and carries untouched edits along. Note the dirty tree in the report. Do NOT stash.
   * Current HEAD differs from the target: the working tree is untouched; mention this in the plan output and proceed.
   * Unborn current branch: `--no-overwrite-ignore` does not protect a merge into an unborn branch, so list the incoming paths that already exist on disk, plus any parent directory of one that exists as a file or symlink. Any output: STOP, list them, and ask the user to move or back them up; never delete them.
     ```
     top=$(git rev-parse --show-toplevel) &&
     git ls-tree -r -z --full-tree --name-only refs/remotes/origin/<branch> | tr '\0' '\n' |
       while IFS= read -r p; do
         q=$p
         while :; do
           if [ -L "$top/$q" ] || { [ -e "$top/$q" ] && { [ "$q" = "$p" ] || [ ! -d "$top/$q" ]; }; }; then
             echo "file in the way: $q"; break
           fi
           case $q in */*) q=${q%/*} ;; *) break ;; esac
         done
       done | sort -u
     ```

5. **Pick the command.** No question: a fast-forward only adds commits the user asked to receive, and the step-8 report shows how to undo it. When the skill is agent-initiated (`references/terms.md`), first render the incoming list and the command and ask once (**pull** / **abort**).
   * **Current HEAD == target**: `git merge --ff-only --no-overwrite-ignore refs/remotes/origin/<branch>` (step 2 already fetched). This also covers the unborn current branch, where it creates the branch at `origin/<branch>`. `--no-overwrite-ignore` makes the merge fail instead of silently replacing an ignored local file (such as `.env`) that the incoming commits track; `git status --short` never shows ignored files.
   * **Current HEAD != target**: `git fetch . refs/remotes/origin/<branch>:refs/heads/<branch>` (local-only refspec; step 2 already refreshed `origin/<branch>`, so no second network round-trip, the full destination ref cannot be mistaken for a same-name tag, and without a leading `+` the refspec stays fast-forward-only).

6. **Run the pull.** Execute the step-5 command exactly. Capture output verbatim.

7. **Handle failures. Do NOT retry blindly.**
   * **Non-fast-forward rejection** (a race between step 2 and step 6): re-fetch, surface the new divergence per step 3, stop, and suggest `git-merge`.
   * **"Your local changes would be overwritten"**: surface verbatim, suggest `git-commit` first, stop. Do NOT auto-stash.
   * **"untracked working tree files would be overwritten"**: surface verbatim and stop. The listed files, often ignored ones such as `.env`, would be replaced by tracked versions; the user moves or backs them up first. Never delete them or drop `--no-overwrite-ignore`.
   * **Network or auth**: surface verbatim and stop.

8. **Report success.** Show:
   * The pulled range (`<old-sha>..<new-sha>`), or the new tip alone for an unborn branch, and the commits that landed (the step-2 incoming list).
   * The exact command run, and the undo: `git reset --keep <old-sha>` for the current-HEAD case, `git branch -f <branch> <old-sha>` for the off-HEAD case (no undo line for an unborn branch, which had no tip).
   * The target branch name, and whether the working tree was updated (current-HEAD case) or only the branch ref (off-HEAD case).
   * `git log --oneline -5 refs/heads/<branch>` so the user can confirm the new tip.

# Hard rules

* NEVER use `--force`, `--rebase`, a `+` refspec that writes a local branch (`+<branch>:<branch>`), or any flag that rewrites history. The skill is fast-forward only; the step-2 `+refs/heads/<branch>:refs/remotes/origin/<branch>` updates only the remote-tracking ref.
* NEVER auto-resolve a non-fast-forward by rebasing, merging another branch in, or stashing. Divergence means STOP and suggest `git-merge`.
* NEVER read `origin/<branch>` by its short name in a git command; spell `refs/remotes/origin/<branch>`.
* NEVER act on a branch name, user-supplied or current, whose case variant the step-1 exact name check found, and NEVER put a name that fails the step-1 format check into a refspec.
* NEVER drop `--no-overwrite-ignore` from the step-5 fast-forward or skip the step-4 unborn-branch check, and never delete or move a file that blocks either; ignored files are user data.
* NEVER touch the working tree of a branch that is not the current HEAD. Use `git fetch . refs/remotes/origin/<branch>:refs/heads/<branch>` for off-HEAD targets; never `git checkout` to switch first.
* NEVER omit the incoming commit list and the undo command from the step-8 report; they replace a pre-pull confirmation.
* NEVER draft a commit message here, and NEVER write one to a file (no `tmp/commit_msg.txt`, no `.git/COMMIT_EDITMSG` pre-population, no scratch file). When a merge commit is required, suggest `git-merge`, which keeps its draft inline in chat only.
* NEVER allow an AI tool, model, agent, or vendor co-author trailer into any merge commit produced by the `git-merge` run this skill suggests. That message MUST follow `.gitmessage`, stay in concise bullet form, and stay human-authored.
* If the pull fails for any reason, report the failure verbatim. Let the user diagnose.
