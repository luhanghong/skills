# Badge catalog

## Contents

- Rules
- License
- Version and release
- Platform and language (static)
- Build
- Quality and security
- Docs
- Research and notebooks
- Activity
- Downloads
- Community and funding
- Meta
- Defaults by scenario

Loaded from `repo-docs/SKILL.md` at step 5. Every URL form below was fetched and its rendered text checked when this catalog was written; services change, so the fetch rule below still applies to each. `$S` stands for `https://img.shields.io`. Fill `<o>` (owner), `<r>` (repository), `<b>` (default branch), `<wf>` (a file name under `.github/workflows/`), `<pkg>`, and ids from the probe or the user; never guess them.

## Rules

* **Evidence first.** Show a badge only when its service exists for this project. A badge that fits the project's near future (CI before the first workflow, Release before the first release) goes in the reserved HTML comment; anything else is left out.
* **Shields errors look like success.** shields.io answers HTTP 200 for a broken badge, with text such as `repo not found`, `no releases or repo not found`, `missing`, `unknown`, or `retired badge`, and silently ignores an unknown `style` or `logo`. Before writing a dynamic badge, fetch it:

  ```sh
  b=$(curl -fsSL <url>) || echo "FETCH FAILED"; printf '%s' "$b" | grep -oiE 'not found|invalid|inaccessible|missing|unknown|retired|no releases'
  ```

  `FETCH FAILED` (an HTTP error such as a wrong workflow name, or no network) or any match means reserve the badge or drop it.
* **Private repositories.** Every shields `github/*` route renders `repo not found` for a private repository, and GitHub's native workflow badge is not visible outside it. Use static badges, or reserve the dynamic ones with a note until the repository is public.
* **Order in the row:** License, version and release, platform, build, quality and security, docs, research links, activity, downloads, community, funding, meta. About eight visible; research code may show more when the links row is written as badges.
* **Style:** shields' default `flat` (what most surveyed projects use). `flat-square`, `plastic`, and `for-the-badge` exist; use one style per row. `github/stars`, `forks`, and `watchers` default to the `social` style, so add `?style=flat` to match the row.
* **Markup:** one per line inside the header's badge `<p>`: `<a href="<link>"><img alt="<label>" src="<url>"></a>`; the alt text is the badge label.
* **Static badges:** `$S/badge/<label>-<message>-<color>`. In label and message write `-` as `--`, `_` as `__`, a space as `%20` (or a single `_`), `/` as `%2F`, `+` as `%2B`, `%` as `%25`. An empty label (`badge/-<message>-<color>`) gives a message-only badge. Colors: hex without `#`, or names (`blue`, `brightgreen`, `orange`, `red`, `lightgrey`). `?logo=<slug>&logoColor=white` takes a Simple Icons slug; verified slugs include `python`, `cplusplus`, `nvidia`, `pytorch`, `ros`, `ubuntu`, `linux`, `apple`, `docker`, `rust`, `npm`, `cmake`, `github`, `gitlab`, `githubsponsors`, `huggingface`, `arxiv`, `googlecolab`, `kaggle`, `zenodo`, `doi`, `discord`, `x`, `mastodon`, `bluesky`, `reddit`, `youtube`, `matrix`, `readthedocs`, `pre-commit`, `ruff`, `uv`, `prettier`, `conventionalcommits`, `semantic-release`, `renovate`, `dependabot`, `kofi`, `buymeacoffee`, `liberapay`, `opencollective`. Slugs that render no logo: `slack`, `visualstudiocode`, `vscode`, `devcontainers`, `windows`, `openai`.

## License

| Badge | Image | Link | Show when |
|---|---|---|---|
| License | `$S/github/license/<o>/<r>` | `LICENSE` | public GitHub repository with one detected license |
| License (static) | `$S/badge/license-<SPDX id, escaped>-blue`, for example `license-Apache--2.0-blue`, `license-MIT%20OR%20Apache--2.0-blue` | `LICENSE` | private repository, another forge, a GNU `-only` or `-or-later` choice, or several licenses |
| License (proprietary) | `$S/badge/license-Proprietary-red` | `LICENSE` | all rights reserved |

