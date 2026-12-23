---
name: git-fetch
description: Refreshes origin's branches and tags, then reports how the current branch stands against its integration trunk and its upstream. Use for "what is new on origin", "am I behind main", or an ahead/behind check before deciding what to run next. Writes only remote-tracking refs and new local tags; to integrate commits use git-pull or git-merge instead.
compatibility: Requires git 2.22 or later and a POSIX shell (Git Bash on Windows).
---

# Goal

Refresh `refs/remotes/origin/*` and fetch new tags from `origin`, then print one tight report describing how the current branch stands against the new remote state.

# When NOT to use

* The user wants remote commits integrated: `git-pull` for a clean fast-forward, `git-merge` for divergence.
* The user wants local commits published: `git-push`.
* The user wants a branch cut from a refreshed base: `git-pull` with `<base>` owns the refresh, then `git-branch-create`.

# Procedure

Terms such as choice question, independent reads, invoke, and suggest follow `references/terms.md`; in a non-interactive session every gate ends this skill.

Run every command in this skill in a POSIX shell; the redirections used across this skill family are POSIX syntax and break under PowerShell. Read `references/rationale.md` when the user asks why the skill works this way.

1. **Capture current branch state.** Run these independent reads:
   * `git branch --show-current` (current branch; empty output when detached, and an unborn zero-commit branch prints its name normally).
   * `git status --short` (dirty marker for the report banner only; does NOT change behaviour).

   The upstream is read in step 4, after the fetch: the step-2 `--prune` can delete the very remote-tracking ref an earlier read would have resolved.

2. **Fetch.** Run exactly, branches first:
   ```
   git fetch origin --prune --no-prune-tags --no-tags '+refs/heads/*:refs/remotes/origin/*'
   ```
   `--prune` drops local `refs/remotes/origin/*` entries whose remote counterparts are gone; `--no-prune-tags` keeps a `fetch.pruneTags` or `remote.origin.pruneTags` setting from deleting local-only tags. The explicit refspec refreshes every origin branch even in a single-branch or shallow clone, whose configured refspec covers one branch only, so `refs/remotes/origin/<trunk>` exists and is current. Route a non-zero exit: `'origin' does not appear to be a git repository` means the repo has no origin remote, so suggest `git remote add origin <url>` (user-run), recommend a transport per `../git-push/references/remote-setup.md`, and STOP; anything else (network, auth, proxy), surface stderr verbatim and STOP. No retry, no credential helper, no fallback.

   Then fetch tags on their own:
   ```
   git fetch origin --no-prune --no-tags 'refs/tags/*:refs/tags/*'
   ```
   `--no-prune` keeps a `fetch.prune` setting from deleting local-only tags, and the refspec carries no `+`, so a local tag is never overwritten. When a local tag differs from origin's, git still fetches the other tags, prints `! [rejected] <tag> -> <tag> (would clobber existing tag)`, and exits 1. A non-zero exit whose stderr has only such rejections and no `fatal:` line is not a failure: record the rejected tags for the report and continue. Any other non-zero exit: surface stderr verbatim, say the branches were already refreshed, and STOP.

   Capture stderr of both commands: it lists new branches and tags inline (`* [new branch]`, `* [new tag]`) and the step-5 report consumes that capture directly.

3. **Resolve the integration trunk** from the current branch's type, compared lowercased, and the `Workflow:` line in `.gitmessage`'s "Workflow Variant" section. When no variant is declared, or the line carries an unrecognized value (such as the shipped `<not recorded>` placeholder), assume `git-flow`.

   | Current branch | `git-flow` | `github-flow` / `trunk-solo` |
   |---|---|---|
   | `feature/*`, `bugfix/*` | `develop` | `main` |
   | `release/*`, `hotfix/*` | `main` | `main` |
   | `main`, `develop`, `support/*` | none (a trunk itself) | none (a trunk itself) |
   | any other name, or detached | none (no integration base) | `main` |

   Never fall back to another trunk: when `refs/remotes/origin/<trunk>` does not resolve (step 4), the report says so instead, since a `release/*` compared with `develop` or a `feature/*` with `main` answers the wrong question.

