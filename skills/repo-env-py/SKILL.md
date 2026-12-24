---
name: repo-env-py
description: >-
  Creates or adopts a Python environment for the current repo the way the repo declares it: a project .venv (uv or venv), a conda env with or without environment.yml, or the project's own tool (uv, poetry, pdm, pixi, pipenv), and installs only the declared dependencies. Use for "set up a python env", "install the requirements", "create a conda env for this repo", or "this project needs python".
compatibility: Needs whichever of conda, uv, a project tool, or a matching Python the chosen path uses, and network access to the package indexes (PyPI, conda-forge).
---

# Set up a Python environment

Follow the repository rather than a house style, and add nothing to it. A new environment with the declared dependencies is what was asked for and is easy to remove, so create it without asking once nothing below is open.

## What the repository declares

Take the first that applies; the README's own steps, such as a framework install before `pip install -e .`, still count.

1. A tool's lock file or environment section: uv, poetry, pdm, pixi, pipenv, conda-lock. `[tool.pdm.build]`, `[tool.hatch]`, or a `build-backend` alone only describe packaging.
2. `environment.yml`: conda.
3. `pyproject.toml` with `[project]`, or `setup.py`: an editable install.
4. `requirements.txt`.
5. The README's install commands. `conda create` there means a conda env, even without a spec file.

An exact Python pin is used as it is (`.python-version`, `environment.yml`, the README). For a range or no pin, choose the newest minor that has been out for about six months, because compiled packages often lack wheels for the latest one.

## Ask first

In one round, only for what is open:

* **Manager**, when nothing points to one: a project `.venv`, or a conda env named `<repo>_env_py3XX`. Recommend conda only when a dependency needs it.
* **An environment already exists** (`.venv`, the conda name, or one the tool keeps elsewhere): reuse it or use another name. Until the user chooses, do not install into it, and never replace or remove it.
* **Extras, dependency groups, or a CUDA build** that the README and the tool's configuration leave open. They cost gigabytes and decide whether the GPU works, so do not guess.
* **The lock file is missing**: may the tool write one, or is a plain `.venv` better?
* **No suitable Python**: a uv-managed download, or conda.

If the user cannot answer, stop. Do not install conda, uv, or another tool, run `conda init`, or edit shell profiles; name what is missing instead.

## Things that bite

* `conda create --yes` deletes an existing env of the same name, and `conda env create` installs into it. Check `conda env list` first, ignoring case.
* poetry, pdm, and pipenv install into whatever env is active, and `uv sync` into the one `UV_PROJECT_ENVIRONMENT` names, removing packages the lock does not list. Unset that variable, `VIRTUAL_ENV`, `CONDA_PREFIX`, and `CONDA_DEFAULT_ENV`, and force an in-project env (`POETRY_VIRTUALENVS_IN_PROJECT=true`; `PDM_IGNORE_ACTIVE_VENV=1`; `PIPENV_IGNORE_VIRTUALENVS=1` with `PIPENV_VENV_IN_PROJECT=1`).
* Install from the lock without rewriting it: `uv sync --locked`, `poetry install`, `pdm install --check`, `pipenv install --deploy`, `pixi install --locked`.
* uv downloads a Python by itself unless given `--no-python-downloads`.
* New conda envs use `--override-channels -c conda-forge`. Anaconda's `defaults` channels need accepted terms, and a paid plan in larger organizations. A repository's own channels win; leave accepting terms to the user.
* The `pytorch` conda channel stops at PyTorch 2.5.
* `conda` may be missing only from this shell, because `conda init` wrote to another profile. Look for `~/miniforge3`, `~/miniconda3`, `~/anaconda3`, and, on Windows, try PowerShell with its profile.
* On Windows, `python` may be the Microsoft Store stub, so check that it runs.
* Activation does not carry over between commands. Use `conda run -n <name>`, `uv pip install --python .venv`, or the env's own interpreter.

## Verify and report

The env's Python has the planned version, and `python -m pip check` (or `uv pip check --python .venv`) passes. If git does not ignore the `.venv`, write `*` to `.venv/.gitignore`. When a step fails, show the output and leave the env for a retry.

Report the env, its Python, what was installed from which file, and how to activate, update, and remove it. If one of the variables above was set, say that you bypassed it and unset it in the update command too, since the user's own shell would still sync the other env. Offer to write a spec (`environment.yml` or `.python-version`) only when the repository declares nothing; suggest `git-commit` if one was written.
