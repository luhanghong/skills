#!/bin/sh
# Copy every file in shared/ into each skill's references/ directory, so a
# skill installed on its own (for example with npx skills) still carries it.
#
# Usage: scripts/sync-shared.sh [--check]
#   --check  write nothing; exit 1 when any copy is missing or differs.
#
# Environment: SKILLS_ROOT overrides the repository root (default: the
# parent of this script's directory).

set -eu

root=${SKILLS_ROOT:-$(cd "$(dirname "$0")/.." && pwd -P)}
check=0
case "${1:-}" in
  --check) check=1 ;;
  "") ;;
  *) echo "usage: $0 [--check]" >&2; exit 2 ;;
esac

render() {
  # $1: source file name relative to shared/
  printf '<!-- Generated from shared/%s by scripts/sync-shared.sh. Edit the source, then re-run the script. -->\n\n' "$1"
  cat "$root/shared/$1"
}

status=0
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT HUP INT TERM

for src in "$root"/shared/*; do
  [ -f "$src" ] || continue
  name=${src##*/}
  render "$name" > "$tmp"
  for skill in "$root"/skills/*/; do
    [ -f "${skill}SKILL.md" ] || continue
    dest="${skill}references/$name"
    if [ -f "$dest" ] && cmp -s "$tmp" "$dest"; then
      continue
    fi
    if [ "$check" -eq 1 ]; then
      echo "out of date: ${dest#"$root"/}"
      status=1
    else
      mkdir -p "${skill}references"
      cp "$tmp" "$dest"
      echo "wrote: ${dest#"$root"/}"
    fi
  done
done

if [ "$check" -eq 1 ] && [ "$status" -ne 0 ]; then
  echo "run scripts/sync-shared.sh to update the copies" >&2
fi
exit "$status"
