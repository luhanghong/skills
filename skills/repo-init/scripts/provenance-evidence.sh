#!/bin/sh
# Print the evidence a fresh start (rm -rf .git) would destroy that plain
# git log commands do not show: local branch and tag names origin lacks,
# and submodule repositories stored inside .git with their local-only
# commits. repo-init runs it before asking about a fresh start. Read-only.
#
# Usage: sh provenance-evidence.sh
#   Run from the repository toplevel. Takes no arguments.
#
# Output lines:
#   local-only name: REF
#   origin unreachable: count every local branch and tag name as local-only
#   submodule repository inside .git: NAME
#     local-only: COMMIT LINE
#
# Exit status: 0 after reporting, 2 for a usage error or when the current
# directory is not a git repository.

set -eu

[ $# -eq 0 ] || { echo "provenance-evidence: takes no arguments" >&2; exit 2; }
git rev-parse --git-dir >/dev/null 2>&1 || { echo "provenance-evidence: not a git repository" >&2; exit 2; }

if r=$(GIT_TERMINAL_PROMPT=0 git ls-remote --refs origin 'refs/heads/*' 'refs/tags/*' 2>/dev/null); then
  { printf '%s\n' "$r" | sed '/^$/d; s/^/R /'; git for-each-ref --format='L %(refname)' refs/heads refs/tags; } |
    awk '$1=="R"{s[$3]=1;next} !($2 in s){print "local-only name: " $2}'
else
  echo "origin unreachable: count every local branch and tag name as local-only"
fi
m="$(git rev-parse --git-common-dir)/modules"
if [ -d "$m" ]; then
  find "$m" -type d -name objects | while IFS= read -r o; do
    d=${o%/objects}
    [ -f "$d/HEAD" ] || continue
    echo "submodule repository inside .git: ${d#"$m"/}"
    git --git-dir="$d" log --oneline --branches --tags HEAD --not --remotes 2>/dev/null | sed 's/^/  local-only: /'
  done
fi
exit 0
