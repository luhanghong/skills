# `hf` CLI cheat sheet

Loaded from `hf-setup/SKILL.md`. Every command and flag below exists in `huggingface_hub` 1.17 and 2.6. Read this file when rendering CLI commands for the user or probing HF state without a browser. The Hard rules in `SKILL.md` remain in force throughout.

## Old (deprecated) to new mapping

For users with old-tutorial muscle memory:

| Old | New |
|---|---|
| `huggingface-cli login` | `hf auth login` |
| `huggingface-cli whoami` | `hf auth whoami` |
| `huggingface-cli logout` | `hf auth logout` |
| `huggingface-cli repo create <name>` | `hf repos create <owner>/<name> --type <type>` |
| `huggingface-cli upload ...` | `hf upload ...` |
| `huggingface-cli download ...` | `hf download ...` |

## Most-used commands

```bash
HF_HUB_DISABLE_UPDATE_CHECK=1 hf version --format agent        # version=<x>
HF_HUB_DISABLE_UPDATE_CHECK=1 hf auth whoami --format agent   # exit 0: user=... [orgs=...]; non-zero: not logged in
hf auth login --force --format human   # the USER runs it in their terminal and pastes the token; 2.x menu: "Paste an access token"
hf repos create <owner>/<name> --type <model|dataset> --private   # --public only when the spec says public
hf download <owner>/<repo> <remote> --repo-type <model|dataset> --revision <40-char sha> --local-dir <dir>
```

Never render `hf upload` for this skill: on a repo id that does not exist (a typo) it creates a new repo with the owner's default visibility, public unless the owner set private, outside every `hf-upload` gate. Uploads go through `hf-upload`. Python API for downloads: see `hf-download`.

## Probe HF state without a browser

Repos under an owner (Phase 3a), one listing per type:

```bash
# Model repos:
<python> -c "from huggingface_hub import HfApi; print([r.id for r in HfApi().list_models(author='<owner>')])"
# Dataset repos:
<python> -c "from huggingface_hub import HfApi; print([r.id for r in HfApi().list_datasets(author='<owner>')])"
```

Tip of `main` (Phase 5c, for a reused repo the first upload skipped); it reads branch refs only, so it stays fast on large repos and names `main` explicitly, the branch `hf-upload` commits to (`<repo_type>` as noted below):

```python
from huggingface_hub import HfApi
api = HfApi()
sha = [b.target_commit for b in
       api.list_repo_refs("<owner>/<repo>", repo_type="<repo_type>").branches
       if b.name == "main"][0]
print(sha)
```

One repo's state:

`<repo_type>` is the Phase 3b choice (`model` or `dataset`); a dataset repo queried as `model` returns 404. To read digests for a manifest, pass the pinned SHA as `revision` so they come from that commit; without it the listing reads the head of `main`:

```python
from huggingface_hub import HfApi
api = HfApi()
info = api.repo_info("<owner>/<repo>", repo_type="<repo_type>", files_metadata=True,
                     revision="<40-char sha>")  # drop revision to read the head of main
print("private:", info.private, "HEAD:", info.sha)
for s in info.siblings:
    lfs = getattr(s, "lfs", None)
    oid = (lfs.get("sha256") if isinstance(lfs, dict)
           else getattr(lfs, "sha256", None) if lfs else None)
    print(f"  {s.rfilename}  lfs_sha256={oid}")
```

`files_metadata=True` is required to populate the LFS OID field; without it `s.lfs` is `None` even for LFS-tracked files.
