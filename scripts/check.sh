#!/bin/sh
# Validate the skill set against the authoring rules in AGENTS.md, the plugin
# lists, and the root git files against the baseline repo-init ships.
#
# Usage: scripts/check.sh
# Exit status is 1 when any check fails. Token budgets are not measured here
# (they need a tokenizer); see AGENTS.md, Skill authoring.
#
# Environment: SKILLS_ROOT overrides the repository root.

set -eu

root=${SKILLS_ROOT:-$(cd "$(dirname "$0")/.." && pwd -P)}
status=0
fail() { echo "FAIL: $*"; status=1; }

terms_line='Terms such as choice question, independent reads, invoke, and suggest follow `references/terms.md`; in a non-interactive session every gate ends this skill.'

for dir in "$root"/skills/*/; do
  dir=${dir%/}
  skill=${dir##*/}
  file="$dir/SKILL.md"
  [ -f "$file" ] || { fail "$skill: no SKILL.md"; continue; }

  # Frontmatter: top-level keys and their (joined) values.
  fm=$(awk 'NR==1 && $0!="---" {exit} NR>1 && $0=="---" {exit} NR>1 {print}' "$file")
  [ -n "$fm" ] || { fail "$skill: missing frontmatter"; continue; }
  keys=$(printf '%s\n' "$fm" | sed -n 's/^\([A-Za-z_-]*\):.*/\1/p')
  for k in $keys; do
    case "$k" in name|description|compatibility) ;; *) fail "$skill: frontmatter key '$k' not allowed" ;; esac
  done
  value() {
    printf '%s\n' "$fm" | awk -v k="$1" '
      $0 ~ "^" k ":" { on=1; v=$0; sub("^" k ":[ ]*", "", v); if (v ~ /^[>|][-+]?$/) v=""; next }
      on && /^[ \t]/ { s=$0; sub(/^[ \t]+/, "", s); v = (v=="" ? s : v " " s); next }
      on { exit }
      END { print v }'
  }
  name=$(value name)
  desc=$(value description)
  compat=$(value compatibility)
  [ "$name" = "$skill" ] || fail "$skill: name '$name' does not match its directory"
  printf '%s' "$name" | grep -Eq '^[a-z0-9]+(-[a-z0-9]+)*$' || fail "$skill: name must be lowercase letters, digits, and single hyphens"
  [ "${#name}" -le 64 ] || fail "$skill: name longer than 64 characters"
  [ -n "$desc" ] || fail "$skill: empty description"
  [ "${#desc}" -le 1024 ] || fail "$skill: description is ${#desc} characters (max 1024)"
  case "$desc" in *[\<\>]*) fail "$skill: description contains < or > (rejected by Anthropic's skill upload)" ;; esac
  [ "${#compat}" -le 500 ] || fail "$skill: compatibility is ${#compat} characters (max 500)"

  lines=$(wc -l < "$file")
  [ "$lines" -lt 500 ] || fail "$skill: SKILL.md has $lines lines (max 499)"
  grep -qxF "$terms_line" "$file" || fail "$skill: Procedure does not start with the shared terms line"
  ! grep -qx '#\{1,6\} Rationale' "$file" || fail "$skill: rationale belongs in references/rationale.md, not SKILL.md"

  # A reference over 100 lines opens with a contents list. Copies of
  # shared/ files are generated and exempt.
  for ref in "$dir"/references/*.md; do
    [ -f "$ref" ] || continue
    [ -f "$root/shared/${ref##*/}" ] && continue
    [ "$(wc -l < "$ref")" -le 100 ] && continue
    head -n 5 "$ref" | grep -qx '## Contents' || fail "$skill: ${ref##*/} has over 100 lines and no '## Contents' in its first 5 lines"
  done

  # Scripts parse as POSIX sh.
  for sc in "$dir"/scripts/*.sh; do
    [ -f "$sc" ] || continue
    sh -n "$sc" 2>/dev/null || fail "$skill: scripts/${sc##*/} has a shell syntax error"
  done

  # Repository files are English ASCII only (AGENTS.md, Conventions).
  nonascii=$(LC_ALL=C grep -rl '[^ -~	]' "$dir" 2>/dev/null || true)
  [ -z "$nonascii" ] || fail "non-ASCII content in: $(printf %s "$nonascii" | sed "s|$root/||g" | tr "\n" " ")"
