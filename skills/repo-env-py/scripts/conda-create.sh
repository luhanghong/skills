#!/bin/sh
# Create a named conda env only when the name is free. repo-env-py runs it
# at step 3 for every conda create:
#
#   sh "<skill-dir>/scripts/conda-create.sh" [--powershell] <name> python <3.X>
#   sh "<skill-dir>/scripts/conda-create.sh" [--powershell] <name> spec <environment.yml>
#   sh "<skill-dir>/scripts/conda-create.sh" [--powershell] <name> lock <conda-lock.yml>
#
# python runs `conda create -n <name> --override-channels -c conda-forge
# python=<3.X> --yes`; spec runs `conda env create -f <file> -n <name>`
# (pass the spec's own `name:` as <name> unless the user chose another);
# lock runs `conda-lock install -n <name> <file>`. On an existing name,
# `conda create --yes` deletes that env and `conda env create` installs into
# it, so the script first runs `conda env list` and stops when that fails
# or already lists <name> (compared without case, as env directories on
# Windows and macOS are).
#
# --powershell runs every conda command through `powershell.exe -Command`,
# with the profile, for a conda initialized only for PowerShell; each
# command ends with a `$?` check, since `exit $LASTEXITCODE` alone exits 0
# when conda is not found there. Values
# reach PowerShell through environment variables, never through its
# command text. Without it, conda is "$PY_ENV_CONDA" when set (a path found by
# the discovery chain), else `conda` on PATH.
#
# Exit status:
#   0  the env was created
#   1  the create command failed (its output is above)
#   2  usage error
#   3  an env with that name exists (`exists: <name>`); nothing was created
#   4  `conda env list` failed; nothing was created

set -eu

usage() {
  echo "usage: conda-create.sh [--powershell] <name> python|spec|lock <version-or-file>" >&2
  exit 2
}

ps=no
if [ "${1:-}" = --powershell ]; then ps=yes; shift; fi
[ "$#" -eq 3 ] || usage
name=$1 kind=$2 arg=$3
[ -n "$name" ] && [ -n "$arg" ] || usage
case "$kind" in python | spec | lock) ;; *) usage ;; esac
if [ "$kind" != python ] && [ ! -f "$arg" ]; then
  echo "conda-create.sh: no such file: $arg" >&2
  exit 2
fi
conda=${PY_ENV_CONDA:-conda}

if [ "$ps" = yes ]; then
  list=$(powershell.exe -Command 'conda env list; if (-not $?) { exit 1 }; exit $LASTEXITCODE' </dev/null) || list_failed=1
else
  list=$("$conda" env list </dev/null) || list_failed=1
fi
if [ -n "${list_failed:-}" ]; then
  echo "conda-create.sh: conda env list failed; nothing was created" >&2
  exit 4
fi
if printf '%s\n' "$list" | tr -d '\r' | awk '!/^#/ {print $1}' | grep -qixF -- "$name"; then
  echo "exists: $name"
  exit 3
fi

status=0
if [ "$ps" = yes ]; then
  [ "$kind" = python ] || arg=$(cygpath -m "$arg" 2>/dev/null || printf '%s' "$arg")
  case "$kind" in
    python) N=$name V=$arg powershell.exe -Command 'conda create -n $env:N --override-channels -c conda-forge python=$env:V --yes; if (-not $?) { exit 1 }; exit $LASTEXITCODE' </dev/null || status=$? ;;
    spec) N=$name F=$arg powershell.exe -Command 'conda env create -f $env:F -n $env:N; if (-not $?) { exit 1 }; exit $LASTEXITCODE' </dev/null || status=$? ;;
    lock) N=$name F=$arg powershell.exe -Command 'conda-lock install -n $env:N $env:F; if (-not $?) { exit 1 }; exit $LASTEXITCODE' </dev/null || status=$? ;;
  esac
else
  case "$kind" in
    python) "$conda" create -n "$name" --override-channels -c conda-forge "python=$arg" --yes </dev/null || status=$? ;;
    spec) "$conda" env create -f "$arg" -n "$name" </dev/null || status=$? ;;
    lock) conda-lock install -n "$name" "$arg" </dev/null || status=$? ;;
  esac
fi
[ "$status" -eq 0 ] || { echo "conda-create.sh: the create failed with status $status" >&2; exit 1; }
