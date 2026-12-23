---
name: hf-download
description: Downloads files from a Hugging Face Hub model or dataset repo at a pinned 40-character commit SHA into the HF cache or a target directory. Use for "download this model from HF", "pull these weights to my robot", "fetch the dataset", or "CI needs the v2 checkpoint". For first-time HF setup, or for wiring manifest-pinned downloads into a consumer repo, use hf-setup instead.
compatibility: Requires network access to huggingface.co, a POSIX shell (Git Bash on Windows), and Python with the huggingface_hub library 1.17 or later (checked on 1.17 and 2.6); the hf CLI for the private-repo auth probe; PyYAML for the assets/fetch_weights.py script that hf-setup installs.
---

# Goal

Pull files from a Hugging Face Hub repository at a pinned revision into the local cache or a chosen target directory. `snapshot_download` is the universal one-call primitive (parallel batch, glob filtering, cache or local-dir output); drop to a per-file `hf_hub_download` loop only when per-file sha256 verification or conditional skip is required.

# When NOT to use

* HF is not configured yet (no account, no repo, not logged in for a private repo): invoke `hf-setup` first, then return here once it has completed Phase 5 (its Phase 6 scaffolds `fetch_weights.py` and never hands back to this skill).
* The consumer repo needs unattended, manifest-pinned downloads (CI, build, robot bootstrap): suggest `hf-setup`, whose Phase 6 scaffolds a copy of `assets/fetch_weights.py` and the manifest into the consumer repo, also for a repo that already exists.
* The repo is a Space: this skill family handles model and dataset repos only.
* The goal is "model in memory", not "files on disk": `transformers.AutoModel.from_pretrained` and `diffusers.DiffusionPipeline.from_pretrained` call `snapshot_download` internally and instantiate in one step.
* The user wants a one-off click-through download: the HF web UI file page has a download button.

# Prerequisites

Public repos need no auth. For private repos, verify first:

```bash
HF_HUB_DISABLE_UPDATE_CHECK=1 hf auth whoami --format agent
```

Read it by exit status. Exit 0 prints `user=<name>`, plus `orgs=<a,b,c>` only when the account belongs to an organization. A non-zero exit means not logged in (stderr `Error: Not logged in`, or `Invalid user token` for a rejected token); for first-time auth suggest `hf-setup` (its Phase 4 covers token creation and login), otherwise have the user run `hf auth login --force --format human` in their own terminal and paste their token (on 2.x, choose `Paste an access token` at the menu: the default browser login saves a new OAuth token instead of their scoped one); never run it from the agent. The variable suppresses the CLI's once-a-day update hint on stderr.

Gated repos (public, but behind a license or access form) also need a login: the user must first accept the terms on the repo page, and a fine-grained token additionally needs its read permission for public gated repos.

Probe the Python interpreter once, the same way `hf-setup` Phase 0a does:

```bash
python3 -c 'import huggingface_hub as h; print("python3", h.__version__)' 2>/dev/null || python -c 'import huggingface_hub as h; print("python", h.__version__)' 2>/dev/null || echo lib-missing
```

The first word printed is the interpreter name that answered (POSIX systems expose `python3`, Windows installs usually only `python`, where a bare `python3` may be a Microsoft Store stub that fails). Every snippet in this skill writes that name as the placeholder `<python>`; substitute the probed name. On `lib-missing`, suggest `hf-setup` (its Phase 0b renders the install fix).

The skill needs four concrete inputs:

1. **`repo_id`** in `<owner>/<name>` form.
2. **`repo_type`**: `model` or `dataset` (defaults to `model` when not stated); Spaces are out of scope.
3. **`revision`**: the full 40-character commit SHA, never a branch name or short hash. Manifest-pinned consumers carry it in the manifest; otherwise resolve the current `main` tip to its SHA with `HfApi().repo_info(repo_id, repo_type=...).sha` and report that SHA as the pin.
4. **What to download**: a filename, a glob, a subdirectory, or "all".

# Procedure

Terms such as choice question, independent reads, invoke, and suggest follow `references/terms.md`; in a non-interactive session every gate ends this skill.

The skill asks only before a very large pull (step 1) or an overwrite (step 4); otherwise the download runs and the report shows the call. Unattended fetches (CI, build systems, robot bootstrap) run the consumer repo's scaffolded copy of `assets/fetch_weights.py` (`<package>/scripts/fetch_weights.py`) instead of this skill: it intentionally contains no prompts and verifies sha256. Read `references/rationale.md` when the user asks why.

Run Python snippets in a POSIX shell as a `<python> - <arg>... <<'PY'` heredoc, with `<python>` replaced by the Prerequisites probe result, mirroring `hf-upload`. Pass local paths (such as `local_dir`) as arguments and read them from `sys.argv[1:]`, never embedded in the heredoc text: Git Bash converts MSYS paths such as `/c/...` in arguments to native Windows programs but not inside script text, so a native Windows Python cannot use an embedded `/c/...` path. Git Bash also skips that conversion for an argument containing `'` or `*`, so convert each path before the call; the guard is a no-op where `cygpath` is absent (macOS, Linux):

