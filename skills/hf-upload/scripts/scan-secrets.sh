#!/bin/sh
# Look for credentials and personal home paths before content is published.
#
#   sh scan-secrets.sh --staged [<path>...]   lines the index adds, and the
#                                             names of the staged files
#   sh scan-secrets.sh <file>...              whole files, and their names
#
# Output, one line per finding; matched text is never printed, so a secret
# does not spread into a log or a chat:
#   NAME <path>            a file name that usually holds credentials
#   SECRET <path>:<line>   a key shape, or a credential word given a literal
#   HOME <path>:<line>     a home path that names a user
#   BINARY <path>          not scanned (information, not a finding)
# Exit status: 0 no finding, 1 findings, 2 usage or git error.

set -eu
LC_ALL=C
export LC_ALL

[ $# -ge 1 ] || { echo "usage: scan-secrets.sh --staged [<path>...] | <file>..." >&2; exit 2; }

# Unquoted values skip calls, lookups, $VAR references, and <placeholders>.
SECRET_RE=$(cat <<'RE'
-----BEGIN [A-Z ]*PRIVATE KEY-----|hf_[A-Za-z0-9]{30,}|ghp_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{20,}|AKIA[0-9A-Z]{16}|xox[baprs]-[A-Za-z0-9-]+|eyJ[A-Za-z0-9_-]{20,}|([Aa][Pp][Ii][_-]?[Kk][Ee][Yy]|[Tt][Oo][Kk][Ee][Nn]|[Pp][Aa][Ss][Ss][Ww][Oo][Rr][Dd]|[Ss][Ee][Cc][Rr][Ee][Tt])[A-Za-z_]*['"]?[[:space:]]*[:=][[:space:]]*(['"][^'"$][^'"]{7,}|([^'"[:space:]()<>`$.]{8,}|[^'"[:space:]()<>`$]*[.][^'"[:space:]()<>`$]*[^'"[:space:]()<>`$A-Za-z0-9_.,;][^'"[:space:]()<>`$]*)([[:space:]]|$))|sk-[A-Za-z0-9_-]{20,}
RE
)
HOME_RE='/(home|Users)/[A-Za-z0-9._-]+/|[A-Za-z]:[\\]+[Uu][Ss][Ee][Rr][Ss][\\]+[A-Za-z0-9._-]+[\\]'

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
: > "$tmp/names"; : > "$tmp/where"; : > "$tmp/text"; : > "$tmp/out"

# Line numbers in <file> that match, into rows. A failing grep must not read
# as "no match", so its status is checked outside any pipeline.
rows() { # <pattern> <file>; -e because a pattern may start with "-"
  st=0
  grep -anE -e "$1" < "$2" > "$tmp/hits" || st=$?
  [ "$st" -le 1 ] || { echo "scan-secrets: grep failed on $2" >&2; exit 2; }
  cut -d: -f1 "$tmp/hits" > "$tmp/rows"
}
find_lines() { # <label> <pattern> <file>; reads the file in place
  rows "$2" "$3"
  while IFS= read -r n; do printf '%s %s:%s\n' "$1" "$3" "$n"; done < "$tmp/rows" >> "$tmp/out"
}
find_staged() { # <label> <pattern>
  rows "$2" "$tmp/text"
  awk -v label="$1" 'NR == FNR { hit[$1]; next } FNR in hit { print label, $0 }' \
    "$tmp/rows" "$tmp/where" >> "$tmp/out"
}

if [ "$1" = --staged ]; then
  shift
  git diff --cached --name-only --no-renames --diff-filter=d -z -- "$@" > "$tmp/z" || exit 2
  tr '\0' '\n' < "$tmp/z" > "$tmp/names"
  git -c core.quotePath=false diff --cached -U0 --no-renames --no-color --no-ext-diff \
    --no-textconv --src-prefix=a/ --dst-prefix=b/ -- "$@" > "$tmp/diff" || exit 2
  # Line k of "where" says which file and line, line k of "text" came from.
  awk -v where="$tmp/where" -v text="$tmp/text" '
    /^diff --git / { hunk = 0; next }
    !hunk && /^\+\+\+ / { p = substr($0, 7); sub(/\t$/, "", p); next }
    !hunk && /^Binary files / {
      p = $0; sub(/^.* and b\//, "", p); sub(/ differ$/, "", p); print "BINARY " p; next }
    /^@@ / { hunk = 1; n = $3; sub(/^\+/, "", n); sub(/,.*/, "", n); n += 0; next }
    hunk && /^\+/ { print p ":" n++ > where; print substr($0, 2) > text }
  ' "$tmp/diff" > "$tmp/out"
  find_staged SECRET "$SECRET_RE"
  find_staged HOME "$HOME_RE"
else
  for f in "$@"; do
    [ -f "$f" ] && [ -r "$f" ] || { echo "scan-secrets: cannot read $f" >&2; exit 2; }
    printf '%s\n' "$f" >> "$tmp/names"
    # A NUL in the first 64 KiB marks weights and other binaries.
    if [ "$(dd if="$f" bs=65536 count=1 2>/dev/null | tr -dc '\000' | wc -c)" -ne 0 ]; then
      printf 'BINARY %s\n' "$f" >> "$tmp/out"
      continue
    fi
    find_lines SECRET "$SECRET_RE" "$f"
    find_lines HOME "$HOME_RE" "$f"
  done
fi

while IFS= read -r p; do
  case ${p##*/} in
    .env.example|.env.sample|.env.template) ;;
    .env|.env.*|credentials.*|*.pem|*.key|*_rsa|id_rsa*|*.keystore|*.p12|*.pfx)
      printf 'NAME %s\n' "$p" ;;
  esac
done < "$tmp/names" >> "$tmp/out"

cat "$tmp/out"
awk '!/^BINARY / { found = 1 } END { exit found }' "$tmp/out"
