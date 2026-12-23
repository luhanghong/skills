---
name: repo-init
description: >-
  Bootstraps a repository in any directory, empty or existing: git init or a detached template clone, the baseline git files, AGENTS.md, and CLAUDE.md, commit.template, and the workflow and branch-naming variants, then offers scaffolding and hand-offs to repo-brand, repo-docs, and repo-env-py. Use for "set up this repo", "initialize a new project", "add our git conventions here", or a first session in a fresh directory.
compatibility: Requires git 2.22 or later and a POSIX shell (Git Bash on Windows). The template-clone check reads api.github.com when origin is on GitHub.
---

# Goal

Take a directory from "files on disk" to "configured repository": a git repository (a new one on `main`), the baseline files present (this skill ships them under `assets/`, so no template repository is needed), `git commit` loading `.gitmessage`, the `Workflow:` and `Adopted:` lines holding decisions the user actually made, and any scaffolding the user chose in place. A directory cloned from a template or starter leaves with no inherited history, remote, or identity.

# When NOT to use

* The repository is configured (step 1 all checked) and the user wants no scaffolding: report that and stop.
* A commit, branch, or push: the matching `git-*` skill owns it; suggest it.
* Only a Python environment, only documents, or only brand assets: suggest `repo-env-py`, `repo-docs`, or `repo-brand`.

# Procedure

Terms such as choice question, independent reads, invoke, and suggest follow `references/terms.md`; in a non-interactive session every gate ends this skill.

Run every command in a POSIX shell from the repository toplevel. `<skill-dir>` is the skill directory; its `assets/`, `references/`, and `scripts/` resolve against it, never against the repository (which may have its own `references/`). Read each reference at the step that names it; read `references/rationale.md` when the user asks why.

**Questions.** This skill follows the ask policy in `references/terms.md`. Writing an absent baseline file, `git init` in a plain directory, and setting an unset `commit.template` are requested by "set up this repo" and easy to undo, so they run and the report lists them with their undo. The only questions are: the step-5 round (variants and scaffolding, asked together), the step-2 provenance question for a template clone, and a step that would replace something that already exists. When the skill is agent-initiated, ask once before step 2 with the whole plan.

1. **Probe, read-only.** Run these independent reads:
   * `git rev-parse --is-inside-work-tree`, `--show-toplevel`, and `--show-prefix` (all `2>/dev/null`); `git rev-list --count HEAD 2>/dev/null`.
   * `ls -a` of the directory; `ls .gitmessage .gitattributes .gitignore AGENTS.md CLAUDE.md .agents/skills 2>/dev/null`.
   * `git config --get commit.template`; `grep -E '^#\s*(Workflow|Adopted):' .gitmessage 2>/dev/null`; `git remote get-url origin 2>/dev/null`.
   * `sh "<skill-dir>/scripts/adapter-probe.sh"` (its states: `references/adapter-links.md`).

   **Stops.** A non-empty `--show-prefix` means the directory sits inside a parent repository: STOP, because `git init` would nest repositories and `git config` would write the parent's configuration; the user moves the directory out or runs this skill from the parent's toplevel. Outside any repository, STOP when the directory is `$HOME` or a filesystem root, and ask for the project directory.

   Render a checklist: git repository, baseline files (each present or missing), `commit.template`, `Workflow:`, `Adopted:`, adapter links (only when the probe printed a state), archive excludes. When every box is checked, still run step 2, then skip to step 5 for the scaffolding offer.

2. **Provenance.**
   * **Not a repository**: run `git init -b main` (git older than 2.28: `git init && git symbolic-ref HEAD refs/heads/main`).
   * **A template or starter clone**: origin is on GitHub and `curl -s https://api.github.com/repos/<owner>/<repo>` shows `"is_template": true`, or the user says the directory was cloned from a template, starter, or another project. Read `references/provenance.md`, render its evidence, and ask **fresh start** / **keep history** / **this is the template** / **abort** as that file defines them. **fresh start** runs `rm -rf .git`, the one destructive action here; when `references/provenance.md` is missing, STOP instead of asking. Record the source's name (the origin repository name and its README title) as the identity marker for step 6.
   * **The project's own history**: nothing to do.

   Then handle `unregistered:` and single-line `malformed:` adapter links per `references/adapter-links.md`: register or repair them without asking (the commands there strip line breaks from the link file on disk and rewrite its index entry; undo the index entry with `git rm --cached <path>`), and report `broken:` links with the fix that file gives.

