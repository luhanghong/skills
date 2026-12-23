#!/bin/sh
# Commit with the message read from stdin, then check that the commit
# recorded exactly the paths that were staged right before it. git-commit
# step 9 runs it with the drafted message on a quoted heredoc, so the message
# never touches a file:
#
#   sh "<skill-dir>/scripts/commit-checked.sh" [<path>...] <<'COMMIT_MSG_EOF'
#   <message>
#   COMMIT_MSG_EOF
#
# No path: commit the whole index (`git commit -F - --`).
# Paths:   commit only those paths (`git commit -F - -- <path>...`, git's
#          only mode). Stage them first; every other index entry keeps its
#          staged content and stays staged.
#
# The pre-commit list and the check run in this one process, so a tool that
# starts a fresh shell per command cannot lose the list between them.
#
# Output: git commit's own output, then "check: ok", or "check: MISMATCH"
# followed by one "extra <path>" line per path committed but not staged
# before and one "missing <path>" line per path staged but not committed.
# Exit status:
#   0  committed, and the check passed
#   1  git commit failed (a hook, an empty commit); nothing was committed
#   2  not inside a git work tree
#   3  committed, but the recorded paths differ from the staged ones

set -eu

git rev-parse --is-inside-work-tree >/dev/null 2>&1 || {
  echo "commit-checked: not inside a git work tree" >&2
  exit 2
}

pre=$(git diff --cached --name-only --no-renames -z -- "$@" | tr '\0' '\n')

if git commit -F - -- "$@"; then :; else
  echo "commit-checked: git commit failed; nothing was committed" >&2
  exit 1
fi

# Diff against the first parent, or the empty tree for a first commit.
base=$(git rev-parse -q --verify 'HEAD^1' || git hash-object -t tree /dev/null)
post=$(git diff-tree --name-only -r -z --no-renames "$base" HEAD | tr '\0' '\n')

if [ "$pre" = "$post" ]; then
  echo "check: ok"
  exit 0
fi

echo "check: MISMATCH"
printf '%s\n' "$post" | while IFS= read -r p; do
  [ -n "$p" ] || continue
  printf '%s\n' "$pre" | grep -qxF -e "$p" || printf 'extra %s\n' "$p"
done
printf '%s\n' "$pre" | while IFS= read -r p; do
  [ -n "$p" ] || continue
  printf '%s\n' "$post" | grep -qxF -e "$p" || printf 'missing %s\n' "$p"
done
exit 3
