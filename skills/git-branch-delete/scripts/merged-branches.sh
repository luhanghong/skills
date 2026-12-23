#!/bin/sh
# List, then delete, the local short-lived branches fully merged into a base.
# git-branch-delete runs it for "remove merged branches", once per base:
#
#   sh "<skill-dir>/scripts/merged-branches.sh" list <base> <type>...
#   sh "<skill-dir>/scripts/merged-branches.sh" delete <base> <set-id> <type>...
#
# <base>    a local branch, spelled exactly as refs/heads/<base> stores it.
# <type>    feature, bugfix, hotfix, or release; the branches under
#           refs/heads/<type>/ are the candidates.
# <set-id>  the id that list printed for the set the user confirmed.
#
# A candidate is listed when `git for-each-ref --merged refs/heads/<base>`
# reports it: every commit it holds is reachable from <base>. The current
# branch and any branch checked out in a worktree (compared ignoring case)
# are kept. Branch names go from git to git inside this script, quoted, so
# no name is ever pasted into a command line.
#
# list prints one line per candidate, then the set id:
#   <tip-sha> -d <name>      delete with `git branch -d`
#   <tip-sha> -D <name>      merged into <base>, but git's own -d check
#                            (against the upstream, or HEAD without one)
#                            would refuse it, so delete with -D
#   kept <name> (<reason>)   not deleted
#   set <id>
# delete lists again, refuses when the set no longer has <set-id>, then
# deletes each listed branch with its flag and prints git's output plus
# "deleted <name> <tip-sha>" per branch.
#
# Exit status:
#   0  listed, or every listed branch deleted
#   1  a git command failed (missing base, or a deletion failed; the
#      branches after it are left in place)
#   2  usage error
#   3  delete only: the set changed since it was listed; nothing deleted

set -eu

die() {
  printf 'merged-branches: %s\n' "$1" >&2
  exit "${2:-1}"
}
usage='usage: merged-branches.sh list <base> <type>... | delete <base> <set-id> <type>...'

[ $# -ge 3 ] || die "$usage" 2
mode=$1
base=$2
shift 2
want=
case $mode in
  list) ;;
  delete)
    [ $# -ge 2 ] || die "$usage" 2
    want=$1
    shift
    ;;
  *) die "$usage" 2 ;;
esac

pats=
for t in "$@"; do
  case $t in
    feature|bugfix|hotfix|release) pats="$pats refs/heads/$t/" ;;
    *) die "unknown type '$t' (feature, bugfix, hotfix, release)" 2 ;;
  esac
done

[ "$(git for-each-ref --format='%(refname)' "refs/heads/$base")" = "refs/heads/$base" ] ||
  die "no local branch is spelled exactly refs/heads/$base"

lower() { printf '%s\n' "$1" | tr '[:upper:]' '[:lower:]'; }
cur=$(lower "$(git branch --show-current)")
wt=$(git worktree list --porcelain | sed -n 's|^branch refs/heads/||p' | tr '[:upper:]' '[:lower:]')

# $pats is unquoted on purpose: it holds only the fixed words built above.
# shellcheck disable=SC2086
refs=$(git for-each-ref --format='%(objectname) %(refname:lstrip=2)' --merged "refs/heads/$base" $pats)

plan=$(printf '%s\n' "$refs" | while IFS= read -r line; do
  [ -n "$line" ] || continue
  sha=${line%% *}
  b=${line#* }
  l=$(lower "$b")
  if [ -n "$cur" ] && [ "$l" = "$cur" ]; then
    printf 'kept %s (current branch)\n' "$b"
    continue
  fi
  if printf '%s\n' "$wt" | grep -qxF -e "$l"; then
    printf 'kept %s (checked out in a worktree)\n' "$b"
    continue
  fi
  if up=$(git rev-parse --symbolic-full-name "$b@{upstream}" 2>/dev/null); then :; else up=HEAD; fi
  if git merge-base --is-ancestor "refs/heads/$b" "$up" 2>/dev/null; then f=-d; else f=-D; fi
  printf '%s %s %s\n' "$sha" "$f" "$b"
done)

id=$(printf '%s\n' "$plan" | git hash-object --stdin)

if [ "$mode" = list ]; then
  [ -z "$plan" ] || printf '%s\n' "$plan"
  printf 'set %s\n' "$id"
  exit 0
fi

if [ "$id" != "$want" ]; then
  [ -z "$plan" ] || printf '%s\n' "$plan"
  printf 'set %s\n' "$id"
  die "the set changed since it was listed; list it again and confirm the new set" 3
fi

printf '%s\n' "$plan" | while IFS= read -r line; do
  case $line in '' | 'kept '*) continue ;; esac
  sha=${line%% *}
  rest=${line#* }
  f=${rest%% *}
  b=${rest#* }
  git branch "$f" "$b" || exit 1
  printf 'deleted %s %s\n' "$b" "$sha"
done
printf 'set %s\n' "$id"
