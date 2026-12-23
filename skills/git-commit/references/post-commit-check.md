# Post-commit path check

Reference for `git-commit` step 9: how `scripts/commit-checked.sh` checks a commit, why the check exists, and how to scan the extra paths it reports. The STOP, the ban on amend, reset, and later batches, and the order of steps stay in SKILL.md.

## Why it exists

A `pre-commit` or `prepare-commit-msg` hook runs after the skill last reads the index and may still `git add` or `git reset` paths; git commits the index as the hook leaves it. The commit then holds files that were never scanned at step 6 or recorded at step 4, or lacks files that were. Only the landed commit shows what happened, so the check reads it back.

## What the script does

1. Records the staged paths right before the commit: `git diff --cached --name-only --no-renames -z -- [<path>...]`. With paths (a named set), only the set counts, since only mode commits nothing else.
2. Runs `git commit -F - -- [<path>...]` with the message from its stdin.
3. Reads the paths the commit recorded: `git diff-tree --name-only -r -z --no-renames <base> HEAD`, where `<base>` is `HEAD^1`, or for a repository's first commit the empty tree (`git hash-object -t tree /dev/null` prints its ID without writing an object).
4. Compares the two lists and prints `check: ok`, or `check: MISMATCH` plus `extra <path>` and `missing <path>` lines.

Notes:

* All of it runs in one process. Run as separate commands, a tool that starts a fresh shell per command would lose the recorded list, and every commit would report a mismatch.
* Two explicit trees are needed: given only `HEAD`, `diff-tree` prints nothing for a first commit unless `--root` is passed. `git-commit` never concludes a merge (step 2 stops on `MERGE_HEAD`), so the first parent is the commit the index was compared with.
* `--no-renames` lists both sides of a rename on both sides of the comparison, and `-z` keeps paths with spaces or non-ASCII characters unquoted.
* The script exits 0 when the check passes, 1 when `git commit` fails and nothing was committed, 2 outside a work tree, and 3 on a mismatch.

## Scanning extra paths

Run the step-6 checks on each `extra` path: the filename list on its name, and the value and home-path patterns on the lines the commit added. Assign `VALUE_RE` and `HOME_RE` exactly as `references/sensitive-content.md` shows, in the same shell invocation as the scan, and set `p=<path>` for each path:

```sh
git diff-tree -p --root --no-commit-id HEAD -- "$p" | grep -E '^[+]' | grep -vE '^[+]{3} ' | grep -nE -e "$VALUE_RE"
```

and the same pipeline with `"$HOME_RE"`. `--root` makes a first commit diff against the empty tree. Include every hit in the report; the commit already exists, so the user decides how to undo it.
