---
name: git-commit
description: >-
  Commits pending changes: stages the named paths or every pending change,
  drafts a .gitmessage-compliant message inline, and commits it through a
  heredoc without a prompt, splitting a mixed change set into an ordered
  batch. Use for "commit this", "commit these files", "make a commit", or
  landing pending changes. Never writes the message to a file or adds an AI
  co-author. To integrate branches use git-merge instead.
compatibility: Requires git 2.22 or later and a POSIX shell (Git Bash on Windows).
---

# Goal

Take the user's pending workspace from "edited" to "committed" in one guided flow. The draft MUST follow `.gitmessage` at the repo root, stay in concise bullet form, and contain no AI tool, model, agent, or vendor co-author.

# When NOT to use

* Nothing is pending: the skill stops at step 2.
* The user wants the commit published: `git-push`.
* The user wants two branches integrated: `git-merge` (it owns its own merge-commit drafting).

# Procedure

Terms such as choice question, independent reads, invoke, and suggest follow `references/terms.md`; in a non-interactive session every gate ends this skill.

Run every command in this skill in a POSIX shell; the redirections and the step-9 heredoc are POSIX syntax and break under PowerShell. Read `references/rationale.md` when the user asks why.

1. **Gather state.** Run these independent reads:
   * `git rev-parse --show-toplevel` (repo root; confirms a working tree).
   * `git status --porcelain -z -uall | tr '\0' '\n'` (the path listing every later step uses. Each line is a two-letter status, a space, and the path; a rename or copy (`R`, `C`) is followed by a line holding its source path).
   * `git diff --cached --stat` and `git diff --stat` (staged and unstaged shape summaries).
   * `git diff --cached` (full staged diff, fuel for the draft; see the size cap below).
   * `git diff` (full unstaged diff, fuel if any of it will be staged; same cap).
   * `git branch --show-current` (EMPTY output means detached HEAD; an unborn branch prints its name and is NOT detached).
   * `git log --oneline -10` (style reference and HEAD subject for hook-failure diagnosis; fatal on a zero-commit repo: proceed without it).
   * The in-progress probe, which prints the name of each operation underway:
     ```
     for r in MERGE_HEAD CHERRY_PICK_HEAD REVERT_HEAD; do git rev-parse -q --verify "$r" >/dev/null && echo "$r"; done
     for d in rebase-merge rebase-apply; do [ -d "$(git rev-parse --git-path "$d")" ] && echo "$d"; done; true
     ```

   **Size cap on the full-diff reads.** When the two `--stat` summaries total more than roughly 400 changed lines, do NOT pull the full diffs into context: draft from the `--stat` shape plus per-file reads (`git diff --cached -- <path>`) of the most central files, and note in the step-11 report which files were summarized from stat alone.

2. **Refuse when an operation is in progress or nothing is pending.** Any probe output: STOP and name the operation, before the status check. For `MERGE_HEAD`, suggest `git-merge`, which concludes the merge with a merge message; otherwise the user finishes or aborts it (`git rebase --continue`, `git cherry-pick --abort`; `rebase-apply` is a rebase or `git am`). Then, if `git status` shows no staged, unstaged, or untracked entries, STOP and tell the user the tree is clean.

