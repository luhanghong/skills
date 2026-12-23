#!/bin/sh
# Probe for, or create, a project tool's env without touching an existing
# one. repo-env-py runs it at step 1 (probe) and step 3 (install):
#
#   sh "<skill-dir>/scripts/project-tool.sh" probe <tool>
#   sh "<skill-dir>/scripts/project-tool.sh" install <tool> [--lock] [-- <tool args>]
#
# <tool> is uv, poetry, pdm, pipenv, or pixi. The script works in the
# repository toplevel (or the current directory outside git).
#
# Every tool runs with VIRTUAL_ENV, CONDA_PREFIX, CONDA_DEFAULT_ENV, and
# UV_PROJECT_ENVIRONMENT unset and with settings that force a new env inside
# the project (.venv, or .pixi for pixi), so an active or cached env is
# never picked up, and with Python downloads off (uv, pdm).
#
# probe prints `exists: <path>` for each env the tool already has for this
# project: an in-project .venv or .pixi, poetry's cached env, pdm's
# associated venvs and its .pdm-python pointer, pipenv's WORKON_HOME env.
#
# install probes first and stops on any hit. It then installs from the
# tool's lock file only, with the flag that refuses a lock that no longer
# matches the project instead of rewriting it. Without the lock file it
# stops, unless --lock is given (the user chose to let the tool write the
# lock); then the tool's plain install writes it. <tool args> (extras,
# groups, `--python 3.X` for uv) are passed to the install command.
#
# Exit status:
#   0  probe: no env exists; install: the env was created and installed
#   1  install: the tool failed (its output is above)
#   2  usage error, or the tool is not installed
#   3  an env already exists (the `exists:` lines); nothing was installed
#   4  install: the lock file is missing and --lock was not given

set -eu

usage() {
  echo "usage: project-tool.sh probe <tool> | install <tool> [--lock] [-- <tool args>]" >&2
  echo "       <tool>: uv, poetry, pdm, pipenv, pixi" >&2
  exit 2
}

[ "$#" -ge 2 ] || usage
mode=$1 tool=$2
shift 2
case "$mode" in probe | install) ;; *) usage ;; esac
case "$tool" in
  uv) lock=uv.lock ;;
  poetry) lock=poetry.lock ;;
  pdm) lock=pdm.lock ;;
  pipenv) lock=Pipfile.lock ;;
  pixi) lock=pixi.lock ;;
  *) usage ;;
esac
write_lock=no
if [ "$mode" = install ]; then
  if [ "$#" -gt 0 ] && [ "$1" = --lock ]; then write_lock=yes; shift; fi
  if [ "$#" -gt 0 ]; then
    [ "$1" = -- ] || usage
    shift
  fi
elif [ "$#" -gt 0 ]; then
  usage
fi

command -v "$tool" >/dev/null 2>&1 || { echo "project-tool.sh: $tool is not installed" >&2; exit 2; }
root=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
cd "$root" || exit 2

unset VIRTUAL_ENV CONDA_PREFIX CONDA_DEFAULT_ENV UV_PROJECT_ENVIRONMENT
export POETRY_VIRTUALENVS_CREATE=true POETRY_VIRTUALENVS_IN_PROJECT=true
export PDM_USE_VENV=true PDM_VENV_IN_PROJECT=true PDM_IGNORE_ACTIVE_VENV=1 PDM_PYTHON_AUTO_INSTALL=false
export PIPENV_IGNORE_VIRTUALENVS=1 PIPENV_DONT_USE_PYENV=1 PIPENV_DONT_USE_ASDF=1
export UV_PYTHON_DOWNLOADS=never

# Print `exists: <path>` per env found; return 3 when any.
probe() {
  found=
  [ -e .venv ] && { echo "exists: $root/.venv"; found=1; }
  case "$tool" in
    poetry)
      p=$(poetry env info -p 2>/dev/null </dev/null || true)
      [ -n "$p" ] && { echo "exists: $p"; found=1; } ;;
    pdm)
      [ -f .pdm-python ] && { echo "exists: .pdm-python -> $(head -n 1 .pdm-python)"; found=1; }
      ps=$(pdm venv list 2>/dev/null </dev/null | sed -n 's/^[-*]  [^:]*: //p')
      if [ -n "$ps" ]; then printf '%s\n' "$ps" | sed 's/^/exists: /'; found=1; fi ;;
    pipenv)
      # Without PIPENV_VENV_IN_PROJECT, so an env under WORKON_HOME shows.
      p=$(pipenv --venv 2>/dev/null </dev/null || true)
      [ -n "$p" ] && { echo "exists: $p"; found=1; } ;;
    pixi)
      [ -e .pixi/envs ] && { echo "exists: $root/.pixi/envs"; found=1; } ;;
  esac
  [ -z "$found" ] || return 3
}

if [ "$mode" = probe ]; then
  probe || exit 3
  exit 0
fi

if [ ! -f "$lock" ] && [ "$write_lock" = no ]; then
  echo "project-tool.sh: $lock is missing; installing would write it" >&2
  exit 4
fi
probe || { echo "project-tool.sh: an env already exists; nothing was installed" >&2; exit 3; }
export PIPENV_VENV_IN_PROJECT=1

status=0
if [ -f "$lock" ]; then
  case "$tool" in
    uv) uv sync --locked --no-python-downloads "$@" </dev/null || status=$? ;;
    poetry) poetry install "$@" </dev/null || status=$? ;;
    pdm) pdm install --check "$@" </dev/null || status=$? ;;
    pipenv) pipenv install --deploy "$@" </dev/null || status=$? ;;
    pixi) pixi install --locked "$@" </dev/null || status=$? ;;
  esac
else
  case "$tool" in
    uv) uv sync --no-python-downloads "$@" </dev/null || status=$? ;;
    poetry) poetry install "$@" </dev/null || status=$? ;;
    pdm) pdm install "$@" </dev/null || status=$? ;;
    pipenv) pipenv install "$@" </dev/null || status=$? ;;
    pixi) pixi install "$@" </dev/null || status=$? ;;
  esac
fi
[ "$status" -eq 0 ] || { echo "project-tool.sh: $tool failed with status $status" >&2; exit 1; }
