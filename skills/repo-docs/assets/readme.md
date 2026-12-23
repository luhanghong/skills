<!--
  README skeleton. Every section in canonical order; the
  scenario matrix in references/body.md says which to keep. Lines starting
  "[scenario: ...]" mark scenario-specific sections and are removed with
  this comment. Shortcodes such as :sparkles: become emoji when written.
-->
<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="<dark image path>">
  <source media="(prefers-color-scheme: light)" srcset="<light image path>">
  <img alt="<Project Name>" src="<light image path>" width="<width>">
</picture>

<h1><emoji> <Project Name></h1>

<p><b><One-line tagline: what it is.></b></p>

<p>
  <a href="LICENSE"><img alt="License" src="<license badge url>"></a>
  <a href="<link>"><img alt="<label>" src="<badge url>"></a>
  <!-- Reserved badges: uncomment when the service exists.
  <a href="<link>"><img alt="<label>" src="<badge url>"></a>
  -->
</p>

<p><a href="<url>">Documentation</a> &middot; <a href="<url>">Paper</a> &middot; <a href="<url>">Demo</a></p>

<p>:globe_with_meridians: <b>English</b> | <a href="docs/i18n/README.<locale>.md"><endonym></a></p>

</div>

<Intro: two to four sentences. What it is, who it is for, why it helps.>

<p align="center">
  <img alt="<what the image shows>" src="<.github/assets/demo.gif or docs/images/method.png>" width="720">
</p>

## :newspaper: News
[scenario: research; optional elsewhere]

- **<YYYY-MM-DD>**: <what changed>, with [a link](<url>).

## :sparkles: Highlights

- :zap: **<Key phrase>**: <one short clause>.
- :shield: **<Key phrase>**: <one short clause>.
- :jigsaw: **<Key phrase>**: <one short clause>.

## :rocket: Quick Start

> [!NOTE]
> Requires <prerequisites, with versions>.

1. Install:

   ```bash
   <install command>
   ```

2. Run:

   ```bash
   <smallest working command>
   ```

<details>
<summary>Other installation methods</summary>

```bash
<alternative install>
```

</details>

## :book: Usage

```<language>
<smallest useful example>
```

## :file_folder: Data Preparation
[scenario: research, artifact]

<Where to get the data, its license, and the expected layout:>

```text
data/
  <dataset>/
    train/
    val/
```

## :chart_with_upwards_trend: Training and Evaluation
[scenario: research]

```bash
<train command>
<evaluate command>
```

## :trophy: Model Zoo and Results
[scenario: research, artifact]

| Model | <Metric> | Download |
|---|---|---|
| <name> | <value from the paper> | [weights](<url>) |

## :gear: Configuration

| Setting | Default | Meaning |
|---|---|---|
| `<KEY>` | `<value>` | <what it changes> |

## :ship: Deployment
[scenario: app]

<How to deploy, with the one command or the link to the guide.>

## :package: Project Structure

| Path | Purpose |
|---|---|
| `<dir>/` | <what lives there> |

## :world_map: Roadmap

- [ ] <planned item>

## :question: FAQ

<details>
<summary><Question?></summary>

<Answer.>

</details>

## :books: Documentation

| Topic | Where |
|---|---|
| <topic> | [<doc>](<path or url>) |

## :handshake: Contributing

Issues and pull requests are welcome. Read the [Contributing guide](CONTRIBUTING.md)
for the workflow and change rules.

## :speech_balloon: Community and Support

- [Discussions](https://github.com/<owner>/<repo>/discussions) for questions and ideas.
- <chat channel>

## :memo: Citation
[scenario: research, artifact]

If you use this work, please cite:

```bibtex
<BibTeX entry as published>
```

## :pray: Acknowledgements

<Code, data, models, and funding this work builds on, with links.>

## :balance_scale: Legal

- **License**: [<license name>](LICENSE)
- **Code of Conduct**: [Contributor Covenant <version>](CODE_OF_CONDUCT.md)
- **Security**: report vulnerabilities privately per [SECURITY.md](SECURITY.md)
<!-- - **Terms of Service**: [TERMS.md](TERMS.md) (add when the project runs a hosted service) -->

## :busts_in_silhouette: Contributors
[scenario: lib, app; public repositories only]

<a href="https://github.com/<owner>/<repo>/graphs/contributors">
  <img alt="Contributors" src="https://contrib.rocks/image?repo=<owner>/<repo>">
</a>

## :star: Star History

<a href="https://www.star-history.com/#<owner>/<repo>&Date">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=<owner>/<repo>&type=Date&theme=dark">
    <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/svg?repos=<owner>/<repo>&type=Date">
    <img alt="Star History Chart" src="https://api.star-history.com/svg?repos=<owner>/<repo>&type=Date" width="600">
  </picture>
</a>
