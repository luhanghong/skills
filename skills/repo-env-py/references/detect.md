# Detecting how the repository declares its environment

Loaded from `repo-env-py/SKILL.md` at steps 1 and 2. The Hard rules in `SKILL.md` remain in force throughout.

## Probe

Run as written, under `sh`, so a glob that matches nothing is safe in zsh too:

```
sh <<'EOF'
ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; cd "$ROOT" || exit 1
echo "== repo: $(basename "$ROOT")"
echo "== declarations"
for f in uv.lock poetry.lock pdm.lock pixi.toml pixi.lock Pipfile Pipfile.lock conda-lock.yml \
         environment.yml environment.yaml pyproject.toml setup.py setup.cfg requirements*.txt \
         requirements .python-version runtime.txt tox.ini noxfile.py .venv; do
  [ -e "$f" ] && echo "$f"
done
if [ -f pyproject.toml ]; then
  echo "== pyproject"
  grep -nE '^\[(project|project\.optional-dependencies|dependency-groups|build-system|tool\.(uv|poetry|pdm|hatch|pixi)[^]]*)\]|requires-python|build-backend|^(dev-dependencies|scripts) *=' pyproject.toml
fi
for f in environment.yml environment.yaml; do [ -f "$f" ] && { echo "== $f"; grep -nE '^name:|python[=<>]|^ *- pip:|-r ' "$f"; }; done
[ -f .python-version ] && echo "== .python-version: $(head -n 1 .python-version)"
echo "== README install lines"
for f in README.md README.rst README.txt docs/install*.md docs/installation*.md; do
  [ -f "$f" ] && grep -niE 'conda (create|activate|env create|install)|mamba |python3? -m venv|virtualenv|pip3? install|uv (sync|venv|pip|run)|poetry install|pixi install|--(extra-)?index-url|python[ =]?3\.[0-9]+|cuda|cu1[0-9]+' "$f" | head -n 30 | sed "s|^|$f:|"
done
true
EOF
```

## Source priority

Take the first that applies; later ones become inputs of the first (for example a README step that installs PyTorch before `pip install -e .`).

| Signal | Source | Owning tool |
|---|---|---|
| `uv.lock` or `[tool.uv]` | pyproject plus lock | uv |
| `poetry.lock` or `[tool.poetry]` | pyproject plus lock | poetry |
| `pdm.lock`, or pdm dev-dependencies or scripts (`[tool.pdm.dev-dependencies]`, `[tool.pdm.scripts]`, or those keys under `[tool.pdm]`) | pyproject plus lock | pdm |
| `pixi.toml`, `pixi.lock`, or `[tool.pixi]` | pixi manifest | pixi |
| `Pipfile`, `Pipfile.lock` | Pipfile | pipenv |
| `conda-lock.yml` | conda lock | conda-lock |
| `environment.yml` / `.yaml` | conda spec, possibly with a `pip:` block | conda |
| `pyproject.toml` with `[project]`, or `setup.py` / `setup.cfg` | the package itself, installed editable (`-e .`) | pip in any env |
| `requirements.txt` (or `requirements/` with one obvious base file) | pip requirements | pip in any env |
| README install commands only | the commands as written | as written |
| nothing | a bare interpreter | any |

`[tool.hatch]` alone defines hatch's own environments, and `[tool.pdm.build]`, `[tool.pdm.version]`, or a `build-backend` of `pdm.backend` configure only the package build; treat such a project as a plain `[project]` package unless the user asks for hatch or pdm. `tox.ini` and `noxfile.py` build test environments of their own and are not the development env. When the README's commands and the files disagree, follow the files and point out the difference in the report.

Optional sets are opt-in: extras (`.[dev]`), dependency groups (`[dependency-groups]`, PEP 735), and secondary files such as `requirements-dev.txt` or `requirements/test.txt` are installed only when the user or the README names them for setup. Offer them in the step-2 question when the request suggests development work.

## Python version signals

In order of authority: `.python-version` (read by uv and pyenv), `python=3.X` in `environment.yml`, an exact version in the README's create command (`conda create -n x python=3.10`), then `requires-python` (a range), then `python_requires` in `setup.py` / `setup.cfg`. A runtime pin in `runtime.txt` is a deployment hint, not a development pin. Report conflicts between them.

## Manager signals

* A lock file or a `[tool.*]` section that configures the tool's environment names the tool, as the Source priority table qualifies it; build settings alone do not.
* `environment.yml`, or README commands with `conda create`, `conda activate`, or `mamba`: conda. Many research repositories create a conda env and install with pip, with no spec file; follow that literally.
* README commands with `python -m venv`, `virtualenv`, or `uv venv`: a `.venv`.
* Conda-only needs: packages without wheels for the platform (for example a CUDA toolkit installed through conda, GDAL stacks, ROS through RoboStack): conda, or pixi when the project uses it.
* Nothing: ask (SKILL.md step 2).