## Version and release

| Badge | Image | Link | Show when |
|---|---|---|---|
| Release | `$S/github/v/release/<o>/<r>` (pre-releases: `?include_prereleases`) | `.../releases` | a GitHub release exists |
| Tag | `$S/github/v/tag/<o>/<r>` | `.../tags` | `v*` tags but no releases |
| Release date | `$S/github/release-date/<o>/<r>` | `.../releases` | a release exists and recency matters |
| PyPI | `$S/pypi/v/<pkg>` | `https://pypi.org/project/<pkg>/` | the user confirms it is published |
| Python versions | `$S/pypi/pyversions/<pkg>` | PyPI page | PyPI badge shown and the package has Python classifiers |
| conda-forge | `$S/conda/vn/conda-forge/<pkg>` | `https://anaconda.org/conda-forge/<pkg>` | a conda-forge feedstock exists |
| npm | `$S/npm/v/<pkg>` | `https://www.npmjs.com/package/<pkg>` | published |
| crates.io | `$S/crates/v/<pkg>` | `https://crates.io/crates/<pkg>` | published |
| Maven Central | `$S/maven-central/v/<group>/<artifact>` | `https://central.sonatype.com/artifact/<group>/<artifact>` | published |
| NuGet, Packagist, RubyGems, Hex, pub.dev | `$S/nuget/v/<pkg>`, `packagist/v/<vendor>/<pkg>`, `gem/v/<pkg>`, `hexpm/v/<pkg>`, `pub/v/<pkg>` | the registry page | published |
| Docker Hub | `$S/docker/v/<user>/<image>?sort=semver` | `https://hub.docker.com/r/<user>/<image>` | a published image |
| Homebrew | `$S/homebrew/v/<formula>` (casks: `homebrew/cask/v/<cask>`) | `https://formulae.brew.sh/formula/<formula>` | in Homebrew core |
| Open VSX | `$S/open-vsx/v/<namespace>/<extension>` | `https://open-vsx.org/extension/<namespace>/<extension>` | an editor extension (shields.io retired the VS Marketplace badges) |
| Go reference | `https://pkg.go.dev/badge/<module>.svg` | `https://pkg.go.dev/<module>` | `go.mod` with a public module path (the image is fixed; check the link) |
| Go version | `$S/github/go-mod/go-version/<o>/<r>` | `go.mod` | public Go module |
| JSR | `https://jsr.io/badges/@<scope>/<pkg>` | `https://jsr.io/@<scope>/<pkg>` | published |
| Artifact Hub | `$S/endpoint?url=https://artifacthub.io/badge/repository/<repo>` | `https://artifacthub.io/packages/search?repo=<repo>` | a Helm chart or similar |

## Platform and language (static)

`$S/badge/<label>-<message>-<color>?logo=<slug>&logoColor=white`, shown when a manifest, the README, or `AGENTS.md` states the requirement. Examples: `python-3.10%2B-3776AB?logo=python`, `C%2B%2B-17-00599C?logo=cplusplus`, `CUDA-12.4-76B900?logo=nvidia`, `PyTorch-2.5-EE4C2C?logo=pytorch`, `ROS-Noetic-22314E?logo=ros`, `Ubuntu-22.04-E95420?logo=ubuntu`, `platform-linux%20%7C%20macOS-lightgrey`. `$S/node/v/<pkg>` reads the `engines` field of a published npm package.

## Build

