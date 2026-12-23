# Main protection: the protect-main ruleset

Loaded from `repo-init/SKILL.md` when the step-5 **main protection** item is chosen. The Hard rules in `SKILL.md` remain in force throughout.

## What the file is

The ruleset is a GitHub branch ruleset in the format GitHub's ruleset import and REST API accept. It targets `refs/heads/main` and always holds two rules, `deletion` and `non_fast_forward`, so no direct push, administrators' included, can delete or force-push `main`. That is the server-side form of the `.gitmessage` rule that forbids rewriting `main` under every workflow variant.

Offer it only when origin is on GitHub or not yet set, and `main` is the trunk: `git rev-parse --verify -q refs/heads/main` or `git rev-parse --verify -q refs/remotes/origin/main` succeeds, or, in a repository with no commits, `git symbolic-ref --short HEAD` prints `main`. When the trunk has another name (for example `master`), do not offer it: the ruleset would protect nothing, and this skill never renames a trunk. Say why, and that the user can rename the branch (`git branch -m master main`, then the forge's default-branch setting) and re-run the skill. GitHub does not read the file; it takes effect once the user imports it.

## Writing it

1. Pick exactly one asset from `<skill-dir>/assets/`:

   | Recorded variant | Contributors | Asset |
   |---|---|---|
   | `trunk-solo`, or unrecorded | any | `protect-main.json` |
   | `github-flow` or `git-flow` | more than one | `protect-main-pull-request.json` |
   | `github-flow` or `git-flow` | the user alone | `protect-main-pull-request-solo.json` |

   The user is alone when `git log --all --format=%ae | sort -u` prints at most one address and the user named no collaborators; in a repository with no commits, only the user's word decides, and without it count the user as alone.
2. Copy it, unchanged, to `.github/rulesets/protect-main.json` (create `.github/rulesets/` when absent).
3. Validate with `python3 -m json.tool .github/rulesets/protect-main.json >/dev/null` or `jq empty .github/rulesets/protect-main.json`, whichever is installed; with neither, compare the file with the asset (`cmp`). On a failure, delete the written file and report.

The two pull-request assets add a `pull_request` rule, because `github-flow` and `git-flow` forbid direct pushes to `main`. Its five parameters are the ones GitHub requires for this rule. `allowed_merge_methods` is left out, so the repository's merge settings decide between merge commits and squash merges, both of which `.gitmessage` allows. One approval is the `.gitmessage` minimum.

GitHub does not let authors approve their own pull request, so with one required approval and no bypass actor a single maintainer can never merge. The solo asset therefore lists the repository admin role as a bypass actor (`"actor_type": "RepositoryRole"`, `"actor_id": 5`, the id GitHub assigns the built-in admin role) in `pull_request` mode: an admin may merge their own pull request past the approval rule, but still cannot push to, force-push, or delete `main` directly. Once other people contribute, remove that bypass entry on GitHub and copy the export back (below).

Rules deliberately not added: `required_status_checks` names CI jobs the new repository does not have yet (add it on GitHub once CI exists, then copy the export back); `required_linear_history` rejects the merge commits that `.gitmessage` and `git-merge --no-ff` produce. Under `git-flow`, `develop` and `support/*` need a separate ruleset with its own name.

## Import steps (rendered for the user)

The user runs one of these; the agent never does:

* On GitHub: Settings > Rules > Rulesets > New ruleset > Import a ruleset, then choose `.github/rulesets/protect-main.json`.
* With the GitHub CLI, from the repository toplevel: `gh api --method POST 'repos/{owner}/{repo}/rulesets' --input .github/rulesets/protect-main.json`

State these limits with them:

* Rulesets are not enforced on private repositories under GitHub Free.
* Force pushes and deletion of `main` are blocked for everyone, so renaming the default branch needs the ruleset edited or disabled first if GitHub refuses the change.
* With a pull request rule, pushing a local merge to `main` is rejected; every change goes through a pull request.
* With `protect-main-pull-request.json`, an author cannot approve their own pull request, so each merge needs a second person with write access; a maintainer working alone cannot merge at all. With the solo asset, an admin merges their own pull request by choosing to bypass the rules on its merge button.

## Keeping the file in sync

The file is the recorded source, like `.github/settings.yml` for the About panel. A change made on GitHub is copied back: export the ruleset from its page and replace the file, dropping the export-only fields `id`, `source`, and `source_type`. Later rules for `main`, such as status checks, go into this same ruleset. The target is the literal `refs/heads/main`, not `~DEFAULT_BRANCH`, because a `git-flow` repository often makes `develop` the default branch.
