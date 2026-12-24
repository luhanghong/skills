# README body

`assets/readme.md` is the full skeleton in this order. Drop what the scenario omits and any optional section with nothing real to say. In a required section, a fact you could not find becomes a `[TODO: ...]`; drop the section only when nothing stands behind it, such as Documentation in a project without docs.

## Scenarios

Pick the closest one and name it in the report.

| Key | Scenario | Evidence |
|---|---|---|
| `lib` | library, CLI, developer tool | a package manifest or CLI entry point |
| `app` | application or hosted service | a Dockerfile, a web front end, a service URL |
| `research` | code for a paper | a paper link, training scripts, checkpoints |
| `artifact` | model, dataset, assets | weights or data, a model card |
| `internal` | internal or proprietary | a proprietary license, a private repository |
| `small` | personal, config, template | few files, no release process |

## Sections

R required, O optional, - omitted.

| Section | lib | app | research | artifact | internal | small |
|---|---|---|---|---|---|---|
| Header (`references/header.md`) | R | R | R | R | R | R |
| Intro, no heading: what it is, for whom, why, in two to four sentences | R | R | R | R | R | R |
| Demo, screenshot, or method figure, no heading | O | R | R | O | O | O |
| News: dated, newest first, five at most | O | O | R | O | - | - |
| Highlights: three to five, a bold phrase and a clause | R | R | O | O | O | O |
| Quick Start: prerequisites as a note, numbered steps, alternatives in `<details>` | R | R | R | R | R | R |
| Usage: the smallest useful example, or a link | R | O | R | R | O | O |
| Data Preparation | - | - | R | O | - | - |
| Training and Evaluation | - | - | R | O | - | - |
| Model Zoo or Results | - | - | O | R | - | - |
| Configuration | O | R | O | - | O | - |
| Deployment | - | R | - | - | O | - |
| Project Structure: only entries a user touches | O | O | O | O | R | O |
| Roadmap | O | O | O | - | - | - |
| FAQ | O | O | O | O | O | - |
| Documentation: where to read next | R | R | O | O | R | O |
| Contributing: a line that links the guide | R | R | R | O | R | O |
| Community and Support | O | O | O | - | O | - |
| Citation | - | - | R | R | - | - |
| Acknowledgements | O | O | R | R | O | O |
| Legal: License, Code of Conduct, Security, Terms, for what exists | R | R | R | R | R | R |
| Contributors, public only | O | O | - | - | - | - |
| Star History, public GitHub only | R | R | O | O | - | O |

## Style

* One screen before the first command. Tools and libraries stay within about 400 lines and move depth to the docs; research READMEs run longer.
* Each `##` heading starts with one emoji. Elsewhere, emoji only in highlights and the language switcher. The templates use shortcodes to stay ASCII; convert them, because PyPI and editors show shortcodes as text.
* State a fact once, and link the file that owns it.
* Relative links for repository files, so forks and translations keep working.
* Results are copied from the paper or the user with their source, never computed or rounded.
* A model or dataset names its license apart from the code's.
* Use star-history.com's own snippet when the user supplies one, since it carries a token.
