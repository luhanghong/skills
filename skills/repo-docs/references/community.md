# Community files

Loaded from `repo-docs/SKILL.md` at step 3 when CONTRIBUTING, CODE_OF_CONDUCT, SECURITY, TERMS, or CITATION is in scope. Templates: `assets/contributing.md`, `assets/security.md`, `assets/terms-of-use.md`, `assets/citation.cff`.

## Placement and GitHub behavior

* GitHub reads README and the community health files from `.github/`, the root, then `docs/`, in that order. New files go to the root; an existing file stays where it is unless the user agrees to move it, and links point at its actual location.
* With `README.md`, `CODE_OF_CONDUCT.md`, `CONTRIBUTING.md`, `LICENSE`, and `SECURITY.md` present, GitHub shows them as tabs above the README (the license tab is named by its SPDX id) and checks them off under Insights, Community Standards, alongside the description, issue and pull request templates, and content reporting.
* **Owner defaults.** A public repository named `.github` under the same owner supplies CODE_OF_CONDUCT, CONTRIBUTING, SECURITY, SUPPORT, FUNDING, and issue templates to every repository of that owner that lacks its own (not LICENSE, which every repository needs). When the probe finds such defaults (`gh api repos/<o>/.github/contents` or the user says so), offer **rely on the owner default** for each covered file instead of writing a copy.
* Only README and CONTRIBUTING get translations (`docs/i18n/`). CODE_OF_CONDUCT and SECURITY stay English; the covenant links its official translations itself.
* CONTRIBUTING is linked from new issues and pull requests; `SUPPORT.md` is linked from new issues (suggest it for projects that get many questions; out of this skill's default scope).

## Contacts

Settle two contacts once and reuse them in every file:

* **Security reports**: on a public GitHub repository, private vulnerability reporting, linked as `https://github.com/<o>/<r>/security/advisories/new`. The owner enables it under Settings, Advanced Security, Private vulnerability reporting; `gh api repos/<o>/<r>/private-vulnerability-reporting` prints `{"enabled":true}` once on. Elsewhere, or for a private repository, an address or channel the user gives for this purpose.
* **Conduct reports**: a private channel the user chooses (a team address, a form), or, when the user wants no address published, a public issue that only asks for contact and holds no details; add the forge's own abuse reporting for content on the forge, and say that it reaches the forge's staff, not the maintainers. Never publish an email address the user did not give for this purpose.

## CODE_OF_CONDUCT.md

Offer by scenario; the default is Contributor Covenant 3.0.

| Option | Use when | Source (fetch; never write from memory) | Placeholders to fill |
|---|---|---|---|
| **Contributor Covenant 3.0** | the default for open projects | `https://www.contributor-covenant.org/version/3/0/code_of_conduct/code_of_conduct.md` | `**[NOTE: describe your means of reporting here.]**`; the `**[NOTE: The remedies and repairs outlined below ...]**` paragraph (remove it to adopt the ladder as written, or replace it with the project's policy) |
| **Contributor Covenant 2.1** | the organization standardizes on 2.1, or a translation exists only for 2.1 (for example `pt-br`, `ru`, `it`) | `https://www.contributor-covenant.org/version/2/1/code_of_conduct/code_of_conduct.md` | `[INSERT CONTACT METHOD]` |
| **Citizen Code of Conduct** | a community with events or spaces beyond the repository | `https://raw.githubusercontent.com/stumpsyn/policies/master/citizen_code_of_conduct.md` | `[COMMUNITY_NAME]`, `[CONTACT_INFO_HERE]`, `[LINK_TO_REPORTING_GUIDELINES]`, `[GOVERNING_BODY]`, `[LINK_TO_POLICY]`, `[YOUR CONTACT INFO HERE -- ...]`, `[source/culture/tech]`, and its `[NOTE: ...]` |
| **Link to a parent policy** | the project belongs to a foundation or organization with its own code | write a short file: a title, one sentence adopting the policy, its link, and the conduct contact | the policy URL (for example `https://policies.python.org/python.org/code-of-conduct/`, `https://www.djangoproject.com/conduct/`, `https://www.rust-lang.org/policies/code-of-conduct`) |

Official covenant translations live at `https://www.contributor-covenant.org/<lang>/version/<M>/<m>/code_of_conduct/code_of_conduct.md` (3.0 exists for `bn`, `cs`, `de`, `es`, `fr`, `hu`, `ja`, `ko`, `zh-cn`); link them from a translated README or CONTRIBUTING when useful, but keep `CODE_OF_CONDUCT.md` English.

Fetch it into the scratch directory with the source URL from the table:

```sh
ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; D="${TMPDIR:-/tmp}/repo-docs-$(printf %s "$ROOT" | cksum | cut -d' ' -f1)"
sh "<skill-dir>/scripts/fetch-coc.sh" <source URL> "$D/CODE_OF_CONDUCT.md"
```

The script turns typographic quotes into ASCII (3.0 has two right single quotes) and drops front matter and leading and trailing blank lines (the 3.0 and 2.1 files start with one). Without its `fetched` line, stop for this file. `non-ASCII left:` means upstream changed: report the lines it lists rather than writing them. Then replace the placeholders with the conduct contact and check that no `[NOTE`, `[INSERT`, or `[...]` placeholder of the table remains.

## SECURITY.md

`assets/security.md` follows GitHub's proposed headings (Security Policy, Supported Versions, Reporting a Vulnerability) plus What to Expect and Scope. Fill it per scenario:

| Scenario | Supported Versions | Channel | Expectations | Scope |
|---|---|---|---|---|
| Released software (`lib`, `app`) | a table from the tags: the latest minor line `Yes`, older lines `No` (or the support window the user states) | private vulnerability reporting, or the user's address | acknowledgement time the user gives; coordinated disclosure with credit | the project's code and release artifacts; dependencies go upstream |
| No releases (`small`) | "Fixes land on `<default branch>` only" | private vulnerability reporting | best effort, stated as such | the repository's code |
| Research code (`research`, `artifact`) | the default branch; "a research prototype, not hardened for production use" | private vulnerability reporting | best effort | code here; models, datasets, and third-party code are reported upstream; unsafe weight formats (pickle) named when relevant |
| Hosted service (`app` with TERMS) | the running service | the user's security address | as the user states; add a safe-harbor sentence only when the user provides one | the service's domains, named by the user |
| Internal (`internal`) | the deployed version | the organization's internal security channel | per internal policy | internal systems; no public disclosure section |

Never promise a response time, bounty, or safe harbor the user did not give. A project with a bug bounty links its program instead of describing one. Hosted services may also want `/.well-known/security.txt` (RFC 9116, with a required `Contact` and `Expires`); mention it, do not write it.

## CONTRIBUTING.md

`assets/contributing.md` holds the full skeleton. Keep sections by scenario:

| Section | lib, app | research | internal | small |
|---|---|---|---|---|
| Title, switcher, thanks, CoC and SECURITY pointers | R | R | R (no CoC when none) | R |
| Ways to Contribute (bugs, proposals, pull requests, docs) | R | R: reproduction problems and fixes welcome; new features usually out of scope; questions to Discussions or the authors | R: who may contribute | R, short |
| Development Setup (prerequisites, setup, build, test from `AGENTS.md` Commands or the manifests) | R | R: environment and a smoke test | R | O |
| Workflow (branch, commit, pull request; name `.gitmessage` when present, and a skill only when the project tracks it) | R | O | R: review and approval rules | O |
| Change Rules (style, tests, docs move with the change, rules from `AGENTS.md`) | R | R: keep results reproducible (seeds, configs, reported numbers) | R | O |
| Before You Open a Pull Request (checklist of commands) | R | O | R | - |
| AI-assisted contributions (disclosure, author stays responsible) | O | O | O | - |
| Sign-off (DCO `git commit -s`) or CLA | O, only when the user states it | - | - | - |
| License (inbound equals outbound: contributions under the repository license) | R | R | - | R |

## TERMS.md (hosted services only)

Only for a service people sign up for or use online. Write `assets/terms-of-use.md` as `TERMS.md`: a skeleton for the user's lawyer, never final terms, headed by a comment asking for legal review, with numbered sections whose bodies stay `[TODO: ...]`. Fill only the date, and the jurisdiction and contact address the user gives; drop Fees and Payment for a free service. A service that collects personal data usually also needs a privacy policy; name the gap, do not draft it.

## CITATION.cff (research and artifact repositories)

Offered with a `research` or `artifact` README. GitHub reads it from the root of the default branch and adds **Cite this repository** (APA and BibTeX). Required keys: `cff-version`, `message`, `title`, `authors`. Point `preferred-citation` at the paper so the button cites it, not the software. Write `assets/citation.cff` as `CITATION.cff` and fill it; `type: conference-paper` with `collection-title` replaces `type: article` with `journal` for proceedings, as its comments say.

Author names, venue, year, and DOI come from the user or the paper, never guessed. Keep the README's BibTeX block consistent with it.
