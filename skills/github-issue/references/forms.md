# Issue forms

A form asks only for what a maintainer needs to act and a reporter can know. There is no standard set: decide which forms exist, what they ask, and in what language and tone from the repository, what past issues left out, and the user's wishes. Ask only what neither shows, such as whether the public or a team will use them.

## Defaults

The user's word or the repository's habit overrides each of these.

* **Strict chooser**: `blank_issues_enabled: false`. What the forms do not cover then needs a way in: vulnerabilities to private reporting, questions to Discussions when they are on, else a short question form. Turning either on is the user's decision.
* **Each form fixes its classification**: `type` where types are on (`gh api repos/<owner>/<repo>/issue-types`), else `labels`. Add a label beside a type only when it says something else and somebody acts on it, such as `needs-triage`.
* **An `id` on every field**, so that links can prefill it.

## Facts that surprise

* A label that does not exist is left off the issue without an error. Check every `type` and label against the live repository.
* A form cannot set issue fields such as Priority.
* `required` works only in public repositories, and people with write access can still open a blank issue.
* With private vulnerability reporting on, GitHub adds its own entry for vulnerabilities to the chooser, so a contact link to it shows up twice.
* Once a repository has its own `.github/ISSUE_TEMPLATE/`, none of the templates in the owner's `.github` repository apply to it.

The format is a public preview, so check it against GitHub's [form schema](https://docs.github.com/en/communities/using-templates-to-encourage-useful-issues-and-pull-requests/syntax-for-githubs-form-schema) and [issue form](https://docs.github.com/en/communities/using-templates-to-encourage-useful-issues-and-pull-requests/syntax-for-issue-forms) pages.

## Finish

Write new files without asking, since nothing takes effect before the merge, and ask before dropping a form or a question that exists. Changes to labels, types, or settings on GitHub need their own yes. Then suggest `git-commit` and `github-pr`, and a look at `https://github.com/<owner>/<repo>/issues/new/choose` after the merge.

No standard defines the content of a form. For software, name the [OSPS Baseline](https://baseline.openssf.org/) controls still open, if any: GV-02.01 public discussion, DO-02.01 a guide for reporting defects, VM-03.01 private vulnerability reporting.
