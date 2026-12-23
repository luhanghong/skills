#!/bin/sh
# Report which origin branches contain a commit, after refreshing them.
# git-tag step 7 runs it before it offers to push a tag:
#
#   sh "<skill-dir>/scripts/origin-contains.sh" <sha>
#
# Candidates are origin's default branch (the branch origin's HEAD names, as
# `git ls-remote --symref origin HEAD` reports it, else the local
# refs/remotes/origin/HEAD, else `main`) plus every branch whose
# remote-tracking ref (refs/remotes/origin/*) already contains <sha>. Each candidate is refreshed
# with its own targeted fetch (no tags, no prune), then checked with
# `git merge-base --is-ancestor`. Branch names come from a listing of refs
# anyone with push access to origin can create, so they are only ever read
# into a shell variable and passed quoted; they are never pasted into a
# command.
#
# Output, one line per candidate:
#   contains <branch>  the refreshed branch contains <sha>
#   lacks <branch>     the refreshed branch does not contain <sha>
#   gone <branch>      origin no longer has the branch; its stale
#                      remote-tracking ref is ignored
# Exit status:
#   0  at least one origin branch contains <sha>
#   1  no origin branch contains <sha>
#   2  usage error, or a fetch or git failure (its message is on stderr)

set -eu

if [ "$#" -ne 1 ]; then
  echo "usage: origin-contains.sh <sha>" >&2
  exit 2
fi
sha=$(git rev-parse -q --verify "$1^{commit}") || {
  echo "origin-contains: not a commit: $1" >&2
  exit 2
}

# Origin's default branch. Its name, like every branch name here, is only
# ever held in a variable.
tab=$(printf '\t')
heads=$(git ls-remote --symref origin HEAD) || {
  echo "origin-contains: git ls-remote origin failed" >&2
  exit 2
}
trunk=
while IFS= read -r line; do
  case $line in
    "ref: refs/heads/"*"${tab}HEAD") t=${line#ref: refs/heads/}; trunk=${t%"${tab}HEAD"} ;;
  esac
done <<EOF
$heads
EOF
if [ -z "$trunk" ]; then
  t=$(git symbolic-ref -q refs/remotes/origin/HEAD) && trunk=${t#refs/remotes/origin/}
fi
[ -n "$trunk" ] || trunk=main

contained=$(git for-each-ref --format='%(refname)' --contains "$sha" refs/remotes/origin/) || {
  echo "origin-contains: git for-each-ref failed" >&2
  exit 2
}
list=$(printf '%s\n%s\n' "refs/remotes/origin/$trunk" "$contained" |
  grep -vx 'refs/remotes/origin/HEAD' | sort -u)

found=1
while IFS= read -r ref; do
  [ -n "$ref" ] || continue
  b=${ref#refs/remotes/origin/}
  if err=$(git fetch -q --no-tags origin "+refs/heads/$b:$ref" 2>&1); then
    if git merge-base --is-ancestor "$sha" "$ref"; then
      printf 'contains %s\n' "$b"
      found=0
    else
      rc=$?
      if [ "$rc" -ne 1 ]; then
        echo "origin-contains: git merge-base failed for origin branch $b" >&2
        exit 2
      fi
      printf 'lacks %s\n' "$b"
    fi
  else
    case $err in
      *"couldn't find remote ref"*) printf 'gone %s\n' "$b" ;;
      *) printf '%s\n' "$err" >&2; exit 2 ;;
    esac
  fi
done <<EOF
$list
EOF

exit "$found"
