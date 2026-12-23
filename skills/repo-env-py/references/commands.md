# Commands per manager

## Contents

* Base interpreters (step 1)
* Python versions available (step 2)
* Create (step 3)
* Install (step 4)
* Verify (step 5)
* Specs (step 6)
* Activate, update, remove (step 7)

Loaded from `repo-env-py/SKILL.md` at steps 1 to 7. Every command runs from the repository toplevel in a POSIX shell. The Hard rules in `SKILL.md` remain in force throughout.

## Base interpreters (step 1)

```
sh <<'EOF'
for p in python3 python; do
  command -v "$p" >/dev/null 2>&1 || continue
  v=$("$p" -c 'import sys; print(sys.version.split()[0], sys.executable)' 2>/dev/null) \
    && echo "$p: $v" || echo "$p: not runnable (on Windows usually the Microsoft Store alias stub)"
done
command -v py >/dev/null 2>&1 && { py list 2>/dev/null || py -0p 2>/dev/null; }
command -v uv >/dev/null 2>&1 && uv python list --only-installed 2>/dev/null
true
EOF
```

On Windows, `%LOCALAPPDATA%\Microsoft\WindowsApps\python.exe` may be an alias that only offers the Microsoft Store: with arguments it prints "Python was not found" and exits 9009 (Git Bash shows 49). Treat it as no Python, and never run it without arguments, which opens the Store. `py list` belongs to the Python Install Manager; `py -0p` is the older launcher form.

## Python versions available (step 2)

* conda: `conda search --override-channels -c conda-forge python 2>/dev/null | awk '$2 ~ /^3\./ {split($2,v,"."); print v[1]"."v[2]}' | uniq` (ascending, each minor once, from the channel the create uses).
* uv: `uv python list 2>/dev/null | grep -oE 'cpython-3\.[0-9]+' | sort -u -t. -k2,2n` (installed and downloadable).
* venv: only the interpreters the step-1 check found.

## Create (step 3)

| Manager | Command |
|---|---|
| uv `.venv` | `uv venv --no-python-downloads --python 3.X .venv`; drop `--no-python-downloads` only when the plan chose a uv-managed Python |
| venv `.venv` | `<interpreter> -m venv .venv`, where the interpreter is a matching `python3.X`, `py -V:3.X` (older launcher: `py -3.X`), or `"$(uv python find 3.X)"` |
| conda, no spec | `sh "<skill-dir>/scripts/conda-create.sh" <name> python 3.X` |
| conda, `environment.yml` | `sh "<skill-dir>/scripts/conda-create.sh" <name> spec "$ROOT/environment.yml"`, where `<name>` is the spec's `name:` unless step 2 chose another |
| conda-lock | `sh "<skill-dir>/scripts/conda-create.sh" <name> lock "$ROOT/conda-lock.yml"` |
| uv, poetry, pdm, pipenv, pixi | `sh "<skill-dir>/scripts/project-tool.sh" install <tool>`; add `--lock` only when the plan chose to let the tool write its missing lock file, and `-- <args>` for named extras or groups (uv: `--extra <x>`, `--group <g>`) and uv's `--python 3.X` |

* Every conda create goes through `conda-create.sh`: it runs `conda env list` first, stops with exit 4 when that fails and with exit 3 and an `exists:` line when the name is listed (compared without case, as env directories on Windows and macOS are), and only then creates. On an existing name, `conda create --yes` would delete that env, and `conda env create` would install into it. The `python` form passes `--yes`, which only skips the "Proceed" prompt for the new env; the `spec` form always passes `-n`, so the checked name is the created one. Exit 1 is conda's own failure, shown above it; 2 is a usage error. Exit 3 means stop and ask; exit 4 means stop and report. When step 1 found conda only at a path, run the script with `PY_ENV_CONDA=<path>` before `sh`; when conda answers only in PowerShell, add `--powershell` before `<name>`.
* No spec: `--override-channels -c conda-forge` keeps the env off the Anaconda `defaults` channels, whose terms of service must be accepted before non-interactive use and require a paid plan for larger organizations. A README that names channels wins over this default.
* A `.venv` that already exists is never recreated or installed into; step 2 asks first. Depending on its version, `uv venv` replaces an existing `.venv` or refuses without `--clear`, and the project tools reuse it.

The project-tool script runs the tool with `VIRTUAL_ENV`, `CONDA_PREFIX`, `CONDA_DEFAULT_ENV`, and `UV_PROJECT_ENVIRONMENT` unset, forces the env into the project (`.venv`, or `.pixi/` for pixi), and turns Python downloads off; without that, poetry, pdm, and pipenv install into an active env, and poetry reuses a cached one.

