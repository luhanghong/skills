# Community files

New files go to the root. A public `<owner>/.github` repository can already supply CODE_OF_CONDUCT, CONTRIBUTING, and SECURITY to all of that owner's repositories; if it does, offer to rely on it. Only README and CONTRIBUTING are translated.

## Contacts

* **Security**: on a public GitHub repository, private vulnerability reporting (`https://github.com/<o>/<r>/security/advisories/new`), which the owner enables under Settings, Advanced Security. Elsewhere, a channel the user gives.
* **Conduct**: a private channel the user chooses, or a public issue that only asks for contact. Reports to the forge reach its staff, not the maintainers; say so when you mention them.

## CODE_OF_CONDUCT.md

| Option | When | Source |
|---|---|---|
| Contributor Covenant 3.0 | the default | `https://www.contributor-covenant.org/version/3/0/code_of_conduct/code_of_conduct.md` |
| Contributor Covenant 2.1 | the organization uses it | `https://www.contributor-covenant.org/version/2/1/code_of_conduct/code_of_conduct.md` |
| Citizen Code of Conduct | a community with events | `https://raw.githubusercontent.com/stumpsyn/policies/master/citizen_code_of_conduct.md` |
| Parent policy | a foundation or organization has one | a short file that adopts and links it, with the contact |

```
sh "<this skill's directory>/scripts/fetch-coc.sh" <source> <temporary file>
```

If it reports `non-ASCII left:`, the upstream text changed: show the lines instead of writing them. Then fill every bracketed placeholder, such as `[NOTE: ...]` or `[INSERT CONTACT METHOD]`, and check that none is left. In 3.0, removing the note about remedies and repairs adopts the ladder as written.

## SECURITY.md

From `assets/security.md`. Promise no response time, bounty, or safe harbor that the user did not give.

| Scenario | Supported versions | Notes |
|---|---|---|
| Released software | the latest minor line, from the tags | dependencies are reported upstream |
| No releases | fixes land on the default branch only | best effort |
| Research, artifacts | the default branch; a prototype, not hardened | name unsafe weight formats, such as pickle |
| Hosted service | the running service | its domains, as the user names them |
| Internal | the deployed version | an internal channel, no public disclosure |

## CONTRIBUTING.md

From `assets/contributing.md`, with commands from `AGENTS.md` or the manifests. Small projects keep the ways to contribute and the license. Research code asks for reproducible results and usually declines new features. Internal repositories say who may contribute and who reviews. Add a DCO or CLA section only when the user has one. Take the branching model, branch names, and commit format from what the repository records.

## TERMS.md

Only for a service people use online. `assets/terms-of-use.md` is a skeleton for the user's lawyer: fill in the date, jurisdiction, and contact, and leave the rest as TODO. If the service collects personal data, mention that it also needs a privacy policy.

## CITATION.cff

For `research` and `artifact`, from `assets/citation.cff`; GitHub then shows "Cite this repository". Point `preferred-citation` at the paper, and keep it consistent with the README's BibTeX. Authors, venue, year, and DOI are never guessed.
