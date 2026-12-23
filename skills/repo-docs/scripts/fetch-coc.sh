#!/bin/sh
# Download a code of conduct for repo-docs (references/community.md) and
# normalize it: typographic quotes become ASCII, a leading YAML front
# matter block and leading and trailing blank lines are dropped.
#
# Usage: sh fetch-coc.sh URL OUT
#   URL  a source URL from the table in references/community.md.
#   OUT  file to write, in an existing directory; replaced atomically.
#
# Output on success:
#   fetched URL as OUT
#   ascii ok | non-ASCII left: (followed by the offending lines, numbered)
# "non-ASCII left" means the upstream text changed: report those lines
# instead of writing the file into the repository.
#
# Exit status: 0 fetched (check the ascii line); 1 download failed or the
# text came back empty; 2 usage error.

set -eu
LC_ALL=C
export LC_ALL

die() { printf 'fetch-coc: %s\n' "$2" >&2; exit "$1"; }

[ $# -eq 2 ] || die 2 "usage: sh fetch-coc.sh URL OUT"
url=$1 out=$2
case "$url" in https://*) ;; *) die 2 "not an https URL: $url" ;; esac
[ -n "$out" ] || die 2 "OUT is empty"
[ ! -d "$out" ] || die 2 "OUT is a directory: $out"
dir=$(dirname -- "$out")
[ -d "$dir" ] || die 2 "output directory does not exist: $dir"

src="$out.src" tmp="$out.tmp"
trap 'rm -f -- "$src" "$tmp"' EXIT
rm -f -- "$src" "$tmp"

rc=0
curl -fsSL -o "$src" "$url" || rc=$?
[ "$rc" -eq 0 ] || die 1 "download failed (curl exit $rc): $url"

q1=$(printf '\342\200\230') q2=$(printf '\342\200\231')
q3=$(printf '\342\200\234') q4=$(printf '\342\200\235')
# Front matter only when the file starts with ---; then quotes; then trim
# blank lines at both ends.
awk 'NR == 1 && $0 == "---" { fm = 1; next } fm { if ($0 == "---") fm = 0; next } { print }' "$src" |
  sed "s/$q1/'/g; s/$q2/'/g; s/$q3/\"/g; s/$q4/\"/g" |
  awk '/./ { while (n > 0) { print ""; n-- } print; s = 1; next } s { n++ }' > "$tmp"
[ -s "$tmp" ] || die 1 "downloaded text is empty: $url"
mv -f -- "$tmp" "$out"
echo "fetched $url as $out"

rc=0
grep -n '[^	 -~]' "$out" > "$src" || rc=$?
case $rc in
  0) echo "non-ASCII left:"; cat "$src" ;;
  1) echo "ascii ok" ;;
  *) die 1 "could not check $out for non-ASCII characters" ;;
esac
exit 0
