# Rationale

Loaded from `git-fetch/SKILL.md`. Read this file when the user asks why the skill works the way it does, or before changing the skill. The Hard rules in `SKILL.md` remain in force throughout.

* **No choice-question gate**, even when agent-initiated. `git fetch` writes only to `refs/remotes/origin/*` and new local tags, both transient tracking metadata that the integration skills (`git-pull`, `git-merge`) re-verify before acting. A gate here would add a prompt-and-still-do-nothing cost to every call site; the skill exists to be the one cheap, no-prompt remote-state check.
* **The new-branches list comes from the step-2 stderr capture**, not a pre/post `for-each-ref` diff, because downstream skills re-check ref state when they need it.
* **Branches and tags are fetched separately.** In one combined fetch, a local tag that differs from origin's makes the whole command exit 1 after the branches were already updated, which reads as a failed fetch. Fetching tags on their own, without `+`, keeps every branch refresh, still fetches every new tag, and turns the clobber rejection into a reported conflict; the user decides which tag is right.
* **The trunk follows the branch type.** Under `git-flow`, `feature/*` and `bugfix/*` integrate into `develop` while `release/*` and `hotfix/*` integrate into `main`, so one trunk for every branch would compare a hotfix with `develop`. A missing trunk is reported, not replaced: falling back to `main` would answer a question nobody asked.
