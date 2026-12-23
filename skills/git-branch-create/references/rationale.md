# Rationale

Loaded from `git-branch-create/SKILL.md`. Read this file when the user asks why the skill works the way it does, or before changing the skill. The Hard rules in `SKILL.md` remain in force throughout.

* **No fetch or pull inside this skill.** It keeps the scope to branch creation and never moves the base ref as a side effect. `git-pull` with `<base>` owns that refresh.
* **Step 6 stops on a dirty tree instead of switching anyway.** `git checkout --` and `git reset --hard` are forbidden by the Hard rules, and silent stashing is out of scope.
* **Exact names, compared ignoring case.** A case-insensitive filesystem resolves any casing to the one loose ref, so a base typed as `Main` passes `rev-parse`, and a new `Feature/X` beside `feature/x` shares its ref file; `for-each-ref` equality and case-insensitive comparison catch both. The same holds for each `/`-prefix: loose refs are files in directories, so with `Feature/a` present a new `feature/b` is written into the existing `Feature` directory and from then on lists as `Feature/b`.
* **A published name is tracked, not re-created.** When `origin/<name>` exists, a teammate owns that branch; a new local branch of the same name cut from `<base>` would share nothing with it, and its first push would be refused as a non-fast-forward.
* **`--no-overwrite-ignore`** turns git's default of overwriting ignored files into a refusal; losing a local `.env` to a tracked copy on the base is silent and unrecoverable.
* **No pre-create prompt.** A branch is cheap to undo, so the report, which names the branch and its base and shows the undo, catches a typo as well as a prompt would, without the round trip.
