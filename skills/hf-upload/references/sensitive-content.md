# Sensitive-content rules

Reference for `hf-upload` step 5. The scan loop is in SKILL.md (Reference: pre-gate checks); this file holds the filename list and the two patterns it needs. Step 5 stops when this file is missing, so an upload is never left unscanned.

## Filenames

* **Filenames**: `.env`, `.env.*` (except `.env.example`, `.env.sample`, `.env.template`), `credentials.*`, `*.pem`, `*.key`, `*_rsa`, `id_rsa*`, `*.keystore`, `*.p12`, `*.pfx`.

Match the list against the last path segment with shell glob semantics. The three `.env.*` exemptions are committed templates that document a `.env`; their content still gets the pattern scan.

## Patterns

`VALUE_RE` joins a private-key header, Hugging Face, GitHub, AWS, Slack, JWT, and `sk-` key shapes, and a credential keyword (any case) assigned a literal value. Bare words like `token` outside such an assignment are not matches. The pattern holds both quote kinds and a backtick, so assign it from a quoted heredoc:

```sh
VALUE_RE=$(cat <<'RE'
-----BEGIN [A-Z ]*PRIVATE KEY-----|hf_[A-Za-z0-9]{30,}|ghp_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{20,}|AKIA[0-9A-Z]{16}|xox[baprs]-[A-Za-z0-9-]+|eyJ[A-Za-z0-9_-]{20,}|([Aa][Pp][Ii][_-]?[Kk][Ee][Yy]|[Tt][Oo][Kk][Ee][Nn]|[Pp][Aa][Ss][Ss][Ww][Oo][Rr][Dd]|[Ss][Ee][Cc][Rr][Ee][Tt])[A-Za-z_]*['"]?[[:space:]]*[:=][[:space:]]*(['"][^'"$][^'"]{7,}|([^'"[:space:]()<>`$.]{8,}|[^'"[:space:]()<>`$]*[.][^'"[:space:]()<>`$]*[^'"[:space:]()<>`$A-Za-z0-9_.,;][^'"[:space:]()<>`$]*)([[:space:]]|$))|sk-[A-Za-z0-9_-]{20,}
RE
)
```

`HOME_RE` matches home paths that name a real user. A `<user>` placeholder, `~/`, `$HOME`, and `%USERPROFILE%` name no user and are not matches.

```sh
HOME_RE='/(home|Users)/[A-Za-z0-9._-]+/|[A-Za-z]:[\\]+[Uu][Ss][Ee][Rr][Ss][\\]+[A-Za-z0-9._-]+[\\]'
```

Assign both in the same shell invocation as the scan loop, and pass each to grep after `-e`: the private-key pattern starts with `-`, and without `-e` grep reads it as an option and exits 2.
