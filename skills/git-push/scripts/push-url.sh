#!/bin/sh
# Tell whether a push to origin lands where every read of origin (fetch,
# ls-remote) looks. git-push step 2 and git-tag step 7 run it from anywhere
# inside the work tree:
#
#   sh "<skill-dir>/scripts/push-url.sh"
#
# It compares `git remote get-url origin` (which applies insteadOf) with every
# URL of `git remote get-url --push --all origin` (which applies pushurl and
# pushInsteadOf). A local path is compared as the directory it resolves to,
# so C:/x/o.git, /c/x/o.git, /tmp mounts, file:// URLs, relative URLs (git
# resolves them against the top of the work tree), a trailing / and a missing
# .git all count as one repository; where cygpath exists (Git for Windows) the
# resolved path is converted with `cygpath -m` and compared ignoring case. Any
# other URL keeps its spelling minus one trailing / and .git.
#
# Output:
#   same               every push URL of origin is its fetch URL
#   split <push-url>   one line per push URL that differs, as git spells it
# Exit status:
#   0  same, or split lines printed
#   2  there is no origin remote (git's message on stderr)
#   1  any other error (not in a work tree, git failed)

set -eu

top=$(git rev-parse --show-toplevel 2>/dev/null) || {
  echo 'push-url: not inside a git work tree' >&2
  exit 1
}
cd "$top"

norm() {
  u=${1%/}
  case $u in file://*) u=${u#file://} ;; esac
  for d in "$u" "$u.git"; do
    if r=$(CDPATH='' cd -- "$d" 2>/dev/null && pwd -P); then
      if command -v cygpath >/dev/null 2>&1; then
        r=$(cygpath -m "$r" | tr '[:upper:]' '[:lower:]')
      fi
      printf '%s\n' "$r"
      return 0
    fi
  done
  printf '%s\n' "${u%.git}"
}

st=0
fetch=$(git remote get-url origin) || st=$?
[ "$st" -eq 0 ] || exit "$([ "$st" -eq 2 ] && echo 2 || echo 1)"
push=$(git remote get-url --push --all origin) || exit 1

f=$(norm "$fetch")
out=$(printf '%s\n' "$push" | while IFS= read -r p; do
  [ -n "$p" ] || continue
  [ "$(norm "$p")" = "$f" ] || printf 'split %s\n' "$p"
done)
if [ -n "$out" ]; then
  printf '%s\n' "$out"
else
  echo same
fi
