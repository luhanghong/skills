---
name: repo-env-py
description: >-
  Creates or adopts a Python environment for the current repo the way the repo declares it: a project .venv (uv or venv), a conda env with or without environment.yml, or the project's own tool (uv, poetry, pdm, pixi, pipenv), and installs only the declared dependencies. Use for "set up a python env", "install the requirements", "create a conda env for this repo", or "this project needs python".
compatibility: Needs a POSIX shell (Git Bash on Windows) plus whichever of conda, uv, a project tool, or a matching Python the chosen path uses, and network access to the package indexes (PyPI, conda-forge).
---

# Goal

Give the current repository a working environment built from what the repository already declares, with the Python version it asks for, created where its manager expects it (`.venv/` at the root, or a named conda env), and verified; nothing is added to the repository unless the user asks for a spec.

# When NOT to use

* The project does not need Python: say so and stop.
* Extra packages for an env that already exists: render the install command for the user and stop. Installing the repository's own declared dependencies into the env this run creates is in scope.
* A Docker or dev-container setup, or a cluster module system: out of scope; render the README's own commands.

# Procedure

Terms such as choice question, independent reads, invoke, and suggest follow `references/terms.md`; in a non-interactive session every gate ends this skill.

Run every command in a POSIX shell. Paths mean the repository toplevel: each command that touches a file recomputes `ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"`. Read `references/detect.md` at steps 1 and 2, `references/commands.md` at steps 1 to 7, and, whenever conda is involved, `references/conda.md` beside it (its PowerShell forms replace the POSIX ones when conda answers only in PowerShell). Read `references/rationale.md` when the user asks why.

**Questions.** This skill follows the ask policy in `references/terms.md`. Creating a new env and installing the repository's declared dependencies into it are requested by "set up the env" and undone by removing the env, so they run and the report shows the commands and the undo. The only questions are the step-2 plan question, asked only for what the repository and the request leave open (the manager, the Python version, a choice among CUDA variants or optional dependency sets, a missing lock file), and a name that collides with an existing env. When agent-initiated, ask once with the whole plan.

1. **Probe, read-only.** Run the probe in `references/detect.md` (declarations, pins, README install lines) and these independent reads: `conda --version`, `uv --version`, and the base-interpreter check in `references/commands.md` (which also catches the Windows Store `python` stub); `conda env list` when conda answered; and, when the repository's own tool is installed, `sh "<skill-dir>/scripts/project-tool.sh" probe <tool>`, whose `exists:` lines are existing envs. When conda is not found, follow the discovery chain in `references/conda.md` before concluding it is absent. Report what the repository declares and which tools exist.

2. **Plan.** Derive each part as `references/detect.md` orders it, then ask once for whatever is still open:
   * **Source**: the repository's own tool (a lock file or an environment section, as `references/detect.md` qualifies `[tool.*]`) wins, then `environment.yml`, then `pyproject.toml` (editable install), then `requirements*.txt`, then the README's install commands. Install exactly what the source declares: optional extras, dependency groups, and extra requirements files only when the user or the README names them. A project tool installs only from its lock file; when the lock is missing, the plan asks **let the tool write the lock** (a new repository file) / **`.venv` with an editable install** (when `pyproject.toml` has `[project]` or a build backend) / **abort**.
   * **Manager**: the declared tool; `environment.yml` means conda; README commands that run `conda create` mean conda without a spec. With no signal, ask **conda env** (named `<repo>_env_py3XX`) / **project .venv** (uv when installed, else `venv`) / **reuse an existing env**; recommend conda when the README or a dependency needs conda-only packages, `.venv` otherwise.
   * **Python version**: an exact pin (`.python-version`, `python=3.X` in `environment.yml`, a README pin) is used as is; a range (`requires-python`) or no pin gets the probe in `references/commands.md` and the newest mature minor inside the range (released about six months ago, with wide package support), never the newest available by default. Never hardcode a version in this skill.
   * **Spec**: none by default; an existing declaration already records the env. Offer **environment.yml** (conda) or **`.python-version`** (`.venv`) only when the repository declares nothing or the user asks.
   * **Interpreter**: a `.venv` needs a base Python of the planned version (step-1 check). When none exists, the plan offers **let uv download a managed Python 3.X** (kept in uv's own directory; removed with `uv python uninstall 3.X`) or **conda env instead**; never download one unasked.
   * **Name** (conda): `<repo>_env_py3XX` with `/`, space, `:`, `#` replaced by `-`; for an `environment.yml`, its `name:` unless the user gives another. When the name, `.venv`, or a step-1 `exists:` env exists, ask **reuse it** / **another name** (conda only) / **abort**; never remove or overwrite it.
   * **Reuse** (an existing env the user picks or names): nothing is created or installed; skip to step 5 for `--version` only, and render the step-4 install commands for the user to run.

3. **Create the env** with the command `references/commands.md` gives for the manager (when conda answers only in PowerShell, the form in `references/conda.md`), and render it first. When either script exits 3 (an env exists) or `project-tool.sh` exits 4 (no lock file), stop and return to the step-2 question; add `--lock` only when the user chose it there. When `conda-create.sh` exits 4 (the env list failed), stop and report. A project tool that is not installed is not installed by this skill: render its install pointer and stop. Downloads can take minutes: use a long timeout, or run in the background and report when done.

4. **Install the dependencies** into that env without activating it (`conda run`, `uv pip --python`, or the env's own `python -m pip`), following the CUDA rule in `references/commands.md`. On failure, show the output verbatim and stop; the env stays, and the report gives the retry command.

5. **Verify.** The env's `python --version` prints the planned version; after pip installs, `python -m pip check` exits 0. Never run either against a reused env this run did not change, beyond `--version`. A `.venv` whose files git does not ignore (`git check-ignore -q .venv/pyvenv.cfg` fails) gets `printf '*\n' > .venv/.gitignore`, which is what `venv` on Python 3.13+ and `uv venv` write themselves.

6. **Spec (only when chosen).** Write it as `references/commands.md` shows, rendering it first; edit an existing file in place and show the diff; never rewrite an existing `requirements.txt`.

7. **Report.** The env (name or path), its Python version, what was installed from which file, the activation commands for the user's shells, how to update it, how to remove it (`conda env remove -n <name>`, or `rm -rf .venv`), and, when a spec was written, suggest `git-commit`.

# Hard rules

* NEVER install conda, uv, Python, or a project tool, and NEVER run `conda init` or edit shell profiles. The one exception is a uv-managed Python the user chose in the step-2 plan; every other uv command runs with `--no-python-downloads`.
* NEVER remove, rename, or install into an existing env; probe for and install with every project tool only through `scripts/project-tool.sh`, which ignores active envs and stops on an existing one. NEVER pass `--yes` to `conda env create` (it deletes an existing prefix) or to `conda create` outside `scripts/conda-create.sh`; create every conda env through that script, which creates only after the env list succeeded without the name.
* NEVER install packages the repository or the user did not declare, and NEVER pick a CUDA build, an extra, or a dependency group the user or the README did not name.
* NEVER hardcode a Python version, and NEVER pick one when the repository pins it.
* NEVER write a spec or any repository file except the chosen step-6 spec, a lock file the user chose in the step-2 plan, and the step-5 `.venv/.gitignore` (the env itself, including pdm's `.pdm-python` pointer, is not a repository file); NEVER rewrite an existing `requirements.txt` or lock file.
* NEVER continue past a failed create, install, or verify; show the output verbatim.
* NEVER commit; suggest `git-commit`.
