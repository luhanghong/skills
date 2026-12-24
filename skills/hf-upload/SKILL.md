---
name: hf-upload
description: Runs one atomic Hugging Face Hub commit of adds, replaces, renames, and deletes on a model or dataset repo, then returns the commit SHA and URL for version pinning. Use for "upload this to HF", "push this weight to huggingface", "replace v1 with v2 on the hub", "delete the old file on HF", or bumping a manifest-pinned revision. For first-time HF setup use hf-setup instead.
compatibility: Requires network access to huggingface.co, a POSIX shell (Git Bash on Windows), Python with the huggingface_hub library 1.17 or later, and the hf CLI.
---

# Upload to the Hub

Everything goes through one `HfApi().create_commit(...)`: it is atomic across files, mixes adds, deletes, and copies, and returns the SHA to pin. `hf upload` does less and creates a repo, public by default, when the id has a typo.

You need the repo id, the type (`model` or `dataset`; a wrong type answers 404), and the local and in-repo path of each file. Do not guess any of them; a type under which the id resolves, and the root for a bare filename, count as known. An id that resolves under neither type is probably a typo: show the owner's similar names and ask. When there is no account or library yet, or the user says that the repo is new, invoke `hf-setup`. When `hf auth whoami` fails, the user logs in from their own terminal with `hf auth login --force --format human` and pastes a Write token (on 2.x pick `Paste an access token`; the browser login saves a different one). The token never appears in the chat, a file, or a command.

## Plan against the live repo

Read `repo_info` (its `sha` and `private`) and the file list at that `sha`, because the Hub does not warn about these:

* An add, copy, or rename onto an existing path overwrites it. A replace with a mistyped path creates a second file.
* Deleting `folder/` removes everything below it. Expand it into one delete per file, so the plan shows what goes.
* A root `.gitignore` in the repo makes the client drop matching files, while the commit still succeeds, empty if need be. Read it, leave those files out, and tell the user; when nothing is left, make no commit. Ask before changing it.
* `/`, `./`, and `..` can reach the repo root. Reject such paths, and backslashes.

A rename is a `CommitOperationCopy` plus a `CommitOperationDelete`. The server copies LFS files itself, so weights are not uploaded again.

## Scan

Hub history keeps every file, also after a delete. Scan the text of what you upload, and check the in-repo names too:

```
sh "<this skill's directory>/scripts/scan-secrets.sh" <file>...
```

On a finding, name the file and line without the matched text, recommend removing the secret (and revoking it, if it was ever shared), and ask per file. For a public repo, the answer must name the file and the repo. `BINARY` is no finding, but the file was not scanned; say so before a public upload.

## Ask first

A fully described upload to a private repo, with a clean scan, runs without asking. Show the operations and the message, and ask once, when:

* the plan does something the request did not name: overwrites a file or expands a folder delete;
* the repo is not private (`private` is anything but `True`), since the files are downloadable at once;
* the user did not ask for the upload.

Name every file that is deleted or overwritten. If the user cannot answer, stop.

## Commit

Pass `parent_commit=<sha>` from the listing. If the branch moved, the commit fails and you plan again; do not drop the argument. The message is one imperative line that names the artifact and version and credits no AI tool.

Keep a commit to about 100 operations. A larger one can time out on the client and still land, so look at the commit list before retrying. For a large folder, `upload_folder` on 2.x splits the work into several commits by itself; on 1.x that is `upload_large_folder`.

Compare the file list at the new SHA with the plan, and report what is missing.

Git Bash converts `/c/...` paths in arguments, not inside a heredoc, so give local paths to Python as arguments.

## Report

The full 40-character `info.oid`, `info.commit_url`, the operations, and the parent SHA, from which a replaced or deleted file can be restored.

If a project pins this repo in a manifest, the upload is finished only when its `hf_revision` and the changed `sha256` values are updated and its fetch script passes. When `hf-setup` made the call, return the SHA and the digests, and it writes the manifest.