4. **Compute ahead / behind counts.** On a zero-commit repository (unborn branch), `HEAD` resolves to nothing and every comparison below fails: skip them all and render the report with the remote-state sections only (new branches, tags), noting "no local commits yet". Otherwise resolve two refs first:
   * `git rev-parse --symbolic-full-name @{u} 2>/dev/null` (post-fetch upstream). Decide by the exit code, never by stdout: exit 0 prints the upstream in full; when it does not start with `refs/remotes/origin/`, step 2 did not refresh it (it tracks another remote or a local branch), so the upstream block names it and adds `(not refreshed)`; on failure there is no usable upstream, and when a configured upstream was pruned (for example a merged PR deleted it on origin) git still prints the literal `@{u}` to stdout. The `2>/dev/null` only hides the message; it does not change the exit code, which alone picks the branch below. On failure, run `git config --get branch.<current>.merge` and `git config --get branch.<current>.remote` (skip both when detached). When the first exits 0 and the remote is not `origin`, render "upstream on `<remote>`, not refreshed". Otherwise exit 0 means an upstream is configured and prints its remote ref; confirm it is gone with `git ls-remote --exit-code origin <merge-ref>` before rendering "upstream deleted on origin" in the upstream block: exit 2 confirms it; exit 0 means it still exists on origin, so render "upstream present on origin, no tracking ref" instead; any other exit, surface stderr and render "upstream unverified". A non-zero `git config` exit renders "no upstream tracking".
   * `git rev-parse --verify --quiet refs/remotes/origin/<trunk>`, only when step 3 found a trunk (empty output means origin has no such branch: render "origin/`<trunk>` not found" in the trunk block, suggest naming the base explicitly or fixing the `Workflow:` line, and skip the two trunk reads below; the full ref name keeps a same-name tag or a local `origin/<trunk>` branch from answering).

   Then run these independent reads of post-fetch refs:
   * `git rev-list --left-right --count HEAD...@{u}` (only when the upstream read above exited 0).
   * `git rev-list --left-right --count HEAD...refs/remotes/origin/<trunk>` (skip when step 3 found no trunk; for a trunk itself the upstream block already covers it).
   * `git log --oneline HEAD..refs/remotes/origin/<trunk>` capped at 10 lines (same condition).

5. **Render the report** per the Reference layout below.

# Reference: report layout

Every field is required; empty data renders the right-column phrase so the layout stays uniform.

| Field | Empty-state phrase |
|---|---|
| current branch line | always present |
| dirty marker | omit when working tree clean |
| vs upstream block | "no upstream tracking" when no `@{u}`; "upstream deleted on origin" when one is configured and `git ls-remote` confirms it absent; "upstream present on origin, no tracking ref" or "upstream unverified" per step 4; `(not refreshed)` after an upstream outside `refs/remotes/origin/` |
| vs origin/`<trunk>` block | "no integration trunk (a trunk itself)" or "no integration trunk (`<reason>`)" per step 3; "origin/`<trunk>` not found" when the ref does not resolve |
| new remote branches list | "none" |
| incoming commits on origin/`<trunk>` | "already up to date with origin/`<trunk>`" |
| tags pulled this fetch | "none" |
| tag conflicts | omit when none; else each rejected tag with "local tag differs from origin's, kept" |

Example with `<trunk>` resolved to `develop` (a `git-flow` repo):

```
## fetch report
Fetched: origin (prune + tags)

Current branch: feature/x/y    (dirty: 3 files unstaged)
- vs upstream origin/feature/x/y : ahead 2, behind 0
- vs origin/develop              : ahead 5, behind 3

New remote branches:
  + origin/feature/new-thing

Incoming on origin/develop (HEAD..origin/develop, last 10):
  abcd123  feat(scope): subject
  ef45678  fix(scope): subject
  (3 commit(s) not shown; use `git log HEAD..origin/develop` for full list)

Tags pulled: v1.4.0, v1.4.1
```

Cap the incoming-commit list and the tag list at 10 entries each; when truncated, print the count of unshown entries and the full `git log HEAD..origin/<trunk>` command with the trunk name substituted.

# Hard rules

* NEVER run `git merge`, `git rebase`, `git checkout` to switch branches, `git pull`, `git reset`, or `git stash`. The skill is read-only against the working tree, the current branch ref, the index, and the stash; the only writes are to `refs/remotes/origin/*` and new tags in the local tag namespace.
* NEVER auto-invoke another skill. The report is informational; the operator decides whether `git-pull`, `git-merge`, or `git-branch-create` runs next.
* NEVER pass `--force` to `git fetch`, NEVER put a `+` on the step-2 tag refspec, and NEVER pass `--all`. The step-2 refspec against `origin` is enough; broadening scope requires an edit to this skill, not a one-off override.
* NEVER drop `--no-prune-tags` from the step-2 branch fetch or `--no-prune` from its tag fetch. Local tags are the user's; only `refs/remotes/origin/*` is pruned, and a local tag that differs from origin's is reported, never overwritten.
* NEVER fetch from any remote other than `origin`.
* NEVER swallow a `git fetch` error. Stderr is surfaced verbatim and the skill stops.
* NEVER ask the user to commit or stash before running; `git fetch` does not touch the working tree.
* NEVER add a choice-question gate inside this skill (`references/rationale.md`).
