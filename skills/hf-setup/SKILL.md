---
name: hf-setup
description: Guides a user from large files that do not belong in git to a working Hugging Face Hub model or dataset repo, and wires manifest-pinned downloads into the consuming repo, also for a repo that already exists. Use for hosting model weights, sharing trained checkpoints, a git LFS alternative, files over ~50 MB, or pinning a consumer repo to an HF commit.
compatibility: Requires network access to huggingface.co, a POSIX shell (Git Bash on Windows), Python with the huggingface_hub library 1.17 or later, and the hf CLI; the user completes account, token, and web UI steps in a browser.
---

# Set up Hugging Face hosting

The result is a repo that holds the files and, when a project consumes them, a pinned and verified download. Decide from the request how far to go: advise only, set up a repo, or only wire an existing repo into a project (skip to Integration).

Files under about 50 MB that rarely change can stay in git. Buckets and Spaces are out of scope, since they have no commit to pin.

## What is in place

Check the CLI (`hf version`), the library, and the login (`hf auth whoami --format agent`, read by exit status). Give the user the commands for what is missing, `pip install -U huggingface_hub` for the first two, and let them run it: installing and logging in change their machine and account. Being logged out blocks nothing until the upload.

Then list the owner's models and datasets. When logged out, private repos stay invisible, so ask. Offer to reuse a repo that serves this purpose; do not push into one without asking.

## Design

Infer the design from the request and the files, and ask only for what has no safe default, such as which files to host.

| Choice | Default |
|---|---|
| Owner | the organization the project belongs to, else the personal account |
| Type | `model` for weights, `dataset` for data; cannot be changed later |
| Name | `<project>-models`, `<project>-<module>-models` when modules version separately, `<project>-<dataset>-data`; lowercase and `-` |
| License | `apache-2.0` for weights (patent grant), `cc-by-4.0` for data |
| Visibility | private, unless the user asked for a public release |
| Layout | flat; subfolders when several modules share the repo |

**Show the whole design and ask before creating the repo**, marking what was defaulted, unless the request itself settles every row and asks for the repo. Consumers will pin the name, a deleted name stays reserved for a while, and visibility decides who can read the files. If the user cannot answer, stop.

## Create

Use `hf repos create <owner>/<name> --type <type> --private` when the active token may create repos under that owner; otherwise the user creates it at `https://huggingface.co/new`. Pass `--private` or `--public` explicitly, because the owner's default is usually public. The CLI sets no license and writes no README, so the first upload adds a short `README.md` with `license: <id>` in its metadata. Before uploading anything, confirm that `repo_info().private` matches the design.

## Tokens

Two fine-grained tokens, both limited to this repo, so that a leaked deployment credential cannot write. A login that is already there and may write is enough for the upload; recommend these tokens in the report. The user creates them at `https://huggingface.co/settings/tokens`:

* `<repo>-dev`: Write, for this workstation. The user runs `hf auth login --force --format human` in their own terminal and pastes it. On 2.x they pick `Paste an access token`, because the browser login stores an account-wide token instead. `HfApi().whoami()["auth"]["accessToken"]["displayName"]` shows which token is active, and `role` beside it whether that token is fine-grained.
* `<repo>-deploy`: Read, for CI, robots, and teammates of a private repo. It lives in a secret store and arrives as `HF_TOKEN`.

A token never appears in the chat, a file, or a command, `hf auth login --token` included. If an organization is missing from the token page, its admin has to allow fine-grained tokens.

## Upload

Invoke `hf-upload` with the repo id, type, layout, and whether a manifest will pin the files. Keep the commit SHA it returns, and the sha256 of each file.

## Integration

When a project consumes the files, read `references/integration.md` and wire them in: a manifest with the SHA and digests, a fetch script, a check at startup, and an ignore rule. Write these without asking, since git tracks them, and edit existing files instead of replacing them.

The setup is done when the fetch script succeeds on a fresh checkout, or on a copy without the ignored files, and the consumer starts.
