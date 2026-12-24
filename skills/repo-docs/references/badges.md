# Badges

Show a badge only when its service exists for this project; a package of the same name on a registry may be someone else's. One that will soon apply, such as CI before the first workflow, waits in an HTML comment.

**Fetch every dynamic badge before writing it.** shields.io answers 200 for a broken one and writes the error into the image. Drop or hold back a badge when this prints anything:

```sh
b=$(curl -fsSL "<url>") || echo "FETCH FAILED"; printf '%s' "$b" | grep -oiE 'not found|invalid|inaccessible|missing|unknown|retired|no releases'
```

shields.io cannot see a private or not yet pushed repository, so use static badges there and hold back the rest, Star History included. GitHub's own workflow badge shows for members of a private one.

## Row

License, version, platform, build, quality, docs, research links, activity, downloads, community. About eight, in one style (`flat`, the default; stars, forks, and watchers need `?style=flat` to match). One per line: `<a href="<link>"><img alt="<label>" src="<url>"></a>`.

| Scenario | Shown | Held back |
|---|---|---|
| `lib` | license, package version, language or platform, CI, coverage, docs | release, downloads |
| `app` | license, release, CI, docs or demo, Docker | coverage, chat |
| `research` | paper or venue, project page, Hugging Face, Colab, license, framework | DOI, stars |
| `artifact` | Hugging Face, license, DOI, paper | downloads |
| `internal` | static license, platform, GitHub's CI badge | |
| `small` | license, last commit | CI |

Public GitHub repositories add last commit and stars if there is room.

## Forms that are easy to get wrong

`$S` is `https://img.shields.io`.

* **Static**: `$S/badge/<label>-<message>-<color>`, with `-` written `--`, `_` as `__`, space as `%20`, `/` as `%2F`, `+` as `%2B`. Logos: `?logo=<Simple Icons slug>&logoColor=white`. An unknown slug is ignored without an error; `slack`, `vscode`, `windows`, and `openai` have none.
* **License**: `$S/github/license/<o>/<r>` for one license that GitHub detects. Static for several licenses, private repositories, and GNU `-only` or `-or-later`, which the dynamic badge cannot show: `$S/badge/license-GPL--3.0--or--later-blue`. Proprietary: `$S/badge/license-Proprietary-red`.
* **CI**: prefer GitHub's `https://github.com/<o>/<r>/actions/workflows/<file>/badge.svg?branch=<b>`.
* **Release**: `$S/github/v/release/<o>/<r>`, or `v/tag` when there are tags but no releases.
* **Coverage**: `$S/codecov/c/github/<o>/<r>`, `$S/coverallsCoverage/github/<o>/<r>`.
* **VS Code extension**: `$S/open-vsx/v/<namespace>/<extension>`; the Marketplace badges are retired.
* **Ruff, uv**: `$S/endpoint?url=https://raw.githubusercontent.com/astral-sh/ruff/main/assets/badge/v2.json`, and `.../uv/main/assets/badge/v0.json`.
* **Hugging Face**: `https://huggingface.co/datasets/huggingface/badges/resolve/main/<name>-md.svg`, with `model-on-hf`, `dataset-on-hf`, `open-in-hf-spaces`, or `paper-page`. Papers with Code redirects there.
* **arXiv**: `$S/badge/arXiv-<id>-b31b1b?logo=arxiv&logoColor=white`. **DOI**: `https://zenodo.org/badge/DOI/<doi>.svg`. **Colab**: `https://colab.research.google.com/assets/colab-badge.svg`.
* **Discord**: `$S/discord/<server-id>`; the server's widget must be on.
* **X, YouTube, Slack**: static only; their counters are gone.
* **AGENTS.md**: `$S/badge/AGENTS.md-ready-24292f`, linked to the file. **Agent Skills**: `$S/badge/Agent%20Skills-open%20format-8250df`, linked to `https://agentskills.io`.
* **Status of a prototype**: `https://www.repostatus.org/badges/latest/<state>.svg`.

Do not suggest visitor counters: they log every reader on a third-party server.
