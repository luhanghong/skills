#!/bin/sh
# Report the state of skills adapter links and archive excludes in the
# current directory, read-only (repo-init step 1).
#
# Usage: sh adapter-probe.sh
#   Run from the directory being set up (the repository toplevel when it
#   is already a repository). Takes no arguments.
#
# Output, one line each (see references/adapter-links.md for the states):
#   archive excludes: on | off | n/a (not a git repository)
#   broken: PATH | malformed: PATH | unregistered: PATH
#   not export-ignored: DIR/
#
# Exit status: 0 after reporting (whatever the states), 2 for a usage error.

set -eu

[ $# -eq 0 ] || { echo "adapter-probe: takes no arguments" >&2; exit 2; }

if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  ex=$(git check-attr export-ignore -- .gitmessage)
  case "$ex" in *": set") echo "archive excludes: on";; *) echo "archive excludes: off";; esac
  # Tracked symlinks: mode 120000. The path is everything after the tab, so
  # paths with spaces stay whole; quotePath=false keeps non-ASCII unquoted.
  git -c core.quotePath=false ls-files -s | awk -F '\t' '$1 ~ /^120000 / { print $2 }' |
  while IFS= read -r l; do
    t=$(git cat-file -p ":$l" | tr -d '\r\n')
    case "$t" in *.agents/skills) ;; *) continue;; esac
    [ "$(git cat-file -s ":$l")" -eq "${#t}" ] || echo "malformed: $l"
    { [ -L "$l" ] && [ -e "$l" ]; } || echo "broken: $l"
    case "$ex" in *": set")
      d=${l%%/*}
      case "$(git check-attr export-ignore -- "$d/")" in *": set") ;; *) echo "not export-ignored: $d/";; esac;;
    esac
  done
else
  echo "archive excludes: n/a (not a git repository)"
fi
# Plain-file adapters (symlinks off, or copied): .<tool>/skills holding a
# path that ends in .agents/skills. An unmatched glob stays literal and the
# -f test skips it.
for f in .[!.]*/skills; do
  [ -f "$f" ] && [ ! -L "$f" ] || continue
  case "$(tr -d '\r\n' < "$f")" in *.agents/skills) ;; *) continue;; esac
  [ "$(git ls-files -s -- "$f" 2>/dev/null | cut -d' ' -f1)" = 120000 ] && continue
  if [ "$(grep -c '' "$f")" -eq 1 ]; then echo "unregistered: $f"; else echo "malformed: $f"; fi
done
exit 0