```bash
D=<target-dir>
command -v cygpath >/dev/null 2>&1 && D="$(cygpath -m "$D")"
<python> - "$D" <<'PY'
import sys
local_dir = sys.argv[1]   # pass as local_dir= in the canonical recipe
PY
```

1. **Read the conversation for context.** Resolve all four Prerequisites inputs before step 2.
   * `repo_id`: if clear from prior turns or a manifest in scope, do not re-ask; otherwise ask. `repo_type` defaults to `model`; `revision` follows Prerequisites 3.
   * **File selection**: when not stated, take everything. When `repo_info(..., files_metadata=True)` shows that set over roughly 10 GB, this is the very-large-pull question: ask once with options scoped to the situation (`single file: <name>` / `glob: *.pt` / `subdir: <path>/` / `everything (<size>)`).

2. **Choose the primitive.** Default to `snapshot_download`. Drop to a per-file `hf_hub_download` loop only when one of these applies:
   * Per-file sha256 verification after download (the manifest-pinned pattern).
   * Conditional skip: do not download when a local file already matches the expected sha256.
   * Flat output layout: HF's in-repo path is nested but consumer code expects `<target>/<basename>`.

3. **Verify `revision` is a 40-character SHA**, not `main` or a branch name: `assert re.fullmatch(r"[0-9a-f]{40}", revision)`.

4. **Ask only when needed.** Compose the planned call (the exact invocation with `repo_id`, `revision`, the `allow_patterns` or per-file `filename` list, and the destination: cache only vs `local_dir=<path>`). A download into the cache adds files without touching anything else, so it runs without a question. For a target directory, list the files the call would overwrite (read-only). `<mode>` is `snapshot` for `snapshot_download(local_dir=...)`, which writes each file at its repo path under the target, or `flat` for the step-2 flatten loop, which writes `<target>/<basename>`; the patterns are the planned `allow_patterns` or per-file filenames (none means everything):

   ```bash
   D=<target-dir>
   command -v cygpath >/dev/null 2>&1 && D="$(cygpath -m "$D")"
   <python> - "$D" <owner>/<repo> <repo_type> <revision> <mode> <pattern>... <<'PY'
   import os, sys
   from huggingface_hub import HfApi
   from huggingface_hub.utils import filter_repo_objects
   local_dir, repo_id, repo_type, rev, mode = sys.argv[1:6]
   files = HfApi().list_repo_files(repo_id, repo_type=repo_type, revision=rev)
   for f in filter_repo_objects(files, allow_patterns=sys.argv[6:] or None):
       dst = os.path.join(local_dir, f if mode == "snapshot" else os.path.basename(f))
       if os.path.isfile(dst):
           print("OVERWRITE", f, "->", dst)
   PY
   ```

   `filter_repo_objects` is the filter `snapshot_download` applies; a call that also passes `ignore_patterns` writes a subset of what this lists. Render the call as a fenced block and ask once (**download** / **abort**; **abort** writes nothing) only when:
   * the listing printed any `OVERWRITE` line: list those files, since their current content is lost;
   * or the skill is agent-initiated (`references/terms.md`).

5. **Run the call** with the step-4 arguments verbatim.

6. **Capture the return value and report.** `snapshot_download` returns the directory containing the downloaded files; `hf_hub_download` returns the path to a single file inside the HF cache. Report the call as run, the pinned SHA (saying when it was resolved from `main`), and the returned path.

7. **(Manifest-pinned consumers only)** Verify per-file sha256 against the manifest. Skip otherwise.

# Reference: canonical recipe

```python
from huggingface_hub import snapshot_download
import os

local_dir = snapshot_download(
    repo_id="<owner>/<repo>",
    repo_type="model",                       # or "dataset"
    revision="<40-char SHA>",                # full SHA, never main / branch / short hash
    allow_patterns=["*.pt"],                 # glob filter; omit for everything
    # ignore_patterns=["*.md"],              # optional reverse filter
    local_dir="<target-dir>",                # optional; omit = cache only ($HF_HOME/hub, default ~/.cache/huggingface/hub/)
    token=os.environ.get("HF_TOKEN"),        # private repo needs a token; public ignores it
)
print(local_dir)
```

Key behaviours:

* **Parallel by default**: multi-threaded HTTP transfers make N files an order of magnitude faster than N serial `hf_hub_download` calls.
* **Content-addressed cache** (no `local_dir`): identical content is stored once regardless of how many consumer projects pull it. With `local_dir`, files are downloaded directly into that folder (with small metadata under `<local_dir>/.cache/huggingface/`) and are not stored in or linked from the shared cache (see `https://huggingface.co/docs/huggingface_hub/guides/download#download-files-to-a-local-folder`).
* **Resumable**: interrupted LFS transfers resume without re-downloading cached bytes.
* **Idempotent**: repeat calls hit the cache; only first-time pulls and changed revisions trigger network I/O.