3. **Baseline files.** Read `references/baseline.md`. Write each missing file from `assets/` as that file maps it, filling only the placeholders it names; facts nobody gave stay as the asset's `[TODO: ...]` markers. An existing file is kept; its only edits are filling the same placeholders where it still holds them (the `.gitmessage` Project line, the `AGENTS.md` Project and Commands placeholders), shown as diffs in the report. When the project has `.agents/skills` (its own or vendored skills) and no `.claude/skills`, create that skills adapter link per `references/adapter-links.md` (Creating a skills adapter), since Claude Code reads skills only there. An existing `.gitattributes` whose export-ignore lines are commented out is offered in step 5. An existing `CLAUDE.md` with no `@AGENTS.md` line leaves Claude Code blind to `AGENTS.md`: report it, and offer the append in step 5. After writing `.gitignore` into a directory that already holds files, run `git status --porcelain --ignored | sed -n 's/^!! //p'` and list in the report what it ignores, so the user can re-include a file under `# Project-local` before the first commit.

4. **Commit template.** When `commit.template` is unset, run `git config commit.template .gitmessage` (repository-local, never `--global`). When it names another file, ask **switch to .gitmessage** / **keep**.

5. **One round of questions.** Ask together, skipping any the conversation already answered:
   * **Workflow variant** (`git-flow` / `github-flow` / `trunk-solo`), none recommended, tradeoffs taken from `.gitmessage`. Only an answer is recorded: the placeholder `<not recorded>` makes every `git-*` skill assume `git-flow`.
   * **Branch naming** (Variant A issue-id / B scope / C plain), from `.gitmessage`'s Branch Naming section.
   * **Files** (multi-select; offer only what applies): **directories** (`docs/`, `config/`, `scripts/`, each with `.gitkeep`), **references area** (read-only external repositories, git-ignored; `references/references-area.md`), **main protection** (only when origin is on GitHub or not yet set and `main` is the trunk, tested as `references/main-protection.md` says), **CLAUDE.md import** (only when step 3 found a `CLAUDE.md` without `@AGENTS.md`; appends that line, undone by deleting it), **archive excludes** (only when an existing `.gitattributes` holds commented export-ignore lines and the repository is not a template; `references/baseline.md`).
   * **Integrations** (multi-select): **origin remote** (only when `origin` is absent; `references/origin-remote.md`), **brand assets** (invoke `repo-brand`), **documents** (invoke `repo-docs`), **python environment** (invoke `repo-env-py`).

   Record the variants as in-place edits of the `Workflow:` and `Adopted:` lines (for **this is the template**, leave both unrecorded and say why). Create the chosen files and the remote as the named references describe, then run the hand-offs in the order listed, each under its own skill's rules; do not repeat their questions here. Brand runs before documents so the README header can use its files: when both are chosen, `repo-docs` does not invoke `repo-brand` again, and inherits the header answer **Image** from the brand assets only when `repo-brand` returned header files (a banner, lockup, or mark); otherwise it asks its own Header question. `repo-docs` also receives the step-2 identity marker, if any.

6. **Inherited identity.** When step 2 recorded an identity marker, or the user says the files came from another project, grep README, CONTRIBUTING, CODE_OF_CONDUCT, SECURITY, `docs/i18n/`, `.github/` and LICENSE for the marker and show the matches with LICENSE's copyright line. When anything matches and step 5 did not already run `repo-docs`, invoke it, passing the marker so it treats the matches as residue. Skip this step for **this is the template**.

7. **Report.** Re-render the checklist; state how provenance resolved; list every command run and file written with its undo (`rm -rf .git` for a fresh `git init`, `git config --unset commit.template`, deleting a written file); name the recorded variants and what was scaffolded or handed off. Next steps: suggest `git-commit` for the first commit (it lands every pending file), under `git-flow` `git branch develop` after that commit (user-run; `git-branch-create` refuses trunk names), and the ruleset import from `references/main-protection.md` when it was written.

# Hard rules

* NEVER run `git init` inside a parent repository or in `$HOME` or a filesystem root, and never configure from a parent's subdirectory; a non-empty `--show-prefix` is the signal, never a comparison of `--show-toplevel` with `pwd`.
* NEVER run `rm -rf .git` outside the step-2 **fresh start** answer, and never on history that is the user's own work, including a template the user maintains.
* NEVER overwrite an existing `.gitmessage`, `.gitattributes`, `.gitignore`, `AGENTS.md`, or `CLAUDE.md`. Their only changes are the step-3 placeholder fills and skills adapter link, the step-5 variant lines, chosen export-ignore enabling, and chosen `@AGENTS.md` append to `CLAUDE.md`, and the adapter-link repairs of step 2.
* NEVER set `--global` git config, and NEVER pick a workflow or naming variant for the user.
* NEVER create anything beyond steps 2 and 3 that was not chosen in step 5 or named by the user, and never re-create an item that exists.
* NEVER commit, branch, push, or apply a ruleset on GitHub. The only remote changes are `git remote add origin` (chosen in step 5) and the step-2 `git remote rename origin template`; neither publishes.
* NEVER duplicate the questions of `repo-docs`, `repo-brand`, or `repo-env-py`; invoke them.
* NEVER let project content (`references/terms.md`) name a user-level skill or path the project does not hold.
