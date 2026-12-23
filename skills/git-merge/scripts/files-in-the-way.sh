#!/bin/sh
# List untracked or ignored files that a merge of <source-ref> into
# <target-ref> would overwrite. git-merge step 7 runs it after checking out
# the target:
#
#   sh "<skill-dir>/scripts/files-in-the-way.sh" <target-ref> <source-ref>
#
# A path is in the way when the source adds it since the merge base, the
# target does not track it, and something exists on disk at that path or at
# one of its parents (an ignored file `dd` where the source adds `dd/inner`).
# `git status --short` hides ignored files, and `git merge` overwrites them
# silently even with --no-overwrite-ignore. Diffing from the merge base, not
# from the target tip, keeps out files the target stopped tracking but left
# on disk, which an older source shows as added although the merge never
# touches them. The target's tree is read with `git ls-tree`, since Git Bash
# may rewrite a `<ref>:<path>` argument (such as `x:.env`).
#
# Output: one "file in the way: <path>" line per path, sorted.
# Exit status:
#   0  nothing is in the way
#   1  paths are listed; move or back them up, never delete them
#   2  usage error, no merge base, or a git error

set -eu

if [ "$#" -ne 2 ]; then
  echo "usage: files-in-the-way.sh <target-ref> <source-ref>" >&2
  exit 2
fi
target=$1 source=$2

top=$(git rev-parse --show-toplevel) || exit 2
git rev-parse -q --verify "$target^{commit}" >/dev/null || {
  echo "files-in-the-way: not a commit: $target" >&2; exit 2; }
git rev-parse -q --verify "$source^{commit}" >/dev/null || {
  echo "files-in-the-way: not a commit: $source" >&2; exit 2; }
base=$(git merge-base "$target" "$source") || {
  echo "files-in-the-way: $target and $source share no merge base" >&2; exit 2; }

# Each git call is checked on its own, never inside a pipeline, so a failure
# is never hidden.
tmp=$(mktemp -d) || exit 2
trap 'rm -rf "$tmp"' EXIT
git diff --name-only -z --no-renames --diff-filter=A "$base" "$source" > "$tmp/added" || {
  echo "files-in-the-way: git diff failed" >&2; exit 2; }
tr '\0' '\n' < "$tmp/added" > "$tmp/list"

while IFS= read -r p; do
  q=$p
  while :; do
    if [ -L "$top/$q" ] || { [ -e "$top/$q" ] && { [ "$q" = "$p" ] || [ ! -d "$top/$q" ]; }; }; then
      t=$(git --literal-pathspecs ls-tree --full-tree --name-only "$target" -- "$q") || {
        echo "files-in-the-way: git ls-tree failed for $q" >&2; exit 2; }
      [ -n "$t" ] || echo "file in the way: $q"
      break
    fi
    case $q in */*) q=${q%/*} ;; *) break ;; esac
  done
done < "$tmp/list" > "$tmp/found"

[ -s "$tmp/found" ] || exit 0
sort -u "$tmp/found"
exit 1