| Badge | Image | Link | Show when |
|---|---|---|---|
| GitHub Actions (native) | `https://github.com/<o>/<r>/actions/workflows/<wf>/badge.svg` (`?branch=<b>`, `?event=push`) | `https://github.com/<o>/<r>/actions/workflows/<wf>` | a workflow that builds or tests; the preferred form, served by GitHub itself |
| GitHub Actions (shields) | `$S/github/actions/workflow/status/<o>/<r>/<wf>?branch=<b>` | same | public repository wanting a shields style |
| GitLab pipeline | `https://gitlab.com/<namespace>/<project>/badges/<b>/pipeline.svg` or `$S/gitlab/pipeline-status/<namespace>%2F<project>?branch=<b>` | pipelines page | `.gitlab-ci.yml` on GitLab (encode every `/` of a subgroup path) |
| CircleCI | `$S/circleci/build/github/<o>/<r>/<b>` | the project page | `.circleci/config.yml` |
| Azure Pipelines | `$S/azure-devops/build/<org>/<project-id>/<definition-id>` | the pipeline page | `azure-pipelines.yml` |

## Quality and security

| Badge | Image | Link | Show when |
|---|---|---|---|
| Codecov | `$S/codecov/c/github/<o>/<r>` | `https://app.codecov.io/gh/<o>/<r>` | a Codecov upload step or `codecov.yml` |
| Coveralls | `$S/coverallsCoverage/github/<o>/<r>` | `https://coveralls.io/github/<o>/<r>` | a Coveralls upload step |
| SonarCloud | `$S/sonar/quality_gate/<project-key>?server=https%3A%2F%2Fsonarcloud.io` | `https://sonarcloud.io/summary/new_code?id=<project-key>` | a SonarCloud project |
| Codacy | `$S/codacy/grade/<project-id>` | `https://app.codacy.com/gh/<o>/<r>/dashboard` | a Codacy project |
| CodeFactor | `$S/codefactor/grade/github/<o>/<r>` | `https://www.codefactor.io/repository/github/<o>/<r>` | registered with CodeFactor |
| OpenSSF Scorecard | `https://api.scorecard.dev/projects/github.com/<o>/<r>/badge` | `https://scorecard.dev/viewer/?uri=github.com/<o>/<r>` | a Scorecard workflow |
| OpenSSF Best Practices | `https://www.bestpractices.dev/projects/<id>/badge` | `https://www.bestpractices.dev/projects/<id>` | the project has an id there |
| pre-commit.ci | `https://results.pre-commit.ci/badge/github/<o>/<r>/<b>.svg` | `https://results.pre-commit.ci/latest/github/<o>/<r>/<b>` | pre-commit.ci installed |
| pre-commit | `$S/badge/pre--commit-enabled-brightgreen?logo=pre-commit` | `https://pre-commit.com` | `.pre-commit-config.yaml` |
| Ruff | `$S/endpoint?url=https://raw.githubusercontent.com/astral-sh/ruff/main/assets/badge/v2.json` | `https://github.com/astral-sh/ruff` | Ruff configured |
| uv | `$S/endpoint?url=https://raw.githubusercontent.com/astral-sh/uv/main/assets/badge/v0.json` | `https://github.com/astral-sh/uv` | `uv.lock` |
| mypy | `https://www.mypy-lang.org/static/mypy_badge.svg` | `https://mypy-lang.org` | mypy in CI |
| Code style | `$S/badge/code%20style-black-000000`, `$S/badge/code%20style-prettier-ff69b4?logo=prettier` | the tool site | the formatter is enforced |
| Conventional Commits | `$S/badge/Conventional%20Commits-1.0.0-FE5196?logo=conventionalcommits` | `https://www.conventionalcommits.org` | commits follow it (`.gitmessage`) |
| semantic-release | `$S/badge/semantic--release-angular-e10079?logo=semantic-release` | `https://github.com/semantic-release/semantic-release` | releases are automated with it |
| Renovate, Dependabot | `$S/badge/renovate-enabled-1A1F6C?logo=renovate`, `$S/badge/dependabot-enabled-025E8C?logo=dependabot` | the tool site | configured |

## Docs