# Reference: operation patterns

The non-obvious shapes; "fetch one file" and "fetch everything" follow from the canonical recipe by setting `allow_patterns`.

| User intent | Call shape |
|---|---|
| Manifest-pinned with per-file sha256 verify | loop `hf_hub_download` per manifest entry + sha256 compare |
| Flat output (HF nested, consumer wants flat) | `hf_hub_download` per file, then `shutil.copyfile(src, target / pathlib.Path(remote_path).name)`; `snapshot_download` mirrors HF's nested layout under `local_dir` |
| Inspect HF state without downloading | `HfApi().repo_info(repo_id, repo_type=..., files_metadata=True)` returns the file list with LFS sha256 OIDs |
| Existing model into a runtime library | `AutoModel.from_pretrained("<repo>", revision="<sha>")`, `DiffusionPipeline.from_pretrained`; both call `snapshot_download` internally |

# Reference: fetch_weights.py (manifest-pinned pull)

`assets/fetch_weights.py` is the single maintained copy of the unattended, manifest-pinned fetcher that `hf-setup` Phase 6b writes into a consumer repo (per-file `hf_hub_download`, sha256-keyed skip and verify, flat copy by basename, and a fail-fast check that `hf_revision` is a 40-character SHA). This skill never runs or writes it; read it only when the user asks how the consumer's fetcher works.

# Failure modes

| Error | Cause | Action |
|---|---|---|
| `HfHubHTTPError 401` | Token missing or expired (private or gated repo) | Have the user run `hf auth login --force --format human` and paste their token (Prerequisites); verify with the Prerequisites `whoami` probe |
| `GatedRepoError` (401 or 403) | Gated repo: terms not accepted, access request pending, or a fine-grained token without the public-gated-repos read permission | Accept the terms on the repo page with the same account, wait for approval if required, or enable that token permission |
| `HfHubHTTPError 403` | Token lacks Read access on the repo | Issue a fine-grained Read token scoped to this repo |
| `HfHubHTTPError 404` on a file | Wrong `filename`, or the LFS object was purged on HF Settings -> Storage | Verify the path against `repo_info(files_metadata=True)`; if the path is right, the LFS payload is gone: re-upload or pick a fresh revision |
| `HfHubHTTPError 404` on a repo | `repo_id` typo, or private with the wrong token | Verify owner/name spelling; check visibility |
| `HfHubHTTPError 429` | Request-count rate limit over a 5-minute window (separate buckets for API calls and file resolves; anonymous requests get the lowest quota) | Always pass a token; `huggingface_hub` (1.17 and 2.6) retries a 429 after the reset its rate-limit headers announce; otherwise spread requests out (see `https://huggingface.co/docs/hub/rate-limits`) |
| `LocalEntryNotFoundError` | No network, or offline mode, and the file is not in cache | Restore network or unset `HF_HUB_OFFLINE` |
| `RevisionNotFoundError` | Wrong or mistyped commit SHA, or a commit that no longer exists (for example after a history squash) | Verify against the repo's commit list (`HfApi().list_repo_commits(repo_id)`); a valid SHA on any branch resolves |
| Network timeout mid-transfer | Slow or spotty connection | Re-run; LFS transfers resume from the cached partial |

All `HfHubHTTPError` instances expose `.response.status_code` and a body; surface both verbatim before suggesting a fix.

# Hard rules

* NEVER pass `revision="main"`, a branch name, or a short hash. Use the full 40-character commit SHA; branches move and short hashes risk ambiguity, so the pin must be immutable for drift to be detectable.
* NEVER overwrite an existing file in `local_dir` without the step-4 question. Unattended fetches use the scaffolded `fetch_weights.py`, never this skill.
* Conversely, NEVER add interactive prompts to a scaffolded `fetch_weights.py`. The asymmetry is intentional (`references/rationale.md`).
* NEVER skip the per-file sha256 verification after download for a manifest-pinned consumer. The pin is meaningless if you do not verify what landed.
* NEVER display, log, or persist the HF token in chat, scratch files, or commit messages. It lives only in the HF token files (`$HF_HOME/token`, default `~/.cache/huggingface/token`, relocatable via `HF_TOKEN_PATH`, plus the `stored_tokens` file beside it) or in CI secret stores as `HF_TOKEN`.
* NEVER block a per-render, per-request, or per-frame hot path on a download. Pre-download during build or setup; at runtime only verify.
* NEVER recommend `git clone` + `git lfs pull` as a download path. It adds a local `git-lfs install` dependency and does not parallelize beyond one HTTP connection per file.
* If a `404 on file` surfaces despite a valid `repo_id` and `revision`, check HF's LFS storage page before assuming the path is wrong. A purged LFS object keeps the git commit resolvable while the blob is gone, and the symptom is identical to a typo.
