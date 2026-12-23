#!/bin/sh
# Report every project rule that would keep a brand file out of git or out
# of GitHub's downloads. repo-brand runs it at step 6, from the repository
# toplevel:
#
#   sh "<skill-dir>/scripts/check-tracked.sh" [<brand-dir>]
#
# <brand-dir>  the brand tree, relative to the toplevel; default assets/brand.
#
# It tests the files under <brand-dir> plus sample paths for outputs that do
# not exist yet (git check-ignore and git check-attr accept such paths), and
# prints one line per hit:
#   rule <source>:<line>:<pattern> <path>
#                                     git ignores the path, by this rule
#   lfs <path>                        the path is stored through Git LFS
#   export-ignore <path>              the path, or a parent directory, is
#                                     left out of source archives
# The generator's staging directories (<brand-dir>/.build-*/) are skipped.
#
# Exit status:
#   0  no hit: every brand file is committed as a plain blob and archived
#   1  at least one hit was printed
#   2  usage error, or not inside a git work tree

set -eu

if [ "$#" -gt 1 ]; then
  echo "usage: check-tracked.sh [<brand-dir>]" >&2
  exit 2
fi
dir=${1:-assets/brand}
dir=${dir%/}
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || {
  echo "check-tracked.sh: not inside a git work tree" >&2
  exit 2
}

tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT

{
  git ls-files -co --exclude-standard -- "$dir"
  git ls-files -o -i --exclude-standard -- "$dir"
  for p in svg/mark/mark-light.svg png/mark/mark-light-512.png \
           png/icon/favicon.ico pdf/mark/mark-light.pdf source/master.svg \
           palette/brand.css README.md; do
    printf '%s/%s\n' "$dir" "$p"
  done
} | grep -v "^$dir/\.build-" | sort -u > "$tmp"

hits=0

# Without -v, check-ignore prints only paths that end up ignored; with -v it
# would also print paths a negation pattern re-includes.
paths=$(git check-ignore --no-index --stdin < "$tmp" || true)
if [ -n "$paths" ]; then
  printf '%s\n' "$paths" | git check-ignore -v --no-index --stdin |
    sed 's/^/rule /; s/\t/ /'
  hits=1
fi

# Directory patterns (`assets/ export-ignore`) match only a path given with
# a trailing slash, so every directory on the way to a file is tested too.
attrs=$({ cat "$tmp"
          awk -F/ '{ d = ""; for (i = 1; i < NF; i++) { d = d $i "/"; print d } }' "$tmp" | sort -u
        } | git check-attr --stdin filter export-ignore |
  sed -n 's/^\(.*\): filter: lfs$/lfs \1/p; s/^\(.*\): export-ignore: set$/export-ignore \1/p')
if [ -n "$attrs" ]; then
  printf '%s\n' "$attrs"
  hits=1
fi

exit "$hits"