| Badge | Image | Link | Show when |
|---|---|---|---|
| Read the Docs | `$S/readthedocs/<project>` | `https://<project>.readthedocs.io` | `.readthedocs.yaml` |
| GitHub Pages | `$S/github/deployments/<o>/<r>/github-pages` | `https://<o>.github.io/<r>/` | Pages deploys from the repository |
| Docs (static) | `$S/badge/docs-online-blue` | the docs URL | a published docs site |

## Research and notebooks

| Badge | Image | Link | Show when |
|---|---|---|---|
| arXiv | `$S/badge/arXiv-<id>-b31b1b?logo=arxiv&logoColor=white` | `https://arxiv.org/abs/<id>` | the paper is on arXiv |
| Venue | `$S/badge/<VENUE>-<year>-4b44ce` | the proceedings page | the user names the venue |
| Project page | `$S/badge/Project-Page-blue` | the page URL | a project page exists |
| Zenodo DOI | `https://zenodo.org/badge/DOI/<doi>.svg` | `https://doi.org/<doi>` | an archived release with a DOI |
| Hugging Face (official) | `https://huggingface.co/datasets/huggingface/badges/resolve/main/<name>-<sm, md, lg, or xl>.svg` (`-dark` variants), `<name>` one of `model-on-hf`, `dataset-on-hf`, `open-in-hf-spaces`, `paper-page`, `deploy-on-spaces` | the model, dataset, Space, or paper page | the artifact is on the Hub |
| Hugging Face (static) | `$S/badge/Hugging%20Face-<label>-FFD21E?logo=huggingface&logoColor=black` | the Hub URL | a shields-style row is wanted |
| Hugging Face downloads | `$S/badge/dynamic/json?url=https%3A%2F%2Fhuggingface.co%2Fapi%2Fmodels%2F<id>&query=%24.downloads&label=downloads&logo=huggingface` | the model page | a public model (the count is raw) |
| Colab | `https://colab.research.google.com/assets/colab-badge.svg` | `https://colab.research.google.com/github/<o>/<r>/blob/<b>/<notebook>.ipynb` | a notebook that runs in Colab |
| Binder | `https://mybinder.org/badge_logo.svg` | `https://mybinder.org/v2/gh/<o>/<r>/HEAD` | the repository builds on Binder |
| Kaggle | `https://kaggle.com/static/images/open-in-kaggle.svg` | `https://kaggle.com/kernels/welcome?src=<notebook url>` | a notebook for Kaggle |
| Codespaces | `https://github.com/codespaces/badge.svg` | `https://codespaces.new/<o>/<r>` | `.devcontainer/` exists |
| Dev Containers | `$S/badge/Dev%20Containers-Open-2496ED?logo=docker` | `https://vscode.dev/redirect?url=vscode://ms-vscode-remote.remote-containers/cloneInVolume?url=https://github.com/<o>/<r>` | `.devcontainer/` exists |

Papers with Code redirects to Hugging Face Papers; use the `paper-page` badge instead.

## Activity

All `$S/github/<route>/<o>/<r>`, linked to the matching repository page, public repositories only: `last-commit` (commits), `commit-activity/m` (or `w`, `y`; pulse), `commits-since/<o>/<r>/latest` (note the order; compare page), `release-date`, `repo-size`, `languages/code-size`, `languages/top`, `languages/count`, `issues`, `issues-closed`, `issues-pr` (pulls), `contributors` (graphs/contributors), `discussions`. Stars, forks, watchers: `$S/github/stars/<o>/<r>?style=flat` (likewise `forks`, `watchers`). Default picks: Last commit and Stars; Contributors when more than one person commits; Issues when issues are the support channel.

## Downloads

`$S/pypi/dm/<pkg>`, `https://static.pepy.tech/badge/<pkg>` (append `/month` for monthly; link `https://pepy.tech/projects/<pkg>`), `$S/npm/dm/<pkg>`, `$S/crates/d/<pkg>`, `$S/docker/pulls/<user>/<image>`, `$S/github/downloads/<o>/<r>/total` (or `/latest/total`). Only next to the package badge, and only when the user wants it.

