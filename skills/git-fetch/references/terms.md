<!-- Generated from shared/terms.md by scripts/sync-shared.sh. Edit the source, then re-run the script. -->

# Terms shared by every skill in this set

Every SKILL.md in this set names capabilities, never a specific tool's feature
or tool names. Each agent tool maps these terms to its own features. The
skills need git 2.22 or later (they use `git branch --show-current`) and a
POSIX shell.

- **gate**: a step whose action waits on the user: a choice question used
  as a gate, a confirmation, or an explicit in-turn opt-in. Each skill states
  in its own SKILL.md the conditions under which a gate fires; outside them
  the step runs without asking.
- **ask policy**: a skill that cites this policy asks only when (1) the action is irreversible or
  heavy to undo, as the skill lists; (2) what the skill found departs from
  the request (an overwrite, deletion, or protected target the user did not
  name); (3) the input is genuinely ambiguous and no safe default exists;
  or (4) the skill is agent-initiated. Everything else runs, and the report
  shows what ran, the exact commands, any drafted text, and how to undo it.
  When several questions remain, ask them together in one round. A
  skill's own SKILL.md gates always win over this summary.
- **requested**: the user's message in the current turn asks for the
  action and names its target (a branch, path, tag, version, or repo). A
  target the skill filled in by default, such as the current branch for a
  bare "push", is not named. A skill invoked by another skill inherits the
  caller's request and does not re-ask what the caller already settled.
- **agent-initiated**: the agent started the skill without a user request
  for that action (for example as a follow-up it chose itself). Ask once
  before the first change, with the whole plan in that one question; every
  other gate still applies.
- **choice question**: 2 to 4 options, mutually exclusive unless the
  question is multi-select, each with its tradeoff; the user may always
  answer in their own words. Use the tool's structured question interface
  when it has one, otherwise numbered options in plain text, then wait. A
  choice question used as a gate blocks the gated action until the user
  answers.
- **explicit in-turn opt-in**: a reply in the current turn that names the
  protected action and its target, either typed or by choosing an option
  whose label states that action and target (for example `yes, merge
  directly into main`). A generic yes, or approval from an earlier turn, is
  not an opt-in. The user's request that started the skill counts as one
  only where that skill's SKILL.md says so for that action.
- **non-interactive session**: when the session cannot put a question to
  the user and receive the answer (batch, CI, or cloud runs), every gate
  ends the skill: stop, report the pending question and the current state,
  and take no gated action. Steps that need no question still run. Never pick an option on the user's behalf; an
  explicit in-turn opt-in can only come from the user.
- **POSIX shell**: run commands in a POSIX shell (Git Bash on Windows);
  snippets use POSIX redirections and heredocs. When the agent's default
  shell is not POSIX (for example PowerShell on Windows), run each snippet
  through bash. From Windows PowerShell 5.1, pass the snippet verbatim in a
  single-quoted here-string on stdin:

  ```powershell
  try { $bash = (Resolve-Path -ErrorAction Stop (Join-Path (git --exec-path) '../../../bin/bash.exe')).Path } catch { throw "Git Bash not found: $_" }
  $OutputEncoding = [Console]::InputEncoding = [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding $false
  @'
  <snippet, unchanged>
  '@ | & $bash -c "tr -d '\r' | bash /dev/fd/3 3<&0 </dev/null"
  ```

  The first line finds Git Bash next to git (a bare `bash` may be WSL's)
  and throws, ending the command, when git or Git Bash is missing, so a
  stale `$LASTEXITCODE` is never read as the snippet's status; report that
  and stop. The single-quoted here-string keeps quotes, `$`, and quoted
  heredocs literal; stdin avoids the 5.1 bug that drops double quotes from
  native arguments such as `bash -c '<snippet>'`. The encoding line stops
  5.1 from prepending a byte order mark and makes non-ASCII output decode
  as UTF-8; these settings persist for the rest of that PowerShell session.
  `tr` drops the carriage returns PowerShell adds. The inner bash reads the
  script from descriptor 3 and gives its commands an empty stdin, so a
  command that reads stdin cannot swallow the rest of the snippet (with
  `bash -s`, later lines would silently never run and the status would
  still be 0). The closing `'@` must start its line, so a snippet cannot
  contain a line that starts with `'@`. `$LASTEXITCODE` holds the snippet's
  exit status.
- **placeholder**: a `<name>` in a command template stands for exactly one
  shell word. Substitute it as a single-quoted word, writing each `'` in
  the value as `'\''`. Inside a template's double quotes, close them,
  insert the single-quoted word, and reopen: `"refs/heads/<b>"` with `b`
  = `x$(y)` becomes `"refs/heads/"'x$(y)'`. Never paste a value from the
  user, a remote, or a listing into a command unquoted: git allows `$`,
  backticks, `;`, and `'` in ref names.
- **independent reads**: commands that do not depend on each other; run
  them concurrently when the agent can, otherwise one after another in any
  order.
- **in-place edit** / **write the file**: change part of a file while
  preserving the rest, versus create or replace a whole file.
- **the agent**: whichever tool is executing the skill.
- **project content**: whatever a skill leaves in a project: files it
  writes or edits, commit, merge, and tag messages, branch names, and pull
  request text. It names only what the project itself holds, so it reads
  the same on a machine without this skill set: a skill only when the
  project tracks it, and the agent home (`~/.agents`) or another
  user-level path only when the project's own files are about it. A skill never copies a user-level skill or
  instruction into a project unasked. Reports and suggestions to the user
  are not project content.
- **skill directory** (`<skill-dir>`): the absolute path of the directory
  holding the running skill's SKILL.md. Paths such as `references/x.md` or
  `scripts/x.sh` in a skill resolve against it, and `../<skill>/...`
  reaches a sibling skill of the same set. When the tool does not show it,
  look for `<name>/SKILL.md` in the tool's skills locations: the project's
  `.agents/skills` or `.<tool>/skills` first, then the user-level
  `~/.agents/skills` or `~/.<tool>/skills`. Quote it in commands, since it
  may contain spaces.
- **invoke `<skill>`**: the agent runs that skill now, under that skill's
  own gates, however the tool triggers skills.
- **suggest `<skill>`**: name that skill to the user as a next step without
  running it.
