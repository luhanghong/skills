#!/bin/sh
# Download the canonical text of one license, verbatim, for repo-docs
# (references/licenses.md). Never writes a remembered text.
#
# Usage: sh fetch-license.sh SPDX-ID OUT
#   SPDX-ID  one SPDX license id in its canonical case (MIT, Apache-2.0,
#            GPL-3.0-or-later, CC-BY-NC-4.0), not an expression.
#   OUT      file to write, in an existing directory; replaced atomically.
#
# Sources, in order:
#   1. choosealicense.com (what GitHub's license detection is built on):
#      the id lowercased, with a GNU -only or -or-later suffix dropped
#      (both suffixes share one text). Its YAML front matter is removed.
#   2. When choosealicense has no such file (HTTP error), the SPDX License
#      List text for the exact id, which carries no front matter.
# The license text itself is never edited: typographic quotes and other
# non-ASCII characters (MulanPSL-2.0 holds Chinese) are kept as served.
#
# Output on success:
#   fetched ID from choosealicense|spdx as OUT
#   non-ASCII lines: N (kept verbatim)          (only when N > 0)
#   placeholders: TOKEN...                      (only when any are found)
# Placeholders are short [..] or <..> tokens; which to fill is decided by
# references/licenses.md, not by this script.
#
# Exit status: 0 fetched; 1 download failed, the id is unknown to both
# sources, or the text came back empty; 2 usage error.

set -eu
LC_ALL=C
export LC_ALL

die() { printf 'fetch-license: %s\n' "$2" >&2; exit "$1"; }

[ $# -eq 2 ] || die 2 "usage: sh fetch-license.sh SPDX-ID OUT"
id=$1 out=$2
case "$id" in ''|*[!A-Za-z0-9.+-]*) die 2 "not a single SPDX license id: $id" ;; esac
[ -n "$out" ] || die 2 "OUT is empty"
[ ! -d "$out" ] || die 2 "OUT is a directory: $out"
dir=$(dirname -- "$out")
[ -d "$dir" ] || die 2 "output directory does not exist: $dir"

key=$(printf '%s' "$id" | tr 'A-Z' 'a-z')
case "$key" in
  gpl-*|lgpl-*|agpl-*) key=${key%-only}; key=${key%-or-later} ;;
esac

src="$out.src" tmp="$out.tmp"
trap 'rm -f -- "$src" "$tmp"' EXIT
rm -f -- "$src" "$tmp"

rc=0
curl -fsL -o "$src" "https://raw.githubusercontent.com/github/choosealicense.com/gh-pages/_licenses/$key.txt" || rc=$?
if [ "$rc" -eq 0 ]; then
  from=choosealicense
  # Keep only what follows the second --- line, minus one leading blank line.
  awk 'n >= 2 { print; next } /^---$/ { n++ }' "$src" | sed '1{/^$/d;}' > "$tmp"
elif [ "$rc" -eq 22 ]; then
  rc=0
  curl -fsL -o "$src" "https://raw.githubusercontent.com/spdx/license-list-data/main/text/$id.txt" || rc=$?
  [ "$rc" -ne 22 ] || die 1 "no text for '$id' at choosealicense ($key) or in the SPDX list; check the id's spelling and case"
  [ "$rc" -eq 0 ] || die 1 "download from the SPDX list failed (curl exit $rc)"
  from=spdx
  cp -- "$src" "$tmp"
else
  die 1 "download from choosealicense failed (curl exit $rc)"
fi

[ -s "$tmp" ] && grep -q '[^[:space:]]' "$tmp" || die 1 "downloaded text for '$id' is empty"
mv -f -- "$tmp" "$out"
echo "fetched $id from $from as $out"

n=$(grep -c '[^	 -~]' "$out" || true)
[ "${n:-0}" -eq 0 ] || echo "non-ASCII lines: $n (kept verbatim)"
p=$(grep -oE '\[[A-Za-z ]{1,40}\]|<[A-Za-z ]{1,40}>' "$out" | sort -u | tr '\n' ' ' || true)
[ -z "$p" ] || echo "placeholders: ${p% }"
exit 0
