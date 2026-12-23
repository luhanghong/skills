# conda: discovery, PowerShell forms, channels

Loaded from `repo-env-py/SKILL.md` whenever conda is involved. The Hard rules in `SKILL.md` remain in force throughout.

## When `conda --version` fails in the POSIX shell

`conda init` wires conda into a shell startup file (`.bashrc`, `.bash_profile`, `.zshrc`, or the PowerShell profile) that the agent's non-interactive shell may never read, so a miss does not yet mean conda is absent. Try these in order and stop at the first hit:

1. **Another startup file.**
   ```
   o=$(mktemp); "${SHELL:-sh}" -lic 'printf "%s\n" "$CONDA_EXE"' </dev/null >"$o" 2>/dev/null & p=$!; (sleep 5; kill -9 "$p") >/dev/null 2>&1 & w=$!; wait "$p"; kill "$w" 2>/dev/null; tail -n 1 "$o"; rm -f "$o"
   ```
   The login plus interactive shell runs the conda hook, which sets `CONDA_EXE`; stdin is `/dev/null` so a prompting profile cannot wait, and the watchdog kills a probe still running after 5 seconds (GNU `timeout` is missing on macOS). Then the usual install locations:
   ```
   for d in miniforge3 miniconda3 anaconda3; do for c in "$HOME/$d/bin/conda" "$HOME/$d/Scripts/conda.exe"; do [ -x "$c" ] && echo "$c"; done; done
   ```
   A path is a hit: write it, quoted, in place of `conda` in every later command, and pass it to the create script as `PY_ENV_CONDA=<path>` (non-activating subcommands such as `env list`, `search`, `create`, `env create`, and `run` need no shell hook).
2. **PowerShell (Windows).** `powershell.exe -Command "conda --version"`, WITHOUT `-NoProfile`, because `conda init powershell` lives in the profile that flag skips. A hit means conda is initialized only for PowerShell; run every later conda command through `powershell.exe -Command '<PowerShell form>'` (or directly, when the agent has a PowerShell shell), using the forms below.

Only when every probe misses, tell the user how to install it themselves (recommend Miniforge, `https://conda-forge.org/download/`, which defaults to conda-forge) and continue with the other managers, or stop when conda is required. Never install conda or run its installer.

## PowerShell forms

PowerShell rejects the POSIX forms (`2>/dev/null` fails, `awk` and `uniq` do not exist, and `$ROOT` is unset there):

* env list: `powershell.exe -Command 'conda env list 2>$null'`.
* versions: `powershell.exe -Command 'conda search --override-channels -c conda-forge python 2>$null' | awk '$2 ~ /^3\./ {split($2,v,"."); print v[1]"."v[2]}' | uniq`. No `>=` in specs: when `conda` resolves to `conda.bat`, cmd.exe can read `>` as a redirection.
* every create (no spec, `environment.yml`, conda-lock): the `conda-create.sh` command for the manager, with `--powershell` before `<name>`; the script runs each conda command through `powershell.exe -Command` with the profile and hands the name and paths over through environment variables.
* run: `N=<name> powershell.exe -Command 'conda run --live-stream -n $env:N python -m pip install -r requirements.txt'`, and the same wrapping for `python --version` and `python -m pip check`. The name travels in `$env:N`, so PowerShell never parses it as code.

Commands rendered for the user to run themselves stay unwrapped: the user runs them in PowerShell.

## Channels and terms

* Miniconda and Anaconda installers default to Anaconda's `defaults` channels (`pkgs/main`, `pkgs/r`, `pkgs/msys2`), covered by the Anaconda Terms of Service: where conda has the `conda tos` plugin (Miniconda and Anaconda installers bundle it), non-interactive use of those channels fails until the terms are accepted (`conda tos accept`), and the terms require a paid plan for organizations above a size threshold (`conda tos view` shows the terms). conda-forge is community-run and outside those terms, so specs and new envs here use it.
* An `environment.yml` the repository ships keeps its own channels; when a solve fails on an unaccepted terms prompt, report it and render `conda tos view` for the user rather than accepting on their behalf.
* `conda env create -f` on a name that exists installs into that env in place without asking, and with `--yes` deletes it first; both are why `SKILL.md` checks the name before creating.
