# Telling "never pushed" from "upstream deleted"

Loaded by `git-branch-delete` step 3 when `refs/remotes/origin/<branch>`
does not resolve (or the step-2 refresh reported the branch absent on
origin). Use the step-2 `git config --get branch.<branch>.merge` read.

* **Configured** (exit 0): the branch was pushed once. Before reporting
  "upstream deleted on origin", confirm it with
  `git ls-remote --exit-code origin <merge-ref>`, where `<merge-ref>` is
  that read's stdout (for example `refs/heads/<branch>`):
  * exit 2: origin has no such branch, so its remote counterpart was
    deleted since (typical after a merged PR with auto-delete, or a squash
    merge). Report "upstream deleted on origin", not "never pushed".
  * exit 0: the upstream still exists on origin under that name. Report
    "upstream present on origin, not fetched here".
  * any other exit: surface stderr and report the upstream as unverified.
* **Not configured** (non-zero exit): the branch was never pushed at all,
  so every commit it holds beyond `<base>` exists only in this clone. Count
  those (`git log refs/heads/<base>..refs/heads/<branch> --oneline`) as the
  unpushed set and report "never pushed".

Unpushed plus unmerged is the most destructive combination and MUST be
called out explicitly, and the never-pushed form is the worst of it,
because no other clone has a copy.