done

"$root/scripts/sync-shared.sh" --check || status=1

# Files a skill writes into projects are project content (shared/terms.md):
# they name no skill of this set and no user-level skills directory.
names=
for dir in "$root"/skills/*/; do dir=${dir%/}; names="${names:+$names|}${dir##*/}"; done
leaks=$(grep -rlE "(^|[^A-Za-z0-9-])($names)([^A-Za-z0-9-]|\$)|~/\.agents" "$root"/skills/*/assets 2>/dev/null || true)
[ -z "$leaks" ] || fail "assets name a skill of this set or ~/.agents: $(printf %s "$leaks" | sed "s|$root/||g" | tr "\n" " ")"

# Plugins: every skill is in exactly one plugin of the marketplace file, and
# a plugin holds every skill its own skills need, so each installs alone.
market="$root/.claude-plugin/marketplace.json"
lists=$(awk '
  /"name":/ { n=$0; sub(/.*"name": *"/, "", n); sub(/".*/, "", n) }
  /"source":/ { next }
  /"\.\// { s=$0; sub(/.*"\.\//, "", s); sub(/".*/, "", s); print n, s }' "$market")
# A plugin installs a copy of its source directory, so the source is skills/
# and not the repository root, whose other files no user needs.
! grep '"source":' "$market" | grep -qv '"source": "\./skills",' || fail "marketplace.json: a plugin source is not ./skills"
for dir in "$root"/skills/*/; do
  skill=$(basename "$dir")
  plugin=$(printf '%s\n' "$lists" | awk -v s="$skill" '$2 == s { print $1 }')
  case "$plugin" in
    '') fail "$skill: in no plugin of marketplace.json"; continue ;;
    *[[:space:]]*) fail "$skill: in more than one plugin of marketplace.json"; continue ;;
  esac
  for d in $("$root/scripts/deps.sh" --direct "$skill"); do
    printf '%s\n' "$lists" | grep -qxF "$plugin $d" || fail "$skill: needs $d, which plugin $plugin does not hold"
  done
done
for s in $(printf '%s\n' "$lists" | awk '{ print $2 }'); do
  [ -f "$root/skills/$s/SKILL.md" ] || fail "marketplace.json lists $s, which does not exist"
done

tmp1=$(mktemp) tmp2=$(mktemp)
trap 'rm -f "$tmp1" "$tmp2"' EXIT HUP INT TERM

# git-commit and hf-upload install apart, so each carries the
# sensitive-content rules; the two copies must match.
rules() {
  grep -hE '^ *\* \*\*Filenames\*\*:' "$@" | sed 's/^ *//'
  awk '/^VALUE_RE=/ { on=1 } on { print } on && /^\)$/ { on=0 } /^HOME_RE=/ { print }' "$@"
}
rules "$root/skills/git-commit/SKILL.md" "$root/skills/git-commit/references/sensitive-content.md" > "$tmp1"
rules "$root/skills/hf-upload/references/sensitive-content.md" > "$tmp2"
[ "$(wc -l < "$tmp1")" -eq 6 ] || fail "git-commit: sensitive-content rules not found where check.sh reads them"
cmp -s "$tmp1" "$tmp2" || fail "sensitive-content rules differ between git-commit and hf-upload"

# This repository's own git files are instances of the baseline repo-init
# ships (skills/repo-init/assets), which is canonical. .gitmessage differs
# only in its filled Project, Workflow, and Adopted lines; .gitignore may
# only append a project section.
base="$root/skills/repo-init/assets"
norm() { sed -E 's/^(#  Project:).*/\1/; s/^(#[[:space:]]*(Workflow|Adopted):).*/\1/' "$1"; }
cmp -s "$root/.gitattributes" "$base/gitattributes" || fail ".gitattributes differs from skills/repo-init/assets/gitattributes"
norm "$base/gitmessage" > "$tmp1"; norm "$root/.gitmessage" > "$tmp2"
cmp -s "$tmp1" "$tmp2" || fail ".gitmessage differs from skills/repo-init/assets/gitmessage beyond its filled lines"
head -n "$(wc -l < "$base/gitignore")" "$root/.gitignore" | cmp -s - "$base/gitignore" || fail ".gitignore does not start with skills/repo-init/assets/gitignore"

[ "$status" -eq 0 ] && echo "all checks passed"
exit "$status"