3. **Resolve the workflow variant, then apply its trunk policy, BEFORE resolving the scope.**

   a. **Resolve the variant.** Read the `Workflow:` line in `.gitmessage`'s "Workflow Variant" section.
      * **Declared** (`git-flow`, `github-flow`, or `trunk-solo`): use it as-is. Do not probe, do not ask.
      * **Absent, or an unrecognized value** (anything other than the three, including the shipped `<not recorded>` placeholder): on a short-lived branch, skip the question (every variant lets it commit) and suggest recording the variant in the report. Only when the current branch is `main`, `develop`, or `support/*` (ignoring case), ask in ONE round, never guessing from history (see Hard rules): which of the three applies, with no option marked recommended and each tradeoff taken from `.gitmessage`'s own descriptions; and, unless the branch is unborn (step 3d's unborn exception commits there anyway), how to land this commit if the chosen variant protects it: **commit directly on `<branch>`** (its label names the action and the branch, so it is the step-3c opt-in) or **move to a new branch** (step 3d). Record the answer on the `Workflow:` line (an in-place edit, no separate gate) and re-run the step-1 gather before step 4, whose default scope includes `.gitmessage` (step 5 may give it its own `config` batch). When `.gitmessage` itself is absent, the answer applies to this session only; suggest `repo-init`, which writes `.gitmessage` from its baseline.

   b. **Detached HEAD is a hard stop under every variant.** STOP and go to step 3d.

   c. **Apply the trunk policy for the current branch.**

      | Current branch | `git-flow` | `github-flow` | `trunk-solo` |
      |---|---|---|---|
      | `support/*` | gate | gate | **no gate** |
      | `develop` | gate | does not exist | does not exist |
      | `main` | gate | gate | **no gate** |
      | short-lived branch | no gate | no gate | no gate |

      Match rows ignoring case (`Main` on a case-insensitive filesystem is `main`). This table mirrors `.gitmessage`'s "Protected Branches" section, which is normative; when the two disagree, follow `.gitmessage` and say so.

      **gate** = refuse to commit here without an explicit in-turn opt-in (`references/terms.md`): a current-turn message naming the direct commit and the branch, the request included ("commit this directly on `<branch>`"), or the step-3a option. A bare "commit", a generic yes, or an earlier turn's approval does NOT count. Without it, go to step 3d without asking.

      **no gate** = proceed to step 4. Under `trunk-solo`, committing on `main` is the sanctioned path: do not ask, propose a branch, or editorialize. One advisory exception: when the commit set spans three or more top-level directories, add one line to the step-11 report noting it may be worth splitting (step 5 batches by logical change) or moving to a branch, then proceed either way.

   d. **When the gate fires or HEAD is detached**, do not commit where HEAD points. Land the work on a fresh short-lived branch via steps 3e to 3g. Pending changes carry over untouched; nothing needs stashing.

      **Unborn exception.** When the current branch has zero commits (step 1's `git log` reported no commits yet), the rescue path cannot work (`references/branch-rescue.md` says why). Commit directly on `<branch>` without asking: it is the normal bootstrap move, even under `git-flow`, and the report states that this was the repository's first commit. Do NOT invoke `git-branch-create`.

   e. **Infer a sensible branch name** from the step-1 diffs in the repo's naming variant (the `Adopted:` line in `.gitmessage`'s "Branch Naming" section; when it is `<not recorded>` or absent, the dominant variant of existing short-lived branches as in `git-branch-create` step 4, else Variant C). Read `references/branch-rescue.md` for the per-variant name shapes, the `<type>` choice, and the short-desc rules.

   f. **Invoke `git-branch-create`** with the proposed name AND an explicit `base=<current HEAD>` (for example `feature/foo-bot/retry-on-timeout base=develop` when HEAD is `develop`, or the literal `base=HEAD` when detached). That skill owns naming validation; do not duplicate it here. The rescue is reported, not asked: the branch name is a draft shown in the step-11 report.

   The base MUST be the current HEAD, never a hardcoded `main` or `develop` (`references/branch-rescue.md` says why).

   g. **After `git-branch-create` returns**, verify with `git branch --show-current` that a short-lived branch is checked out, then re-enter this skill at step 1.

4. **Resolve the commit scope** into a recorded path set, staging nothing yet.
   * **User-named scope in the current turn** ("commit src/foo.py", "commit only what is already staged"): record exactly that set and nothing else.
   * **No scope specified, nothing or everything staged**: record every pending change without asking: every tracked modification plus every untracked file the step-1 listing shows (ignored files never appear there). This is the "all pending" scope. Step 6 still stops on sensitive files, and the report lists every path committed.
   * **No scope specified, a partial stage exists** (staged non-empty AND unstaged or untracked entries remain): record only the staged set, as `git commit` itself would, and name the paths left pending in the report.

