---
name: github-issue
description: >-
  Files, triages, splits, closes, and reopens GitHub issues by the conventions
  and forms of the repository they belong to, the user's own or someone else's,
  and builds its issue templates (.github/ISSUE_TEMPLATE). Use for "open an
  issue", "report this bug upstream", "file a feature request", "triage our
  issues", "break this issue down", "close issue 12", "add issue templates", or
  "set up issue forms". To open a pull request use github-pr.
compatibility: Requires the GitHub CLI (gh) logged in, and network access.
---

# File and manage issues

What the user asks comes first, then what the repository already does, then GitHub's documentation, then common practice. GitHub changes its issue features often, so look up what this repository supports instead of trusting memory.

To build or change issue templates, read `references/forms.md`.

## Consent

An issue notifies people and speaks for the user, so show the exact text and settings and wait for a yes before every write to GitHub. A triage is one list and one question. A prefilled link needs no question: it writes nothing, and the user approves by pressing Create.

## Writing

* **Title**: without a convention, one specific sentence, such as `Login fails when SSO is enabled`. No `[Bug]` prefix, because the type says it.
* **Private things** come out before a link is shown as well, because opening it already sends the text to GitHub. A possible vulnerability gets no public issue and no link, only the private channel.
* Credit no AI tool unless the user or the repository's rules ask for it.

## Type, priority, labels

Where the repository has no habit, the type says what an issue is, the Priority field how urgent it is, and labels everything else. Do not add a label that repeats the type: the two drift apart. Without types or a Priority field, use labels that exist; creating one is a change to approve.

`gh` has no flag for issue fields as of 2.102. In GraphQL, `repository.issueFields` lists them and the `setIssueFieldValue` mutation sets one.

## A repository with forms

Its form decides the questions, the title prefix, the type, and the labels. `gh` neither sees YAML forms nor applies what they set, and GitHub silently drops a type or label set by someone without push access. So:

* **Without push access**, give a prefilled link, `https://github.com/<owner>/<repo>/issues/new?template=<file>&title=<title>&<field id>=<text>`. A `title` replaces the form's own prefix, so include it. Leave labels and type out: the form adds them. Dropdowns, checkboxes, and fields without an `id` ignore the link, so list what to choose, and leave long logs for the user to paste. Show the full text with the link, and do not wait.
* **With push access**, or when the text does not fit a link, create it with `gh`: the form's labels as `###` headings in its order, and its type and labels set by hand.

Tick a statement such as "I searched for duplicates" only when it is true.

## Triage

* Give every bug report that nobody has answered a reply, even without a fix: the [OpenSSF badge](https://www.bestpractices.dev/en/criteria/0) asks for that.
* A vulnerability already in a public issue moves to a private advisory. Until the fix is out, thank the reporter in neutral words, and add no label or comment that shows how serious it is.
* `gh issue list` stops at 30 without saying so.

## Report

The URL, what was set, and the undo; read the issue back, since dropped settings raise no error. For a link, say that it is ready, not that the issue exists.
