---
name: git-merge
description: >-
  Merges a source branch into a target with git merge --no-ff, always
  producing a merge commit whose message is drafted inline per .gitmessage,
  and concludes a merge left in progress. Use for "merge X into Y", "merge
  X", "finish the merge", or the divergence merge that git-pull or git-push
  suggests. Local only; never pushes, rebases, or resolves conflicts.
compatibility: Requires git 2.22 or later and a POSIX shell (Git Bash on Windows).
---

# Goal

Run a single `git merge --no-ff <source>` against the current HEAD, then commit the merge with a `.gitmessage`-compliant message drafted inline. Every merge generates a merge commit, so the source branch's topology stays visible in `git log --graph`.

The only network calls are the step-3 per-ref `git fetch` refreshes of `origin/<ref>` remote-tracking refs; another remote (such as `template`) is never fetched here. A stale or diverged local ref stops the merge (step 4) before HEAD moves.

The merge commit message follows `.gitmessage` through `git-commit`'s message spec (see the Reference section).

# When NOT to use

* The branch only needs to catch up with its own remote and has no local commits: `git-pull` fast-forwards without a merge commit.
* The user wants remote state inspected broadly: `git-fetch`.
* The user wants the merge result published: `git-push`.
* The source branch is already merged and only needs removing: `git-branch-delete`.
* The repo declares `trunk-solo` in `.gitmessage` and the user simply wants their work on the trunk: committing directly on `main` is that variant's sanctioned path, so `git-commit` is the whole answer and no merge is involved.

# Procedure

Terms such as choice question, independent reads, invoke, and suggest follow `references/terms.md`; in a non-interactive session every gate ends this skill.

Run every command in this skill in a POSIX shell; the redirections and heredocs used across this skill family are POSIX syntax and break under PowerShell.

**Resume first.** Run `git rev-parse -q --verify MERGE_HEAD`. No output: start at step 1. A SHA means a merge is in progress on the current branch (after step-11 conflicts or a hook failure, or one `git-commit` refused to conclude); skip steps 1 to 9:
* `git diff --name-only --diff-filter=U` prints paths: list them and STOP. The user resolves them and runs `git add` on each, then re-runs this skill, or backs out with `git merge --abort` themselves.
* HEAD is detached (`git branch --show-current` prints nothing) or a rebase is underway (the `rebase-merge` or `rebase-apply` directory under `git rev-parse --git-path` exists): STOP; the user finishes that operation.
* The request names a source or target other than the merge in progress (its source is the quoted ref on the first line of the file `git rev-parse --git-path MERGE_MSG` prints, without its `refs/heads/` or `refs/remotes/` prefix; its target is the current branch): STOP and describe that merge (both names and `git log --oneline HEAD..MERGE_HEAD`); the user finishes it ("finish the merge") or backs out with `git merge --abort`, then re-asks.
* Otherwise the target is the current branch. Unless this skill's earlier run in this conversation passed the step-1 protected-target gate for this merge, apply that gate to the current branch as for the single-branch form. Reuse the step-8 draft from the conversation; without one, draft it per step 8 from `git log --oneline HEAD..MERGE_HEAD` and the MERGE_MSG source name. Run only the step-10 `git commit -F -` heredoc, never `git merge` again; handle failures per step 11 and report per step 12, where `<old-tip>` is the new commit's first parent.