## Community and funding

| Badge | Image | Link |
|---|---|---|
| Discord | `$S/discord/<server-id>?logo=discord&logoColor=white&label=Discord` (the server widget must be enabled) | the invite URL |
| Matrix | `$S/matrix/<alias>:<server>` | `https://matrix.to/#/#<alias>:<server>` |
| Reddit | `$S/reddit/subreddit-subscribers/<sub>` | `https://www.reddit.com/r/<sub>/` |
| Mastodon | `$S/mastodon/follow/<numeric account id>?domain=<host>` | the profile |
| Bluesky | `$S/bluesky/followers/<handle>` | `https://bsky.app/profile/<handle>` |
| X | `$S/badge/follow-%40<user>-000000?logo=x` (the dynamic Twitter route shows no count) | `https://x.com/<user>` |
| Slack, YouTube | static: `$S/badge/Slack-join-4A154B`, `$S/badge/YouTube-channel-FF0000?logo=youtube` (shields.io retired the YouTube routes) | the invite or channel |
| GitHub Sponsors | `$S/github/sponsors/<user>` | `https://github.com/sponsors/<user>` |
| Open Collective | `$S/opencollective/all/<slug>` | `https://opencollective.com/<slug>` |
| Liberapay | `$S/liberapay/receives/<user>` | `https://liberapay.com/<user>` |
| Ko-fi, Buy Me a Coffee | `$S/badge/Ko--fi-support-FF5E5B?logo=kofi`, `$S/badge/Buy%20Me%20a%20Coffee-support-FFDD00?logo=buymeacoffee` | the profile |

Show community badges only for channels the user gives. A funding badge pairs with `.github/FUNDING.yml`, which drives GitHub's Sponsor button; suggest that file, but it is out of this skill's scope.

## Meta

| Badge | Image | Link | Show when |
|---|---|---|---|
| Project status | `https://www.repostatus.org/badges/latest/<state>.svg`, `<state>` one of `concept`, `wip`, `active`, `inactive`, `unsupported`, `suspended`, `abandoned`, `moved` | `https://www.repostatus.org/#<state>` | the user states the status; useful for research code and prototypes |
| Maintained | `$S/maintenance/yes/<year>` | | the user wants it |
| PRs welcome | `$S/badge/PRs-welcome-brightgreen` | `CONTRIBUTING.md` | contributions accepted |
| Awesome | `https://awesome.re/badge.svg` | `https://github.com/sindresorhus/awesome` | the repository is an awesome list |
| Use this template | `$S/badge/use%20this-template-2ea44f?logo=github` | `https://github.com/<o>/<r>/generate` | the repository is a GitHub template |
| AGENTS.md | `$S/badge/AGENTS.md-ready-24292f` | `https://agents.md` | `AGENTS.md` present |
| Agent Skills | `$S/badge/Agent%20Skills-open%20format-8250df` | `https://agentskills.io` | the repository ships `.agents/skills` |

Not offered: visitor counters (komarev.com, hits.sh). They log every viewer's request on a third-party service and are easy to inflate; add one only when the user insists, and say why it was not suggested.

## Defaults by scenario

| Scenario (`references/body.md`) | Visible | Reserved |
|---|---|---|
| `lib` | License, package version, Python or platform, CI, Coverage when present, Docs | Release, Downloads |
| `app` | License, Release, CI, Docs or the live demo, Docker when published | Coverage, Discord |
| `research` | arXiv or venue, Project page, Hugging Face, Colab when present, License, Python and framework | Zenodo DOI, Stars |
| `artifact` | Hugging Face (official), License, Zenodo DOI when present, arXiv | Downloads |
| `internal` | License (proprietary), platform badges, native Actions | none of the public routes |
| `small` | License, Last commit | CI |

On any public GitHub repository add Last commit and Stars when the row has room; with `AGENTS.md` add the AGENTS.md badge.
