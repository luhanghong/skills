# Security Policy

## Supported Versions

| Version | Supported |
| --- | --- |
| Latest release and `main` | Yes |
| Older releases | No; update to the latest release |

## Reporting a Vulnerability

Please do not report security problems in public issues or pull requests.

Report them privately:
[Report a vulnerability](https://github.com/luhanghong/skills/security/advisories/new)
(the **Security** tab, then **Report a vulnerability**).

Include what you can of:

- the affected skill or script, and the release or commit you tested;
- steps to reproduce, with the agent tool, shell, and operating system used;
- the impact, and a suggested fix if you have one.

## What to Expect

- Responses are best effort: this is a single-maintainer project.
- Updates as the report is triaged and fixed, through the private report.
- Coordinated disclosure once a fix is released, with credit to you unless
  you prefer otherwise.

## Scope

In scope: anything here that could make an agent following a skill run an
unintended destructive command, skip a confirmation the skill requires,
rewrite history, publish to the wrong place, commit or upload secrets, or run
code taken from a branch name, file name, or remote response.

Out of scope: vulnerabilities in third-party software the skills call (git,
the agent tools, conda, uv, the Hugging Face Hub, shields.io); report those
upstream.