1. **Resolve source and target.**
   * **Explicit form** ("merge X into Y" / "merge X to Y" / "merge X onto Y"): source=X, target=Y.
   * **Single-branch form** ("merge X"): source=X, target=the current branch (matching plain `git merge X` semantics), read with `git branch --show-current`. Empty output means HEAD is detached and there is no target yet: skip the gate below; step 2 asks for one before anything else runs.
   * **No-arg form** ("merge"): STOP and ask with a choice question for both. Do not guess.
   * If `source == target`, refuse with a one-line explanation.
   * **Classify the source.** Run `git remote` once. A source of the form `<remote>/<branch>` whose `<remote>` that output lists (for example `origin/main`, or `template/main` after `git remote rename origin template`) is a *remote-tracking* source; any other source, such as `feature/foo` in a repo with no `feature` remote, is a *local* source. When both `refs/heads/<source>` and `refs/remotes/<source>` resolve (`git rev-parse --verify --quiet` on each), ask with a choice question which one is meant (**local branch** / **remote-tracking ref**); do not guess.
   * **Exact name check**, before any other step, for every local branch name (`<target>`, even when it is the current branch, a local `<source>`, and a step-2 alternate target; skip only a current-branch `<target>` while `git rev-parse --verify --quiet HEAD` prints nothing): require `[ "$(git for-each-ref --format='%(refname)' "refs/heads/<b>")" = "refs/heads/<b>" ]`. On failure, STOP: list the local branches whose names match ignoring case (`git for-each-ref --format='%(refname:lstrip=2)' refs/heads/ | grep -ixF -- <b>`), or say there is no local `<b>`; for a current-branch `<target>`, suggest `git checkout <exact-name>`. On a case-insensitive filesystem `Main` resolves to `main` (also as HEAD after `git checkout Main`), so the merge would land on `main` past the gate below; the equality is needed because `for-each-ref` also matches branches under `refs/heads/<b>/`.
   * **Full refs.** Local reads and the merge itself name each side by its full ref, so a tag sharing the short name cannot be picked instead: `<target-ref>` is `refs/heads/<target>`, and `<source-ref>` is `refs/remotes/<source>` for a remote-tracking source, else `refs/heads/<source>`.
   * **Protected-target gate.** Read the `Workflow:` line in `.gitmessage`'s "Workflow Variant" section to get the protected set. When no variant is declared, or the line carries an unrecognized value (such as the shipped `<not recorded>` placeholder), assume `git-flow`; do not infer a permissive one here. Nothing infers the variant: `git-commit` (on a trunk branch) and `repo-init` ask the user and record the answer.

     | Variant | Protected set |
     |---|---|
     | `git-flow` | `main`, `develop`, `support/*` |
     | `github-flow` | `main`, `support/*` |
     | `trunk-solo` | none |

     This table is a convenience copy. `.gitmessage`'s "Protected Branches" section is normative; when the two disagree, follow `.gitmessage` and say so.

     Compare names ignoring case: `Main`, `DEVELOP`, and `Support/x` count as protected. A merge commit on a protected target is a direct commit there, so if `<target>` is in that set, require an explicit in-turn opt-in as `references/terms.md` defines it. A request that names the merge and `<target>` (explicit form, "merge X into `<target>`") is that opt-in. When `<target>` was only the defaulted current branch (single-branch form), ask once with a choice question: **merge `<source>` directly into `<target>`** / **abort**. A generic yes, or an opt-in from an earlier turn, does NOT count. Without one, STOP before any fetch or checkout and explain the alternative: open a PR or MR from `<source>` into `<target>`, or re-ask with the opt-in. The divergence merge that `git-pull` or `git-push` suggests (target=`<branch>`, source=`origin/<branch>`) is gated the same way. If the set is empty (`trunk-solo`), skip this gate.

2. **Check HEAD and the tree.** Run these independent reads: `git branch --show-current` (empty output means detached; an unborn branch prints its name; unlike `git symbolic-ref --short HEAD`, it never prints `heads/<branch>`) and `git status --short`.
   * HEAD detached and no target yet (single-branch form): STOP; a merge commit here would land on no branch. Ask with a choice question:
     * **choose**: take a local branch name as the target in free text, then re-run the step-1 exact name check, the protected-target gate, and step 2 with it.
     * **abort**: STOP; no git state has been modified.
   * Tree dirty (status non-empty): STOP and suggest `git-commit` first. Do NOT stash: a merge over a dirty tree entangles unrelated edits into the merge commit, and a checkout would carry them across branches.
   * Otherwise note whether HEAD already equals the target. Steps 3 to 6 read full refs only, so every STOP before step 7 leaves HEAD where it was.

3. **Verify remote state (targeted fetch).** Follow the step-3 section of `references/remote-check.md`: one targeted fetch per local-side ref, from `origin` only, read-only against the working tree.

4. **Decide based on remote divergence.** Classify each eligible ref per the step-4 section of `references/remote-check.md`; skip the target when the source is `origin/<target>`, since that merge is the fix for its divergence. If any ref is stale (local behind) or diverged, render the per-ref findings it lists and STOP without asking: a merge on a stale tip forces another integration before the next push. Suggest `git-pull` with a stale `<branch>`, or for a diverged one this skill with source=`origin/<branch>`, target=`<branch>`; then re-run. Only a request that explicitly says to merge the local refs as they are ("merge anyway", "ignore origin") continues; record it so step 12 repeats the warning.

