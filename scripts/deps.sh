#!/bin/sh
# Print the given skills and every skill they need, transitively, one per
# line. A skill needs another when any of its Markdown files reads a file
# from it (`../<skill>/...`) or runs it (invoke `<skill>`).
#
# Usage: scripts/deps.sh [--direct] <skill...>
#   --direct  print only what the given skills need themselves.
# Exit status: 0 ok, 1 a skill is not in this set, 2 usage error.
#
# Environment: SKILLS_ROOT overrides the repository root.

set -eu

root=${SKILLS_ROOT:-$(cd "$(dirname "$0")/.." && pwd -P)}
direct=0
case "${1:-}" in --direct) direct=1; shift ;; esac
[ $# -ge 1 ] || { echo "usage: $0 [--direct] <skill...>" >&2; exit 2; }

direct_deps() {
  find "$root/skills/$1" -name '*.md' ! -name terms.md -exec cat {} + | {
    grep -oE '`\.\./[a-z0-9-]+/|[Ii]nvok(e|es|ed|ing) `[a-z0-9-]+`' || true
  } | sed 's|^`\.\./||; s|/$||; s|^[Ii]nvok[a-z]* `||; s|`$||' | sort -u
}

if [ "$direct" -eq 1 ]; then
  for s in "$@"; do
    [ -f "$root/skills/$s/SKILL.md" ] || { echo "no such skill: $s" >&2; exit 1; }
    direct_deps "$s"
  done | sort -u
  exit
fi

todo="$*" seen=
while [ -n "$todo" ]; do
  # shellcheck disable=SC2086
  set -- $todo
  s=$1; shift; todo="$*"
  case " $seen " in *" $s "*) continue ;; esac
  [ -f "$root/skills/$s/SKILL.md" ] || { echo "no such skill: $s" >&2; exit 1; }
  seen="$seen $s"
  todo="$todo $(direct_deps "$s" | tr '\n' ' ')"
  todo=${todo#"${todo%%[! ]*}"}
done
# shellcheck disable=SC2086
printf '%s\n' $seen
