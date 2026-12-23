#!/bin/sh
# Classify a git remote URL by transport and print its host (and port),
# for the origin readiness probe (repo-init step 5,
# references/origin-remote.md). Pure string handling; no network access.
#
# Usage: sh classify-url.sh URL
#
# Output, one line:
#   local path: no readiness probe
#   transport: T host: HOST[ port: PORT]
#   where T is HTTPS, HTTP (unencrypted), SSH, or any other scheme's own
#   name (for example "git"), which is outside the readiness flow.
#
# Rules git applies: a Windows drive path (C:...) is local, not an
# SCP-style host:path; a path with no colon before its first / is local.
# A bracketed IPv6 host prints without its brackets.
#
# Exit status: 0 after classifying, 2 for a usage error.

set -eu

[ $# -eq 1 ] && [ -n "$1" ] || { echo "usage: sh classify-url.sh URL" >&2; exit 2; }
u=$1
case "$u" in
  file://*|/*|.*|[A-Za-z]:*) echo "local path: no readiness probe";;
  *://*) t=${u%%://*}; h=${u#*://}; h=${h%%/*}; h=${h##*@}; p=
    case "$h" in
      \[*\]:*) p=${h##*]:}; h=${h%]:*}; h=${h#?};;
      \[*\]) h=${h%?}; h=${h#?};;
      *:*) p=${h##*:}; h=${h%:*};;
    esac
    case "$t" in https) t=HTTPS;; http) t='HTTP (unencrypted)';; ssh) t=SSH;; esac
    echo "transport: $t host: $h${p:+ port: $p}";;
  *) case "${u%%/*}" in
       *:*) h=${u%%:*}; case "$u" in \[*\]:*|*@\[*\]:*) h=${u%%]:*};; esac
         h=${h##*@}; echo "transport: SSH host: ${h#[[]}";;
       *) echo "local path: no readiness probe";;
     esac;;
esac