5. **Choose single or batched commits, without asking.** With the scope resolved, judge whether the pending set is ONE logical change or several: look for distinct `<type>(<scope>)` pairs per the message spec (for example a `feat` in one package plus an unrelated `fix` elsewhere), or the step-3c advisory case of three or more top-level directories. A request that says "one commit" or "split" decides it.
   * **Clearly one logical change**: single commit.
   * **Two or more distinguishable changes**: batched. Partition the set (one line per batch: `<n>. <type>(<scope>): <intent> -- <paths>`; every path in exactly one batch, no "misc" bucket); the report shows it.
   * **Whole-file semantics guard.** Check the step-1 listing; the guard fires when either holds: a path is dual-state, with staged AND unstaged edits on the same file (neither status letter a space or `?`, for example `MM` or `AM`); or step 4 resolved to the staged set only. When it fires, use a single commit, which keeps the staged hunks exactly, and say why in the report. `references/batch-mode.md` explains the guard.
   * **Stage for the chosen path.** Single commit: stage the recorded set now, so steps 6 to 9 read one staged diff. The all-pending scope runs `git add -u` plus `git add -- <path>...` for its untracked files; a named set stages its paths (`git add -- <path>...` for paths on disk, `git rm -q --cached --ignore-unmatch -- <path>...` for deleted paths and rename sources) and touches no other index entry: step 9 commits only the set, every later staged-diff read is limited to it (`git diff --cached -- <path>...`), and the report names any other staged paths as left staged; the staged-set scope stages nothing. Batched: stage nothing; hold each batch as an explicit path list, and step 9 stages each batch in turn, so nothing is staged or committed while the plan is drafted and reviewed.

6. **Sanity-check sensitive content.** Before drafting, read `references/sensitive-content.md` and scan the final commit set with its checks: the filename list below on every path (from the step-1 listing), and its value-shaped and home-path patterns on the lines the commit adds (the staged diff, or in batched mode each batch's step-7 diff source; untracked files read whole). When that file is missing, STOP and report; never commit unscanned. On any match, STOP and ask for confirmation per file, all matched files in one round (**commit it** / **leave it out**, which unstages it with `git reset -q HEAD -- <path>` and drops it from its batch or named set); suggest `.gitignore` additions rather than committing.
   * **Filenames**: `.env`, `.env.*` (except `.env.example`, `.env.sample`, `.env.template`), `credentials.*`, `*.pem`, `*.key`, `*_rsa`, `id_rsa*`, `*.keystore`, `*.p12`, `*.pfx`.

7. **Draft the message(s) inline (no file).** Apply `.gitmessage` (normative) through `references/message-spec.md`, which defers to it on any conflict and applies alone when it is absent.
   * **Single commit**: one draft from the final staged diff (refresh `git diff --cached` if step 5 staged anything) and the recent log from step 1.
   * **Batched**: draft EVERY batch's message NOW, one per batch, each from its batch's diff, before the first commit. Read `references/batch-mode.md` for the diff source per path (tracked, untracked, unborn branch) and the per-batch size cap.

   Hold the draft(s) in chat; step 11 shows them as fenced code blocks, labeled by batch number in batched mode.

8. **No pre-commit question.** The drafts go into the report instead. Only when the skill is agent-initiated (`references/terms.md`), render the complete plan (every batch with its path list and full draft) and ask once: **commit** / **edit** (apply free-text edits or path moves, re-render, re-ask) / **abort**. Then run step 9 for every batch consecutively, in plan order, with NO prompts in between. On any failure, stop the run per step 10 and report which batches landed and which remain.

9. **Commit via heredoc, no file.** In batched mode, run this step once per batch, in plan order with no prompts in between: first stage exactly the batch with the commands in `references/batch-mode.md` (Staging commands), and verify that the staged list equals the batch's paths, line by line. Then run the commit and its post-commit check in ONE shell invocation, the message on a quoted heredoc (no shell expansion); pass the paths only for a named-set single commit (git's only mode):
   ```
   sh "<skill-dir>/scripts/commit-checked.sh" [<path>...] <<'COMMIT_MSG_EOF'
   <type>(<scope>): <subject>

   - bullet 1
   - bullet 2
   COMMIT_MSG_EOF
   ```
   Substitute the draft verbatim, preserving the blank line between header and body. If the draft contains a line equal to `COMMIT_MSG_EOF`, pick a fresh terminator absent from the body. Capture the exit code and full output: 0 committed and checked, 1 not committed (step 10), 2 not a work tree, 3 committed but a hook staged or unstaged paths.

   **Post-commit mismatch** (exit 3, listed as `extra` and `missing` paths): STOP, run no later batch, never amend or reset, scan each extra path as `references/post-commit-check.md` shows with the patterns in `references/sensitive-content.md`, and report the extra and missing paths verbatim plus any scan hit.

