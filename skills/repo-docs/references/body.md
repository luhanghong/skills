# README body and scenarios

Loaded from `repo-docs/SKILL.md` at steps 3 and 6. `assets/readme.md` is the full skeleton in this order; drop what the scenario omits and every optional section with nothing real to say.

## Scenarios

Pick the one that fits from the evidence (manifests, a paper link, weights, a hosted URL, visibility, the license) and name it in the plan; the user may change it.

| Key | Scenario | Evidence |
|---|---|---|
| `lib` | Library, CLI, or developer tool | a package manifest, a published package, a CLI entry point |
| `app` | Application or hosted service | a Dockerfile or deploy config, a web front end, a service URL |
| `research` | Research code for a paper | a paper or arXiv link, training and evaluation scripts, checkpoints |
| `artifact` | Model, dataset, or asset repository | weights or data (often on the Hugging Face Hub), a model or data card |
| `internal` | Internal or proprietary repository | a proprietary LICENSE, a private repository, an organization-only audience |
| `small` | Personal or small project, config, or template repository | few files, no release process |

## Sections

R required, O optional (include when there is real content), - omitted.

| # | Section | lib | app | research | artifact | internal | small |
|---|---|---|---|---|---|---|---|
| 1 | Header (`references/header.md`) | R | R | R | R | R | R |
| 2 | Intro (no heading, so it must come right after the header): two to four sentences, what it is, for whom, why | R | R | R | R | R | R |
| 3 | Demo, screenshot, or method figure, with `alt` text (no heading, so it stays above the first `##`) | O | R | R | O | O | O |
| 4 | News: dated bullets, newest first, five at most, older ones in `<details>` | O | O | R | O | - | - |
| 5 | Highlights: three to five bullets, a bold phrase and one clause each | R | R | O | O | O | O |
| 6 | Quick Start: prerequisites as a `> [!NOTE]`, numbered steps with copyable commands, alternatives in `<details>` | R | R | R | R | R | R |
| 7 | Usage: the smallest useful example, or a link to the docs | R | O | R | R | O | O |
| 8 | Data Preparation | - | - | R | O | - | - |
| 9 | Training and Evaluation | - | - | R | O | - | - |
| 10 | Model Zoo or Results: a table with metrics and download links | - | - | O | R | - | - |
| 11 | Configuration | O | R | O | - | O | - |
| 12 | Deployment | - | R | - | - | O | - |
| 13 | Project Structure: one table of the top-level entries a user touches | O | O | O | O | R | O |
| 14 | Roadmap | O | O | O | - | - | - |
| 15 | FAQ or Troubleshooting | O | O | O | O | O | - |
| 16 | Documentation: a short table of where to read next | R | R | O | O | R | O |
| 17 | Contributing: one or two lines linking the guide at its actual location | R | R | R | O | R | O |
| 18 | Community and Support: channels, `SUPPORT.md`, Discussions | O | O | O | - | O | - |
| 19 | Citation: a BibTeX block, plus `CITATION.cff` when written | - | - | R | R | - | - |
| 20 | Acknowledgements: code, data, and funding this builds on | O | O | R | R | O | O |
| 21 | Legal: License, Code of Conduct, Security, Terms, in that order, for what exists | R | R | R | R | R | R |
| 22 | Contributors (`https://contrib.rocks/image?repo=<owner>/<repo>`, public only) | O | O | - | - | - | - |
| 23 | Star History (public GitHub only) | R | R | O | O | - | O |

Every `##` heading starts with one emoji (written as a shortcode in templates, converted when written). The README ends with Documentation, Contributing, Community, Citation, Acknowledgements, Legal, Contributors, Star History, in that order, for those present.

## Section notes

* **News**: `- **YYYY-MM-DD**: <what changed>, with a link.` Remove the section when the project stops announcing.
* **Quick Start**: commands come from `AGENTS.md` (Commands), the manifests, or the conversation; never invented. Research code lists the environment command the repository really uses (see `repo-env-py`), the checkpoint download, and one inference command.
* **Results**: copy numbers from the paper or the user, with the table's source named; never compute or round them.
* **Citation**: the paper's BibTeX as given by the user or the venue. A `research` or `artifact` repository may also get `CITATION.cff` (`references/community.md`), which adds GitHub's **Cite this repository** button.
* **Legal**: License (name and link), Code of Conduct, Security (`SECURITY.md`), Terms (`TERMS.md`, hosted services only; otherwise keep the bullet in an HTML comment), then any trademark or brand-use note (link `assets/brand/README.md` when it has terms). A model or dataset names its license separately from the code's.
* **Internal**: no Star History, Contributors, or public badges; Contributing addresses members ("Members follow the Contributing guide"), and Legal states the proprietary terms.
* **Star History**: star-history.com's own snippet (carrying a `sealed_token`) is preferred when the user supplies it; otherwise:

```html
<a href="https://www.star-history.com/#<owner>/<repo>&Date">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=<owner>/<repo>&type=Date&theme=dark">
    <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/svg?repos=<owner>/<repo>&type=Date">
    <img alt="Star History Chart" src="https://api.star-history.com/svg?repos=<owner>/<repo>&type=Date" width="600">
  </picture>
</a>
```

## Writing rules

* One screen before the first command. Tools and libraries stay around 150 to 400 lines and move depth to docs; research READMEs run longer because training and evaluation belong there.
* Tables for listings, bullets for choices, numbered steps for procedures; lists nest one level at most.
* State a fact once; keep normative rules in their own files (`.gitmessage`, `CONTRIBUTING.md`) and link them.
* GitHub alerts (`> [!NOTE]`, `> [!TIP]`, `> [!IMPORTANT]`, `> [!WARNING]`, `> [!CAUTION]`) for the one or two things a reader must not miss; `<details>` for long optional material.
* Code and paths in code spans or fenced blocks with a language tag.
* Emoji only in headings, highlight bullets, a table's first column, and the switcher.
* A table of contents only past about 400 lines; GitHub's outline button already lists the headings.
* Relative links for repository files, so forks and translations keep working.