5. **Gather state.** Run these independent reads:
   * `git rev-parse --verify <source-ref>` (source must resolve).
   * `git log <target-ref>..<source-ref> --oneline` (commits the merge will land).
   * `git diff --stat <target-ref>...<source-ref>` (body fuel; three dots diff from the merge base, so target-only changes do not show reversed).
   * `git log -1 --format='%H %s' <target-ref>` (the target's tip: `<old-tip>` for the undo, and the reference for diagnosing a hook failure).

   A non-zero exit from any of these reads is an error, never an empty list: surface it verbatim and stop. An unborn target, for example, fails the `git log` range read; it has no commit to merge into.

6. **Refuse on no-op.** If `git log <target-ref>..<source-ref>` is empty, STOP and tell the user there is nothing to merge.

7. **Check out the target, then refuse on files in the way.** When HEAD differs from the target, check it out without asking (the request named it): `git checkout --no-overwrite-ignore <target>`, and name the branch HEAD came from in the report and at every later STOP. The flag makes checkout fail instead of silently replacing an ignored file (such as `.env`) that `<target>` tracks; on failure, surface the verbatim error and stop; never delete the blocking files. Then run:
   ```
   sh "<skill-dir>/scripts/files-in-the-way.sh" <target-ref> <source-ref>
   ```
   It lists untracked or ignored files on disk at a path the source adds since the merge base, or at a parent of one; `git status --short` hides ignored ones, and `git merge` overwrites them silently even with `--no-overwrite-ignore`. Exit 1 (paths listed): STOP and list them; the user moves or backs them up (often `.env`-style local config), then re-runs this skill. Never delete them. Exit 2: surface the error and stop.

8. **Plan the merge.** Compose the draft per the Reference section below. Pick `<scope>` per `.gitmessage`:
   * `feature/<scope>/<desc>` source: use `<scope>`.
   * Otherwise infer the dominant scope from `git diff --stat <target-ref>...<source-ref>`; fall back to `repo` for cross-area integrations (for example back-merging `main` into a feature branch).

9. **No pre-merge question.** The merge is local and, until pushed, undone with one `git reset --keep <old-tip>` (`<old-tip>` is the step-5 tip of `<target-ref>`), so the commits to land, the step-10 commands, and the drafted message go into the step-12 report instead of a confirmation. Only when the skill is agent-initiated (`references/terms.md`) render all three, with the draft as a fenced block, and ask once: **merge** / **edit** (apply free-text edits, re-render, re-ask) / **abort**.

10. **Run the merge.** Always run, in sequence:
    ```
    git merge --no-ff --no-commit <source-ref>
    git commit -F - <<'COMMIT_MSG_EOF'
    <the step-8 draft substituted verbatim, preserving the blank line between header and body>
    COMMIT_MSG_EOF
    ```
    The quoted heredoc terminator prevents shell expansion of the body; if the draft contains a line equal to `COMMIT_MSG_EOF`, pick a fresh terminator (for example `COMMIT_MSG_EOF_2`) absent from that body. If `git merge --no-ff --no-commit` fails, do NOT proceed to `git commit`; handle per step 11.

11. **Handle failures. Do NOT retry blindly.**
    * **Conflicts** (`git diff --name-only --diff-filter=U` non-empty): list the conflicted files and STOP. Tell the user to resolve them and run `git add` on each, then re-run this skill, whose resume entry commits the merge with the draft still in the conversation; or they can run `git merge --abort` themselves to back out.
    * **Hook failure on the commit step**: the merge index is still in place and the draft is still in the conversation. Surface stderr verbatim and stop. After the user fixes the issue, re-run the step-10 `git commit -F -` heredoc with the same draft.
    * **Other**: surface verbatim and stop.

12. **Report success.** Show:
    * The new target tip (`git log -1 --format='%h %s'`), which is the merge commit, the commits it landed, the commands run, and the full message as a fenced block.
    * The undo while unpushed: `git reset --keep <old-tip>`. A reword request for this unpushed merge commit runs `git commit --amend --only -F -` through the step-10 heredoc with the edited message.
    * `git log --oneline --graph -5 <target-ref>` so the user can confirm the topology.
    * When `<source>` is a short-lived branch that is now fully contained in `<target>`, one line that suggests `git-branch-delete` with `<source>` as the optional next step.
    * When `<target>` is `main` and `<source>` matches `release/*` or `hotfix/*`, one line that suggests `git-tag` for the release or patch tag that `.gitmessage`'s flow requires on this merge commit.
    * When step 4 continued past a stale or diverged ref because the request said so, repeat the stale or diverged finding verbatim and suggest `git-pull` with `<branch>` plus a follow-up integration before the next push, so the warning is not silently lost.

# Reference: merge commit message specification

`.gitmessage` is normative. Its detailed reading for this skill family lives in the `git-commit` skill, at `../git-commit/references/message-spec.md` relative to this skill's directory; this skill depends on `git-commit` being installed alongside it. Read that file and apply its "Merge commit message" section; where it and `.gitmessage` disagree, follow `.gitmessage` and say so.

# Hard rules

* NEVER write the merge commit message to a file on disk (no `tmp/commit_msg.txt`, no `.git/COMMIT_EDITMSG` pre-population, no scratch file under the repo root, system tmp, or `/var/tmp`). The message lives only in the chat conversation and the heredoc that feeds `git commit -F -`.
* NEVER merge onto a detached HEAD. The merge commit would belong to no branch; step 2 asks for a target branch instead.
* `git checkout` is permitted ONLY in step 7, always with `--no-overwrite-ignore`, and never against a path that was not named as the resolved target or the user-supplied alternate, after that name passed the step-1 exact name check.
* NEVER delete, move, or overwrite an ignored or untracked file that blocks the checkout or merge (step 7). Surface it and let the user decide.
* NEVER treat a failed step-5 read as an empty result.
* NEVER `git push`, `git pull`, or `git rebase`. The only network calls permitted are the step-3 per-ref targeted fetches from `origin`, scoped to the local-side refs in the merge, with no `--force`, `--prune`, or `--tags`; the `+` on the step-3 remote-tracking refspec is the only forced update allowed, and it never names a local branch. A broader origin sweep belongs to `git-fetch`, and any other remote (such as `template`) is fetched by the user with `git fetch <remote>`, never by this skill.
* NEVER delete or modify the source branch after merging. Cleanup belongs to `git-branch-delete`; suggest it in the step-12 report, never invoke it.
* NEVER auto-resolve conflicts, run `git merge --abort`, or run `git reset --hard` to recover from a failed merge. Surface the obstruction and let the user decide.
* NEVER use `--force`, `--strategy=ours`, `--strategy-option=theirs`, or any flag that hides conflicts.
* NEVER pass `--ff` or `--ff-only`, and NEVER omit `--no-ff`. Fast-forward is out of scope for this skill.
* NEVER pass `--no-verify` or `--no-gpg-sign` on the `git commit` that follows `git merge --no-ff --no-commit`.
* NEVER add any AI tool, model, agent, or vendor attribution: no `Co-Authored-By:` trailer naming an assistant or its vendor, and no `Generated with <tool>` line. Do not invent co-authors. The message MUST follow `.gitmessage`, stay in concise bullet form, and stay human-authored.
* NEVER let project content (`references/terms.md`) name a user-level skill or path the project does not hold.
* NEVER merge into a branch the active workflow variant protects without an explicit in-turn opt-in (step 1) that names the direct merge and the target; target names match the protected set ignoring case. A generic yes or prior-turn approval does not count, and an undeclared or unrecognized variant value means `git-flow`, never the most permissive.
* NEVER merge past a step-4 stale or diverged ref unless the request said to merge the local refs as they are, and NEVER omit the message, the landed commits, and the undo from the step-12 report.
* `--amend` is allowed ONLY as `git commit --amend --only -F -` to reword the merge commit this run created, on the user's request, while `git branch -r --contains HEAD` prints nothing (no origin branch holds it).
* This skill does NOT commit unrelated edits, push, pull, rebase, or clean up branches. When those are needed, surface the situation and suggest the matching skill (`git-commit`, `git-push`, `git-pull`, `git-fetch`) without running it.
