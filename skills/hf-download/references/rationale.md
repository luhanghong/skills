# Rationale

Loaded from `hf-download/SKILL.md`. Read this file when the user asks why the skill behaves as it does. The Hard rules in `SKILL.md` remain in force throughout.

* **Ask only before an overwrite or a very large pull.** A cache download only adds content-addressed files, and the report shows the pinned SHA, so a wrong revision is visible and harmless; overwriting files in a target directory loses their content, and a pull of many gigabytes costs time and disk, so those two ask (step 4 and step 1). The consumer repo's scaffolded copy of `assets/fetch_weights.py`, which `hf-setup` Phase 6b writes, runs from CI, build systems, and robot bootstrap, where a prompt would block automation.
* **Overwrite check by the path the call writes.** `snapshot_download(local_dir=...)` mirrors the repo's nested paths, so `sub/x.bin` lands at `<local_dir>/sub/x.bin` and a top-level `<local_dir>/x.bin` is untouched; the flatten loop copies to `<target>/<basename>`. Matching on anything else misses real overwrites or flags false ones.
* **`hf_hub_download` to cache plus `shutil.copyfile` to target**, rather than `local_dir=` in the manifest pattern: the HF cache is shared across checkouts on the same machine, so the same bytes are not stored N times.
* **Full SHA pins only.** A wrong revision either 404s loudly (recoverable) or silently downloads a different version than expected (insidious); pinning explicitly removes the second case. `fetch_weights.py` therefore refuses a manifest whose `hf_revision` is not 40 lowercase hex characters.
* **Model and dataset repos only.** The family's pin, manifest, and upload flow is built and checked for these two types; a Space is an app runtime, not artifact storage.
