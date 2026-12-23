# Rationale

Loaded from `git-pull/SKILL.md`. Read this file when the user asks why the skill works the way it does, or before changing the skill. The Hard rules in `SKILL.md` remain in force throughout.

* **Fast-forward only**, so the skill can never invent history. Any merge commit the user needs is produced by `git-merge`, which carries the `.gitmessage` drafting flow.
* **Exact branch names.** On a case-insensitive filesystem, `refs/heads/Main` resolves to the loose ref file of `main`, so `pull Main` would read and write another branch under a name the user did not mean. `for-each-ref` reports only real ref names; the equality test is needed because it also matches every branch under a `refs/heads/<branch>/` hierarchy. The current branch is checked too: after `git checkout Main` with only `main` present, HEAD is `refs/heads/Main` and `git branch --show-current` prints `Main`, so the fast-forward would move `main` under the wrong name.
* **Parent paths in the unborn check.** An ignored local file `dd`, where origin adds `dd/inner`, sits at no incoming path itself, yet the fast-forward silently replaces it with a directory. The step-4 loop therefore walks up each incoming path and reports the first ancestor that exists as a non-directory or symlink.
* **Off-HEAD targets use `git fetch . refs/remotes/origin/<branch>:refs/heads/<branch>` instead of a checkout**, so a branch the user is not standing on can be advanced without disturbing the working tree they are actually using.
* **Full remote-tracking names.** A local branch named `origin/<branch>` shadows the remote-tracking ref of the same short name, so a short `origin/<branch>` in a read or in the off-HEAD refspec would fast-forward the target to that local branch instead of to what origin holds.
