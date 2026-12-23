# Baseline files

Loaded from `repo-init/SKILL.md` at step 3, and at step 5 when **archive excludes** is chosen. The Hard rules in `SKILL.md` remain in force throughout.

## Map

| Asset (`<skill-dir>/assets/`) | Written as | Placeholders filled |
|---|---|---|
| `gitmessage` | `.gitmessage` | `Project: <Project Name>` with the project name |
| `gitattributes` | `.gitattributes` | none |
| `gitignore` | `.gitignore` | none; the user adds rules under `# Project-local` |
| `agents-md.md` | `AGENTS.md` | `[TODO: project name and one-line description]` and `[TODO: build, test, and run commands, once established]`, each only from facts the conversation or the manifests establish |
| (inline) | `CLAUDE.md` | the single line `@AGENTS.md` |

The assets carry no leading dot and `AGENTS.md` is stored as `agents-md.md` so that, inside the skill set, they neither act as git files nor load as agent instructions. Copy each with `cp "<skill-dir>/assets/<asset>" <target>`, then fill placeholders as in-place edits. The project name is the repository directory name unless the user gave another.

`.gitmessage` keeps `Workflow: <not recorded>` and `Adopted: <not recorded>` until step 5 records answers. `CLAUDE.md` exists because Claude Code reads `CLAUDE.md`, not `AGENTS.md`; the import line is the whole file, so the instructions never exist twice. Another tool that does not read `AGENTS.md` gets the same kind of one-line adapter only when the user asks for it.

## What each file holds

* `.gitmessage`: the commit message format (Conventional Commits types plus `merge`, `deps`, `config`, `env`, `ui`, `security`), the three workflow variants, branch types and naming variants, protected branches, tags, and pull request linkage. The `git-*` skills read it as normative.
* `.gitattributes`: LF normalization with CRLF kept for Windows scripts (`text=auto`, so UTF-16 files stay binary), git's built-in diff drivers per language, binary markers for common binary formats, the `skills symlink=dir` line for adapter links, and `export-ignore` for dev and agent metadata (`.github/assets/`, which holds README images, stays in), so release archives and forge downloads carry only the project.
* `.gitignore`: operating system, editor, secrets, logs, and the build output of the mainstream languages and tools (Python, C and C++, Node, JVM, Go, Rust, .NET, Ruby, PHP, LaTeX, containers and infrastructure, ROS), ending with a `# Project-local` section. It leaves out rules that catch files projects commit on purpose (`bin/`, Go `vendor/`, `*.test`) and re-includes the Gradle and Maven wrapper jars.
* `AGENTS.md`: Project, Commands, Conventions, and Layout sections, short enough to read in one screen.

## Enabling export-ignore in an existing file

A `.gitattributes` copied from an older template may hold its `export-ignore` lines commented out. When `git check-attr export-ignore -- .gitmessage` does not print `set` and `grep -nE '^# [^ ]+ +export-ignore$' .gitattributes` lists lines, render them and run:

```
sed -E 's/^# ([^ ]+ +export-ignore)$/\1/' .gitattributes > .gitattributes.tmp && mv .gitattributes.tmp .gitattributes
```

Then confirm that `git check-attr export-ignore -- .gitmessage` prints `set`. The pattern matches only a comment line holding one path followed by `export-ignore`, never prose; writing to a temporary file behaves the same under GNU and BSD `sed`. Undo: `git checkout -- .gitattributes` when the file is tracked.
