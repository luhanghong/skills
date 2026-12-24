# Protecting main on GitHub

A ruleset file that blocks deleting and force-pushing `main`, for administrators too. Offer it when origin is on GitHub or not set yet and the trunk is named `main`.

Copy one asset to `.github/rulesets/protect-main.json`:

| Workflow | Contributors | Asset |
|---|---|---|
| `trunk-solo` or unrecorded | any | `protect-main.json` |
| `github-flow`, `git-flow` | several | `protect-main-pull-request.json` |
| `github-flow`, `git-flow` | the user alone | `protect-main-pull-request-solo.json` |

The solo variant exists because GitHub does not let authors approve their own pull request: with one required approval and no bypass, a lone maintainer could never merge. It lets the admin role bypass the rule on a pull request, but not push to `main` directly. Remove the bypass when others join.

GitHub does not read the file. The user imports it, under Settings, Rules, Rulesets, Import a ruleset, or with:

```
gh api --method POST 'repos/{owner}/{repo}/rulesets' --input .github/rulesets/protect-main.json
```

Tell them:

* GitHub Free does not enforce rulesets on private repositories.
* With a pull request rule, a local merge can no longer be pushed to `main`.
* Status checks belong in this ruleset once CI exists. `required_linear_history` does not fit, since it rejects merge commits.
* A change made on GitHub is copied back into the file, without the exported `id`, `source`, and `source_type`.
* Under `git-flow`, `develop` and `support/*` need their own ruleset.