10. **Handle hook failure.** If a pre-commit, prepare-commit-msg, or commit-msg hook blocked the commit:
    * The commit did NOT happen; the previous commit at HEAD is unchanged.
    * Surface the hook's exact output.
    * STOP. In batched mode the whole sequence stops: report which batches landed (with SHAs) and which remain. Help fix the underlying issue, then re-run this skill from step 1; the drafts stay in the conversation and may be reused unchanged.

11. **Report success.** Show the new commit SHA and subject (`git log -1 --format='%h %s'`); in batched mode, one `<sha> <subject>` line per landed batch in order. Show each full message as a fenced code block with the paths it committed, any rescue branch created and why, and the undo while unpushed: `git reset --soft HEAD~<n>` for the `<n>` commits of this run (for a repository's first commit, `git update-ref -d HEAD`, which keeps the files staged). A reword request for the latest commit, while `git branch -r --contains HEAD` prints nothing, runs `git commit --amend --only -F -` fed by a quoted heredoc as in step 9; an earlier batch cannot be reworded without a rebase, so say so instead. Then the branch it landed on with the active workflow variant in parentheses (for example `main (trunk-solo)`), `git -c core.quotePath=false status --short -uall` for anything still pending, and the natural next step (usually `git-push`, or another `git-commit` for the remainder).

# References

Paths are relative to this skill's directory (`references/terms.md`, skill directory); each file is named at the step that reads it. `references/message-spec.md` also serves `git-merge`, so keep its name and section titles stable.

# Hard rules

* NEVER write the commit message to a file on disk (no scratch file, no `.git/COMMIT_EDITMSG` pre-population). It lives only in the chat and the step-9 heredoc.
* NEVER stage files with `git add .` or `git add -A`, and never use a path glob that could pick up untracked files. `git add -u` is permitted ONLY for the tracked-modification bulk-stage of the step-4 all-pending scope on the single-commit path (step 5); stage untracked files by explicit name.
* NEVER pass `--no-verify`, `--no-gpg-sign`, `-c commit.gpgsign=false`, `--amend`, or `--allow-empty` without an explicit in-turn opt-in naming that flag; a generic yes does not count. Hooks fail for a reason; fix the underlying issue. The one exception is the step-11 reword: `git commit --amend --only -F -` on the latest commit of this run, at the user's request, while no origin branch contains it.
* NEVER `--amend` after a hook failure: the failed commit never landed, so `--amend` would rewrite the PREVIOUS commit. Create a new commit instead.
* NEVER commit files matching the step-6 sensitive-content lists without per-file user confirmation.
* NEVER draft batch messages lazily. Every batch message is written in step 7 before the first batch is committed.
* NEVER amend, reorder, or otherwise reopen an already-committed batch, apart from the step-11 reword of the latest commit; edits apply only to batches not yet committed. After a step-9 post-commit mismatch, never amend, reset, or continue.
* NEVER prompt between batches. Any step-8 question comes before the first commit, and the batches then commit consecutively.
* NEVER commit onto a detached HEAD under any workflow variant.
* NEVER commit on a branch the active variant protects, compared ignoring case, without an explicit in-turn opt-in. The protected set comes from `.gitmessage`'s "Workflow Variant" section, never from a hardcoded list in this file.
* NEVER assume a permissive variant. When `.gitmessage` declares no `Workflow:` line, or the line carries an unrecognized value (such as the shipped `<not recorded>` placeholder), treat the repo as `git-flow` (the strictest) until the user answers, and record the answer in `.gitmessage`, not in memory.
* NEVER infer the workflow variant from history shape: squash and rebase merges make a PR-reviewed repo and a direct-commit trunk look identical. Ask the user.
* NEVER re-propose a branch on `main` under `trunk-solo` beyond the single advisory line in step 3c; committing on the trunk is that variant's sanctioned path.
* NEVER add any AI tool, model, agent, or vendor attribution: no `Co-Authored-By:` trailer naming an assistant or its vendor, and no `Generated with <tool>` line. Do not invent co-authors.
* NEVER include credentials, API keys, absolute home paths (`/home/<user>/`, `C:\Users\<user>\`), or a user-level skill or path the project lacks (`references/terms.md`) in the message. Use repo-relative paths only.
* If `git commit -F -` fails for any reason other than a hook (a corrupt index, a missing GPG key), surface the error verbatim and stop. Do not invent a workaround.
