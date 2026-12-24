---
name: hf-download
description: Downloads files from a Hugging Face Hub model or dataset repo at a pinned 40-character commit SHA into the HF cache or a target directory. Use for "download this model from HF", "pull these weights to my robot", "fetch the dataset", or "CI needs the v2 checkpoint". For first-time HF setup, or for wiring manifest-pinned downloads into a consumer repo, use hf-setup instead.
compatibility: Requires network access to huggingface.co and Python with the huggingface_hub library 1.17 or later; the hf CLI for private repos; PyYAML for the bundled fetch_weights.py.
---

# Download from the Hub

Pin the full 40-character commit SHA, never a branch or a short hash. Expand a short hash with `repo_info(..., revision=<hash>).sha`. When the user gives none, resolve `main` with `HfApi().repo_info(repo_id, repo_type=...).sha` and report it as the pin: a branch moves silently, and a pin makes a changed file detectable.

`snapshot_download(repo_id, repo_type=, revision=, allow_patterns=, local_dir=)` covers most requests. Set `repo_type="dataset"` for datasets, since the default is `model` and a wrong type answers 404. Then try the other type, and tell the user which one it is. Without `local_dir`, files land in the shared cache, and the returned path is what the consumer needs.

With `local_dir`, the repo's folders are kept. For a flat directory, use `hf_hub_download` per file without `local_dir` and copy by basename, after checking that no two basenames collide.

## Ask first

* Before overwriting files in a target directory. List the repo files that match the patterns against what is on disk, and show the hits.
* Before pulling more than about 10 GB that the user did not size up, or more than the disk has free. Sum the sizes from `repo_info(..., files_metadata=True)` first. Offer a file, a pattern, or everything; many model repos hold the same weights in two formats.

Otherwise run it. If the user cannot answer, stop.

## Unattended downloads

CI, builds, and robots do not run this skill. They run `assets/fetch_weights.py`, which verifies each sha256 against a manifest and never prompts. `hf-setup` installs it into a project; suggest that when someone wants a repeatable download. When a manifest already covers the files, take the revision from it and verify the digests after downloading.

## Access

Public repos need no login. For a private one, `hf auth whoami` must succeed; otherwise the user runs `hf auth login --force --format human` in their own terminal and pastes a token (on 2.x pick `Paste an access token`). The token never appears in the chat, a file, or a command.

* **`RepositoryNotFoundError`**: 401 when logged out, 404 when logged in. The Hub does not tell a private repo from a missing one, so check the login first, then the id and the type.
* **Gated repo (`GatedRepoError`)**: the user accepts the terms on the repo page with the same account; a fine-grained token also needs its public-gated-repos permission.
* **404 on a file whose path is right**: its LFS object may have been purged, while the commit still resolves. Look for another revision or a re-upload.

## Report

The repo, the pinned SHA (and that it came from `main`, if so), the files, and the path.