* `probe <tool>` (step 1) prints an `exists:` line for each env the tool already has for this project (an in-project env, poetry's cached env, pdm's venvs and `.pdm-python`, pipenv's `WORKON_HOME` env) and exits 3; 0 means none.
* `install <tool>` probes again and exits 3 on any hit. It installs only from the lock file (`uv sync --locked`, `poetry install`, `pdm install --check`, `pipenv install --deploy`, `pixi install --locked`), which refuse a lock that no longer matches the project instead of rewriting it; a missing lock exits 4 unless `--lock` was given. Exit 1 is the tool's own failure, shown above it; 2 is a usage error or a missing tool.
* A uv-managed Python the plan chose is installed first, with `uv python install 3.X`. pdm records the interpreter in `.pdm-python` at the root.

## Install (step 4)

| Env | Requirements file | The package itself | Extras or groups |
|---|---|---|---|
| uv `.venv` | `uv pip install --python .venv -r requirements.txt` | `uv pip install --python .venv -e .` | `-e ".[dev]"`; `--group dev` |
| venv `.venv` | `<py> -m pip install -r requirements.txt` | `<py> -m pip install -e .` | `-e ".[dev]"`; `--group dev` (pip 25.1 or later) |
| conda | `conda run --live-stream -n <name> python -m pip install -r requirements.txt` | same with `-e .` | same |

`<py>` is `.venv/bin/python`, or `.venv/Scripts/python.exe` on Windows. A `uv venv` holds no pip, so use `uv pip` there. Follow README steps in their order (for example a framework install before `pip install -e .`), replacing only the activation step with the env-targeted form above.

**CUDA rule.** When the README gives one PyTorch (or other CUDA package) command with an index such as `--index-url https://download.pytorch.org/whl/cu1XX`, run it as written, targeted at the env, before the other installs. When it offers several CUDA builds or says to pick one at pytorch.org, ask which (offer CPU and the listed builds; the machine's `nvidia-smi` output informs the recommendation). The `pytorch` conda channel has no builds after PyTorch 2.5, so a README step using `-c pytorch` fails for later versions: run it as written and report a failure verbatim rather than substituting another source.

## Verify (step 5)

* `.venv`: `<py> --version`, then `<py> -m pip check` after pip installs (`uv pip check --python .venv` for a uv env).
* conda: `conda run -n <name> python --version` and `conda run -n <name> python -m pip check`.
* project tools: `<py> --version` on the `.venv` the script created (uv, poetry, pdm, pipenv), which neither re-locks nor follows an active env; pixi: `pixi run --locked python --version`.

## Specs (step 6)

`.python-version` for a `.venv`: `uv python pin 3.X`, or `printf '3.X\n' > .python-version` without uv.

`environment.yml` for a conda env, conda-only variant:

```yaml
name: <env-name>
channels:
  - conda-forge
dependencies:
  - python=3.X
```

pip variant, when the repository installs with `requirements.txt`:

```yaml
name: <env-name>
channels:
  - conda-forge
dependencies:
  - python=3.X
  - pip
  - pip:
      - -r requirements.txt
```

Conda runs pip from the spec's directory, so the `-r` reference resolves wherever the caller stands, and `pip install -r requirements.txt` keeps working for venv users, CI, and Dockerfiles. Conda-only packages go under `dependencies:`, everything else stays in `requirements.txt`; a package project lists `-e .` in `requirements.txt` when the user asks.

## Activate, update, remove (step 7)

| Env | Activate | Update | Remove |
|---|---|---|---|
| conda | `conda activate <name>` | re-run the step-4 install, or `conda env update -f environment.yml` | `conda env remove -n <name>` |
| `.venv` | bash or zsh: `source .venv/bin/activate`; Git Bash: `source .venv/Scripts/activate`; PowerShell: `.venv\Scripts\Activate.ps1` (may need `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`); cmd: `.venv\Scripts\activate.bat` | re-run the step-4 install | `rm -rf .venv` |
| project tool | the `.venv` forms above (uv, poetry, pdm, pipenv); `pixi shell` | the tool's own install (`uv sync`, `poetry install`, `pdm install`, `pipenv sync`, `pixi install`) | `rm -rf .venv` (uv, poetry, pipenv; pdm also `.pdm-python`), `rm -rf .pixi` |
