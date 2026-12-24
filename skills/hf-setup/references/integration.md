# Manifest-pinned downloads

Fetching happens at build time, with network, and may fail loudly. Verifying happens at startup, without network. Keep them apart: a download in the startup path hides a skipped bootstrap step and blocks the start on the network.

## Manifest

`<package>/config/model_weights.yaml`, or wherever the project keeps configuration:

```yaml
hf_repo: <owner>/<repo>
hf_repo_type: model      # model | dataset
hf_revision: <40-character commit SHA>   # quote it if it is all digits
weights:                 # also for datasets; the fetch script reads this key
  <logical-name>:
    filename: <path in the repo>
    sha256: <hex digest>
```

For an existing repo, pin the tip of `main` and read the digests at that revision: `repo_info(..., revision=<sha>, files_metadata=True)` gives `lfs.sha256` for LFS files. Download the small non-LFS files at that revision and hash them.

## Fetch script

Copy `../hf-download/assets/fetch_weights.py` (relative to the skill's directory) into the project, usually `<package>/scripts/`, and set `REPO_ROOT`, `CONFIG_PATH`, and `DEST_DIR` to the project's layout; the first counts directories up from the script. It downloads through the cache, copies flat by basename, verifies each digest, skips files that already match, and exits 1 on any problem. It needs `huggingface_hub` and `PyYAML`, so add both to the project's dependencies. It must never prompt, because CI runs it.

## Check at startup

Before the consumer opens a file, compare its digest with the manifest entry of the same basename, and exit with a message to run the fetch script when it is missing or different. Lowercase the manifest digest first, as the fetch script does. Import `_sha256_of` and `CONFIG_PATH` from the fetch script instead of duplicating them, which needs an `__init__.py` beside it. Put the check where the path is resolved, inside the feature flag for an optional model, and let a custom path that is not in the manifest pass.

## Ignore rule

Ignore the download directory in the same change that adds the fetch script. Anchor it (`/<package>/models/`), since a bare `models/` would also hide source packages of that name. At the top level of a setuptools project without a package list, a filled download directory breaks the build (`Multiple top-level packages discovered`), so set `[tool.setuptools.packages.find] include = ["<package>*"]`.

## Where it runs

Before the build or the tests, or as a precondition in the process supervisor.

* **Python package**: a `make fetch` target or a documented step. A `setup.py` hook does not run for wheels.
* **Docker**: `RUN --mount=type=secret,id=hf_token,env=HF_TOKEN python3 scripts/fetch_weights.py`, built with `--secret id=hf_token,env=HF_TOKEN`. `ARG` and `ENV` would leave the token in a layer.
* **CI**: the deploy token as a secret named `HF_TOKEN`.
* **Robot or server**: a root-owned file with mode `0600`, named by the unit's `EnvironmentFile=`. `/etc/environment` is world-readable.
